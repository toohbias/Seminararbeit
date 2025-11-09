#include <math.h>
#include "../../lib/plot.h"

#define MEGA 1E6
#define KILO 1E3
#define MILLI 1E-3
#define MIKRO 1E-6
#define NANO 1E-9
#define PIKO 1E-12

#define DT (0.25 * NANO)
#define TF (2 * MILLI)

                /*-----------------------------------------------------------*
                 |                         Randwerte                         |
                 *-----------------------------------------------------------*/

/*         */   const double R1 = 5 * KILO;
/*         */   const double R2 = 100 * KILO;
/*         */   const double R3 = 1 * MEGA;

/*         */   const double C1 = 10 * NANO;
/*         */   const double C2 = 1 * NANO;
/*         */   const double C3 = 1 * NANO;

/*         */   const double UD = 0.7;

/*         */   const double Fnf = 1 * KILO;
/*         */   double Unf(double t) { return sin(2 * M_PI * Fnf * t); }
/*         */   const double Fhf = 1.2 * MEGA;
/*         */   double Uhf(double t) { return sin(2 * M_PI * Fhf * t); }

/*         */   const double Uhf_0 = 3.3;
/*         */   const double k = 0.6;

/* 3.2.1.2 */   double Uam(double t) { return Uhf_0 * Uhf(t) * (1 + k * Unf(t)); }

/*         */   double U1_n, U1_n1, U1d = 0;
/*         */   double U2_n, U2_n1 = 0;
/*         */   double U3_n, U3_n1 = 0;
/*         */   double dU2, dU2_3, dU3 = 0;

/*         */   double IC = 0;

/*         */   int main(void) {

/*         */       char x_achse[] = "Zeit in t (ms)";

/*         */       Plot plotU0 = initPlot(0.0, TF, -10, 10, x_achse, "Eingangsspannung (V)", NULL, "U0.pbm");
/*         */       Plot plotU1d = initPlot(0.0, TF, 0, 5, x_achse, "Spannung am Messpunkt 1 nur Diode (V)", NULL, "U1d.pbm");
/*         */       Plot plotU1 = initPlot(0.0, TF, 0, 5, x_achse, "Spannung am Messpunkt 1 (V)", NULL, "U1.pbm");
/*         */       Plot plotU2 = initPlot(0.0, TF, 0, 5, x_achse, "Spannung am Messpunkt 2 (V)", NULL, "U2.pbm");
/*         */       Plot plotU3 = initPlot(0.0, TF, -4, 4, x_achse, "Spannung am Messpunkt 3 (V)", NULL, "U3.pbm");

/*         */       for(double t = 0; t < TF; t += DT) {

                /*-----------------------------------------------------------*
                 |     Prüfung vom Modus / Berechnung vom Durchlassmodus     |
                 *-----------------------------------------------------------*/

/* 3.2.1.1 */           if(Uam(t) > UD) {           // Simulation nur Diode
        
/* 3.2.1.1 */               U1d = Uam(t) - UD;

/*         */           }

/* 3.2.2.3 */           if(Uam(t) - U1_n > UD) {    // Simulation Rest

/* 3.2.1.1 */               U1_n1 = Uam(t) - UD;

/*         */               dU2 = 1 / C2 * ((U1_n1 - U2_n) / R2 - U3_n / R3) * DT;
/*         */               U2_n1 = U2_n + dU2;

/*         */               dU2_3 = 1 / C3 * U3_n / R3 * DT;
/*         */               dU3 = -dU2_3 + dU2;
/*         */               U3_n1 = U3_n + dU3;

/*         */           }

                /*-----------------------------------------------------------*
                 |       Prüfung vom Modus / Berechnung vom Sperrmodus       |
                 *-----------------------------------------------------------*/

/* 3.2.1.1 */           if(Uam(t) <= UD) {          // Simulation nur Diode

/* 3.2.1.1 */               U1d = 0;

/*         */           }

/* 3.2.2.3 */           if(Uam(t) - U1_n <= UD) {   // Simulation Rest

/* 3.2.3.1 */               IC = -U1_n / R1 - (U1_n - U2_n) / R2;
/* 3.2.2.2 */               U1_n1 = U1_n + IC / C1 * DT;

/* 3.2.4.1 */               dU2 = 1 / C2 * ((U1_n1 - U2_n) / R2 - U3_n / R3) * DT;
/*  2.3.4  */               U2_n1 = U2_n + dU2;

/* 3.2.4.2 */               dU2_3 = 1 / C3 * U3_n / R3 * DT;
/* 3.2.4.3 */               dU3 = -dU2_3 + dU2;
/*  2.3.4  */               U3_n1 = U3_n + dU3;

/*         */           }

/*         */           U1_n = U1_n1;
/*         */           U2_n = U2_n1;
/*         */           U3_n = U3_n1;

/*         */           setPoint(t, Uam(t), &plotU0);
/*         */           setPoint(t, U1d, &plotU1d);
/*         */           setPoint(t, U1_n, &plotU1);
/*         */           setPoint(t, U2_n, &plotU2);
/*         */           setPoint(t, U3_n, &plotU3);
/*         */       }
/*         */       savePlot(&plotU0);
/*         */       savePlot(&plotU1d);
/*         */       savePlot(&plotU1);
/*         */       savePlot(&plotU2);
/*         */       savePlot(&plotU3);
/*         */   }
