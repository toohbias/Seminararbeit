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

/*         */   const double R1 = 10 * KILO;
/*         */   const double R2 = 1 * KILO;
/*         */   const double R3 = 10 * KILO;
/*         */   const double R4 = 1 * KILO;
/*         */   const double R5 = 10 * KILO;

/* 3.1.1.5 */   const double Rth = 1 / (1/R1 + 1/R2 + 1/R3);

/*         */   const double C1 = 100 * NANO;
/*         */   const double C2 = 1.8 * NANO;

/*         */   const double L1 = 10 * MIKRO;

/*         */   const double beta = 200;
/*         */   const double UBE = 0.7;
/*         */   const double UCE = 0.2;
/*         */   const double UCB = -0.5;

/*         */   const double Ucc = 5.0;

/*         */   const double Unf_0 = 3.0;
/*         */   const double Fnf = 1 * KILO;
/*   S.5   */   double Unf(double t) { return Unf_0 * sin(2.0 * M_PI * Fnf * t); }

/*         */   const double Uhf_0 = 1.5;
/*         */   const double Fhf = 1.2 * MEGA;
/*   S.5   */   double Uhf(double t) { return Uhf_0 * sin(2.0 * M_PI * Fhf * t); }

/* 3.1.1.3 */   double Uth(double t) { return (Unf(t)/R1 + Uhf(t)/R2) * Rth; }

/*         */   double U1_n, U1_n1 = 0;
/*         */   double U2_n, U2_n1 = Ucc;
/*         */   double U2s = Ucc;
/*         */   double U3_n, U3_n1 = 0;
/*         */   double dU3 = 0;
/*         */   double dU2_3 = 0;

/*         */   double IB, IE, IC, ICs = 0;
/*         */   double I2r, I3l, I3r = 0;

/*         */   int main(void) {

/*         */       char x_achse[] = "Zeit t (ms)";

/*         */       Plot plotUth = initPlot(0.0, TF, -3, 3, x_achse, "Spannung am Punkt 1 (V)", NULL, "Uth.pbm");
/*         */       Plot plotU2s = initPlot(0.0, TF,  0, 5, x_achse, "Spannung am Punkt 2 ohne Schwingkreis (V)", NULL, "U2s.pbm");
/*         */       Plot plotU2  = initPlot(0.0, TF,  0, 5, x_achse, "Spannung am Punkt 2 mit Schwingkreis (V)", NULL, "U2.pbm");
/*         */       Plot plotU3  = initPlot(0.0, TF, -2, 2, x_achse, "Spannung am Punkt 3 (V)", NULL, "U3.pbm");

/*         */       for(double t = 0; t < TF; t += DT) {

                /*-----------------------------------------------------------*
                 |          Berechnung vom Verstärkungs-/Sperrmodus          |
                 *-----------------------------------------------------------*/

/* 3.1.2.2 */           IB = (Uth(t) - UBE) / (Rth + (beta + 1) * R4);
/*  2.4.1  */           IC = beta * IB;
/*  2.4.3  */           IE = (beta + 1) * IB;

/*   S.6   */           if(IB < 0) {
/*   S.6   */               IB = IC = IE = 0;
/*         */           }

/* 3.1.2.4 */           U2s = Ucc - R5 * IC; 

/* 3.1.2.3 */           U1_n1 = Uth(t) - Rth * IB;

/* 3.1.3.1 */           I3l = I3l + U3_n / L1 * DT; 
/* 3.1.3.3 */           dU3 = 1 / C2 * (-IC - (U2_n - Ucc) / R5 - I3l) * DT;
/*  2.3.4  */           U3_n1 = U3_n + dU3;

/* 3.1.3.4 */           I2r = -IC - (U2_n - Ucc) / R5;
/* 3.1.3.5 */           dU2_3 = (I2r / C1) * DT;
/* 3.1.3.6 */           U2_n1 = U2_n + (dU2_3 + dU3);

                /*-----------------------------------------------------------*
                 |       Prüfung vom Modus / Berechnung vom Sperrmodus       |
                 *-----------------------------------------------------------*/

                        // Simulation ohne Schwingkreis
/*   S.6   */           if(U2s - (0 + R4 * IE) <= UCE && IB > 0) {      

/* 3.1.2.8 */               ICs = ((Rth + R4) * (Ucc - UCE) - R4 * (Uth(t) - UBE)) / ((Rth + R4) * (R5 + R4) - R4 * R4);
/* 3.1.2.4 */               U2s = Ucc - R5 * ICs;
            
/*         */           }

                        // Simulation mit Schwingkreis
/*   S.6   */           if(U2_n1 - (0 + R4 * IE) <= UCE && IB > 0) {    

/* 3.1.3.9 */               IC = (U2_n - UCE) / R4 - (Uth(t) - (U2_n - UCB)) / Rth;
                                              
/* 3.1.3.1 */               I3l = I3l;       
/* 3.1.3.3 */               dU3 = (1 / C2) * (-IC - (U2_n - Ucc) / R5 - I3l) * DT;
/*  2.3.4  */               U3_n1 = U3_n + dU3;

/* 3.1.3.4 */               I2r = -IC - (U2_n - Ucc) / R5;
/* 3.1.3.5 */               dU2_3 = (I2r / C1) * DT;
/* 3.1.3.6 */               U2_n1 = U2_n + (dU2_3 + dU3);

/*         */           }

/*         */           U1_n = U1_n1;
/*         */           U2_n = U2_n1;
/*         */           U3_n = U3_n1;

/*         */           setPoint(t, Uth(t), &plotUth);
/*         */           setPoint(t, U2s, &plotU2s);
/*         */           setPoint(t, U2_n, &plotU2);
/*         */           setPoint(t, U3_n, &plotU3);
/*         */       }
/*         */       savePlot(&plotUth);
/*         */       savePlot(&plotU2s);
/*         */       savePlot(&plotU2);
/*         */       savePlot(&plotU3);
/*         */   }
