#import "@preview/equate:0.3.2": equate

#let title = "Modellierung einer Schaltung zur Amplitudenmodulation und -demodulation"
#let author = "Tobias Befort"
#let date = datetime(year: 2025, month: 11, day: 11)
#let zeilenabstand = 1.2em
#let normal = 0.65em
#let Quelle = "(Quelle: eigene Darstellung)"

#set document(
  title: title,
  author: author,
  date: date
)

#set page(
  paper: "a4",
  margin: (
    x: 3cm,
    y: 2cm
  )
)

#set heading(numbering: "1.", supplement: [Kapitel])
#show heading.where(numbering: "1."): it => {
  set block(above: 20pt, below: 15pt)
  it
}
#show heading: it => {
  counter(math.equation).update(0)
  it
}

#show: equate.with(breakable: true, sub-numbering: false)
#set math.equation(numbering: num => context 
  "(" + (counter(heading).get() + (num,)).map(str).join(".") + ")",
  supplement: none,
)
#set math.cases(gap: normal)

#show ref: it => context {
  let el = it.element
  let offset = 1;
  if el == none or "kind" not in el.fields() { it }
  else if (el.func() == math.equation or el.fields().kind == math.equation) {
    if el.func() == math.equation { offset = 0 }
    link(el.location(),
      "(" 
      + (counter(heading).at(el.label) 
      + (counter(math.equation).at(el.label).first() - offset,))
        .map(str)
        .join(".") 
      + ")"
    )
  } else {
    it
  }
}

#let codeblock(filename) = raw(
  read(filename), 
  block: true, 
  lang: filename.split(".").at(-1),
  theme: none
)
#show raw: set par(leading: 0.5em)
#show raw: set text(size: 8pt)

#set par(
  leading: zeilenabstand,
  justify: true
)

#set text(
  font: "Liberation Sans", 
  size: 11pt,
  lang: "de",
)

#show figure.where(kind: image): set figure(supplement: [Abb.])
#show figure.caption: set text(size: 9pt)

#page(
  header: text[Humboldt-Gymnasium Vaterstetten #h(1fr) Abiturjahrgang 2024/2026]
)[
  #align(center)[
                                                          \
    #text(size: 20pt)[*Seminararbeit*]                    \
    aus dem Fach                                          \
    #text(size: 20pt)[*Physik*]                           \
  ]
                                                          \
  Rahmenthema des Wissenschaftspropädeutischen Seminars:  \
  #stack(
    dir: ltr,
    spacing: 2em,
    stack(
      dir: ttb,
      spacing: 2em,

      "",
      "Thema:",
    ),
    stack(
      dir: ttb,
      spacing: 2em,

      "Modellbildung und Simulation",
      title
    )
  )
                                                          \
                                                          \
                                                          \
  #table(
    columns: (1fr, 1fr),
    column-gutter: 2em,
    inset: 0pt,
    stroke: none,

    [
      #stack(
        dir: ltr,
        spacing: 2em,

        stack(
          dir: ttb,
          spacing: zeilenabstand,

          "Verfasser:",
          "Seminarleitung:",
          "Abgabetermin:",
        ),
        stack(
          dir: ttb,
          spacing: zeilenabstand,

          author,
          "Wolfgang Guggenberger",
          date.display("[day].[month].[year]"),
        )
      )
    ]
  )
                                                          \
                                                          \
                                                          \
  #set table.hline(stroke: .7pt)
  #table(
    stroke: none,
    columns: (2fr, 1.5fr, 2fr,  1fr),
    row-gutter: 0.2em,
    [*Bewertung*], 
    [*Note*], 
    [*Notenpunkte*], 
    [*Punkte*],

    table.hline(),

    [Schriftliche Arbeit], 
    [], 
    [
      #align(right + horizon)[
        #text(size: 9pt)[x3]
      ]
    ], 
    [],

    table.hline(),

    par(leading: normal)[
      Abschlusspräsentation #linebreak() mit Prüfungsgespräch
    ], 
    [], 
    [
      #align(right + horizon)[
        #text(size: 9pt)[x1]
      ]
    ], 
    [],

    table.hline(),

    [], 
    [], 
    [
      #align(right)[Summe:]
    ], 
    [],

    table.cell(colspan: 3)[
      #align(right)[*Gesamtleistung nach §29 (6) GSO: Summe/2 (gerundet):*]
    ], 
    []
  )
                                                          \
                                                          \
                                                          \
  #par(leading: normal)[
    #box(width: 1fr, baseline: 0.05em, line(length: 60%)) \
    (Unterschrift des Seminarleiters)
  ]
]

#page()[ #outline() ]

#set page(
  numbering: "1",
  number-align: right
)
#counter(page).update(1)

= Bedeutung der Modulation und Demodulation

Die drahtlose Übertragung von Information in der heutigen, vernetzten Welt ist unverzichtbar.
Auch der Sprechfunk, zu dem beispielsweise auch Radio zählt, basiert auf dieser Technologie.
Dabei ist es eine zentrale Problemstellung, die niederfrequenten Audiosignale praktikabel und
effizient zu übermitteln. Die Lösung dieser Aufgabe liegt in der Modulation, bei der das
Niederfrequenzsignal auf einen Hochfrequenzträger übertragen wird, dessen drahtlose
Übermittlung durch physikalische Rahmenbedingungen wie eine niedrigere erforderliche
Antennengröße einfacher ist. Durch die Demodulation wird das Niederfrequenzsignal wieder vom
zuvor modulierten Signal zurückgewonnen.
 
Konkret geht es in dieser Arbeit um die Fragestellung, inwiefern sich ein Schaltkreis zur
Amplitudenmodulation und -demodulation von Niederfrequenzsignalen auf elektrischer Ebene
hinreichend genau simulieren lässt. Dazu ist es notwendig, die Funktionsweise der
Amplitudenmodulation und der zugrundeliegenden elektrotechnischen Vorgänge zu verstehen. Dafür
wird eine Schaltung zur (De-)Modulation von Audiosignalen mithilfe eines Modells nachgestellt
und simuliert, wobei dessen Teilschritte sichtbar werden. Im Anschluss wird die Schaltung als
Experiment nachgebaut und gemessen. Die Ergebnisse des Versuches werden mit der Simulation
verglichen, um die Fragestellung dieser Arbeit lösen zu können.

= Methodische und Elektrotechnische Grundlagen 

== Methode der kleinen Schritte

Für die folgenden Simulationen wird die Methode der kleinen Schritte verwendet, um das
zeitabhängige Verhalten der Schaltkreise zu visualisieren. Dabei wird der Simulationszeitraum
in viele Intervalle $Delta t$ aufgeteilt. Ist $Delta t$ klein genug, kann die Änderung
einer Größe zwischen zwei Schritten als linear angenommen werden. Wenn die Änderungsrate der
Größe bekannt ist, lässt sich dessen nächster Zustand durch die Summe aus dem aktuellen
Zustand und der Änderungsrate multipliziert mit $Delta t$ annähern @schritt. Die Anfangs-
und Randwerte werden so gesetzt, dass sich das Modell mit dem tatsächlichen Schaltkreis
vergleichen lässt.

== Knotenanalyse

Um die für die Simulation des Schaltkreises nötigen Formeln der Änderungsraten aufzustellen,
wird die Knotenanalyse verwendet. Hierbei wird die Spannung von jedem Knoten, also von jeder
Verzweigung von drei oder mehr Stromwegen @knoten, in Abhängigkeit der anderen Knoten bzw.
des vorherigen Zusandes des Schaltkreises mithilfe der Kirchhoffschen Knotenregel ermittelt
@nodal-analysis.

Dafür wird folgende Vorgehensweise verwendet: Zuerst wird ein Knoten als Referenzknoten mit
$0V$ ausgewählt. Alle weiteren Knoten werden durchnummeriert. Als nächstes werden für jeden
dieser Knoten die Gleichungen der Kirchhoffschen Knotenregel für die einzelnen Stromwege
aufgestellt. Werden dabei die Stromrichtungen der Wege als dem Knoten entgegengesetzt
definiert, so ergibt die Summe der aufgestellten Gleichungen null und die entstehende
Gleichung lässt sich relativ einfach nach der Spannung am gesuchten Knoten auflösen
@nodal-analysis.

== Formeln zeitabhängiger Komponenten

Anders als der Widerstand ruft eine Änderung der Stromstärke in Bauteilen wie dem Kondensator
und der Spule keine sofortige Änderung der Spannung hervor. Stattdessen lässt sich die
Änderungsrate der Spannung in Abhängigkeit des Stromes und der konstanten Kapazität bei einem
Kondensator aus den folgenden physikalischen Formeln ableiten: @lehrgang[S. 20, S. 42]
$ I = (Delta Q) / (Delta t) "mit" Q = C dot U $
$
  I &= C dot (Delta U) / (Delta t) \
  I / C &= (Delta U) / (Delta t) \
  Delta U &= I / C dot Delta t #<C>
$
Womit sich mit der Methode der kleinen Schritte der nächste Schritt berechnen lässt:
$
  U_"n+1" &= U_n + Delta U #<n_1> \
  U_"n+1" &= U_n + I / C dot Delta t #<C_n1>
$
Die Grundlage für die Herleitung der Änderungsrate des Stroms in der Spule bildet die
Induktionsspannung in einem sich ändernden B-Feld: @induktion
$
  U_"ind" = -n dot A dot (Delta B) / (Delta t) &"mit" B = mu_r dot mu_0 dot (I dot n) / l \
  U_"ind" = - mu_r dot mu_0 dot (n^2 dot A) / l dot (Delta I) / (Delta t) &"mit" L = mu_r dot mu_0 dot (n^2 dot A) / l 
$
$
  U_"ind" &= -L dot (Delta I) / (Delta t) \
  Delta I &= -U_"ind" / L dot Delta t #<L>
$
Da in dieser Arbeit die technische Stromrichtung angenommen wird, ist das Vorzeichen in dieser
Formel vertauscht. Die Berechnung der nächsten Stromstärke ist wie in @n_1.

== Nonlineare Komponenten

Zu den nonlinearen Bauelementen zählen unter anderem Dioden und Transistoren, deren
Haupteigenschaft es in dieser Arbeit ist, Strom nur in eine Richtung durchzulassen. Beim
Transistor unterscheidet man drei Operationsmodi: dem Verstärkungs-, Sperr- und
Sättigungsmodus. Im Verstärkungsmodus können Transistoren einen großen Strom zwischen
Kollektor (C) und Emitter (E) mit einem kleinen Strom an der Basis (B) kontrollieren. Man
spricht dabei von einer Verstärkung des Basisstroms um den Faktor $beta$, der mit 200
angenommen wird @transistor[S. 3].
$ I_C = beta dot I_B #<BJT_Ic> $
Wegen der Kirchhoffschen Knotenregel gilt außerdem:
$
  I_E &= I_B + I_C #<BJT_KCL> \
  I_E &= (beta + 1) I_B #<BJT_beta>
$
Damit Strom überhaupt fließen kann, muss an den Polen der Diode bzw. zwischen Basis und
Emitter des Transistors eine Spannung von mindestens $0,7V$ anliegen @transistor[S. 3].
Ansonsten befindet sich der Transistor im Sperrmodus. \
Der letzte Operationsmodus des Transistors ist der Sättigungsmodus. Bei diesem wird die
Kollektor-Emitter-Spannung sehr klein, wobei die Sättigungsspannung $U_"CE"$ des
verwendeten Transistors etwa $0,2V$ @bc547 beträgt. Die Basis-Emitter-Spannung bleibt
$0,7V$, $beta$ sinkt und die vorherigen Gleichungen @BJT_Ic und @BJT_beta gelten
nicht mehr @transistor[S. 3, S. 10].

= Modellbildung und Simulation

== Modell eines AM-Modulators

Ein Modulator hat zwei Eingänge, einen für das niederfrequente (NF) Audiosignal und einen für
den hochfrequenten (HF) Träger, sowie einen Ausgang mit dem amplitudenmodulierten Signal. Um
von den Eingangssignalen zum Ausgangssignal zu kommen, sind mehrere Zwischenschritte nötig.
Diese werden anhand der im folgenden Schaltkreis nummerierten Messpunkten nachvollzogen
@aeq-am @darc.

#figure(
  image("assets/schaltkreise/am-schaltkreis-voll.jpg", width: 50%),
  caption: [
    Schaltkreis zur Modulation eines Audiosignals #Quelle @aeq-am
  ]
) <am-voll>

=== Signalgeneratoren und dessen Überlagerung

Zur Vereinfachung werden als Eingangssignale sinusförmige Wechselspannungen mit $1"kHz"$
bzw. $1,2"MHz"$ angenommen. Um die Bestimmung der Spannung am Punkt 1 zu vereinfachen, kann
man das Thévenin-Äquivalent aus $R_1$, $R_2$, $R_3$ und den beiden Spannungsquellen
bilden, um die folgende Form zu erhalten @thevenin.

#figure(
  image("assets/schaltkreise/am-thevenin.jpg", width: 25%),
  caption: [
    Thévenin-Äquivalent der Eingangssignale #Quelle
  ]
)

Um auf den Wert für $U_"TH"$ zu kommen, muss man zuerst die Schaltung ohne die Last, d.h.
ohne den Transistor und alles was danach kommt, betrachten @thevenin.

#figure(
  image("assets/schaltkreise/am-thevenin-1.jpg", width: 35%),
  caption: [
    Erster Schritt zur Ermittlung des Thévenin-Äquivalents #Quelle
  ]
)

Wegen der Kirchhoffschen Knotenregel ist bekannt, dass
$ I_1 + I_2 + I_3 = 0 $ 
was sich wegen des Ohmschen Gesetzes wie folgt umformen lässt.
$ (U_1 (t) - U_"NF" (t)) / R_1 + (U_1 (t) - U_"HF" (t)) / R_2 + (U_1 (t) - 0 V) / R_3 = 0 $
Nach $U_1$ aufgelöst ergibt dies:
$ U_"TH" (t) = U_1 (t) = ((U_"NF" (t)) / R_1 + (U_"HF" (t)) / R_2) dot (1 / R_1 + 1 / R_2 + 1 / R_3)^(-1) $

Um nun den Wert für $R_"TH"$ zu bestimmen, ersetzt man alle Spannungsquellen durch
normale Leiter. Die Widerstände $R_1$ und $R_2$ sind also auch mit Ground verbunden. Nun
muss man nur noch den Ersatzwiderstand zu den drei parallel geschalteten Widerständen
berechnen @thevenin.
$
  1 / R_"TH" &= 1 / R_1 + 1 / R_2 + 1 / R_3 \
  R_"TH" &= (1 / R_1 + 1 / R_2 + 1 / R_3) ^ (-1)
$

Mit $U_"NF" (t) = 3 V dot sin(2 pi dot 1"kHz" dot t)$ und $U_"HF" (t) = 1,5 V dot
sin(2 pi dot 1,2"MHz" dot t)$ ergibt $U_"TH" (t)$ folgenden Graphen:

#figure(
  image("assets/simulation/v0.jpg", width: 74%),
  caption: [
    Überlagerung des NF- und HF-Signals #Quelle \
    Die einzelnen Wellen der HF lassen sich nicht mehr unterscheiden
  ]
)

=== Unterdrückung einer Halbwelle <Unterdrückung>

Im nächsten Schritt sorgt der Transistor dafür, dass eine Halbwelle der Überlagerung des
vorherigen Schrittes abgeschnitten wird. Um dieses Verhalten sehen zu können, muss der
Schaltkreis leicht angepasst werden @darc @aeq-am.

#figure(
 image("assets/schaltkreise/am-schaltkreis-halb.jpg", width: 40%),
  caption: [
    Teil des Schaltkreises zur Unterdrückung der Halbwelle #Quelle @aeq-am
  ]
)

Da das Verhalten des Transistors vom Basisstrom kontrolliert wird, macht es Sinn, zuerst
diesen zu berechnen. Dafür kann man sich zunutze machen, dass sich der Spannungsabfall
zwischen $U_"TH"$ und Ground auf die beiden Widerstände $R_"TH"$ und $R_4$ sowie
den konstanten Spannungsabfall von $0,7V$ am Basis-Emitter-Übergang aufteilt
@transistor[S. 17].

#pagebreak()

Es gilt also folgender Stromweg, der sich mit @BJT_beta nach $I_B$ auflösen lässt:
$
  U_"TH" (t) - R_"TH" dot I_B (t) - 0,7V - R_4 dot I_E (t) = 0V #<Uth_KVL> \
  I_B (t) = (U_"TH" (t) - 0,7V) / (R_"TH" + (beta + 1) dot R_4) #<I_B>
$
Damit sind wegen der Kirchhoffschen Knotenregel auch die anderen Stromstärken bekannt. Wenn
der Basisstrom negativ ist, befindet sich der Transistor im Sperrbereich und alle Stromstärken
sind 0A @transistor[S. 9, 18]. Daraus ergeben sich folgende Spannungen:
$
  U_1 (t) &= U_"TH" (t) - R_"TH" dot I_B (t) #<U_1> \
  U_2 (t) &= 5V - R_5 dot I_C (t) #<U_2> 
$
Wäre der Transistor im Sättigungsmodus ($(U_2 - U_E) <= 0,2V$ und $I_1 > 0$), würde neben
@Uth_KVL auch die Maschenregel für den Stromweg über $U_2$ gelten: @transistor[S. 33]
$ 5V - R_5 dot I_C - 0,2V - R_4 dot I_E = 0V $
Mit @BJT_KCL kann man $I_E$ in beiden Formeln mit $I_B + I_C$ ersetzen und nach $I_B$
auflösen:
$
  I_B &= (U_"TH" - 0,7V - R_4 dot I_C) / (R_"TH" + R_4) \
  I_B &= (U_"CC" - 0,2V - (R_5 + R_4) dot I_C) / R_4
$
Durch Gleichsetzen kann man nach $I_C$ auflösen:
$ I_C = ((R_"TH" + R_4) dot (5V - 0,2V) - R_4 dot (U_"TH" - 0,7V)) / ((R_"TH" + R_4) dot (R_5 + R_4) - R_4^2) $
Setzt man $I_C$ in @U_2 ein, erhält man folgenden Graphen am Messpunkt 2:

#figure(
  image("assets/simulation/v3.jpg", width: 74%),
  caption: [
    Unterdrückung einer Halbwelle mithilfe eines Transistors #Quelle
  ]
)

=== Regeneration der Halbwelle mit einem Schwingkreis <Regeneration>

Schließlich muss die fehlende Halbwelle wiederhergestellt werden. Dafür wird ein Schwingkreis
verwendet, der mit dem Signal des vorherigen Schritts angeschwungen wird und das Signal mit
der gleichen Amplitude spiegelt @darc @aeq-am.

#figure(
  image("assets/schaltkreise/am-schaltkreis-schwingkreis.jpg", width: 45%),
  caption: [
    Finaler Schwingkreis zur Regeneration der Halbwelle #Quelle
  ]
)

Nach Berechnung von $I_C$ mit @I_B und @BJT_Ic sowie $U_1$ wie in @Unterdrückung
unterscheidet sich die Berechnung der anderen Größen durch den Einfluss des Schwingkreises.
Der erste Schritt dafür ist die Berechnung von $I_"3l"$ gemäß @L und @n_1.
$ I_"3l,n+1" = I_"3l,n" + U_"3,n" / L_1 dot Delta t $
Daraus kann unter Beachtung der Kirchhoffschen Knotenregel die Spannungsdifferenz des
Schrittes $Delta U_3$ mit @C mithilfe des Kondensators $C_2$ berechnet werden. Mit
@n_1 lässt sich anschließend die neue Spannung $U_"3,n+1"$ aus $Delta U_3$
berechnen.
$
  I_"3r" = -I_C - (U_2 - 5V) / R_5 - I_"3l,n+1" \
  Delta U_3 = 1 / C_2 dot (-I_C - (U_2 - 5V) / R_5 - I_"3l,n+1") dot Delta t
$
Da die Spannung am Messpunkt 2 durch den Anschluss des Schwingkreises von der Spannung am
Messpunkt 3 abhängt, wird diese anders als in @Unterdrückung mit der Potentialdifferenz
$Delta (U_2 - U_3)$ über $C_1$ berechnet. 
$
  I_"2r" = -I_C - (U_2 - 5V) / R_5 \
  Delta (U_2 - U_3) = I_"2r" / C_1 dot Delta t \ 
  U_"2,n+1" = U_"2,n" + (Delta (U_2 - U_3) + Delta U_3)
$
Ist der Transistor im Sättigungsmodus, lässt sich $I_C$ mit der Kirchhoffschen Knotenregel
@BJT_KCL sowie den in @Unterdrückung verwendeten Transistorspannungen $U_"CE" = 0,2V$
und $U_"BE" = 0,7V$ sowie der daraus resultierenden Spannung $U_"CB" = -0,5V$
berechnen:
$
  I_E &= (U_2 - 0,2V) / R_4 \ 
  I_B &= (U_"TH" - (U_2 - (-0,5V))) / R_"TH" \
  I_C &= (U_2 - 0,2V) / R_4 - (U_"TH" - (U_2 + 0,5V)) / R_"TH"
$
Aus $I_C$ lassen sich nun alle weiteren Größen wie im Verstärkungsmodus berechnen.
#linebreak(justify: true)

An $U_3$ lässt sich schließlich das fertig modulierte Signal feststellen:

#figure(
  image("assets/simulation/v4.jpg", width: 74%),
  caption: [
    Fertig moduliertes Ausgangssignal #Quelle
  ]
)

== Modell eines AM-Demodulators
Der Demodulator hat die Aufgabe, das empfangene modulierte Signal wieder in ein
niederfrequentes Audiosignal umzuwandeln. Auch hierfür sind verschiedene Schritte notwendig,
auf die im folgenden eingegangen wird.

#figure(
  image("assets/schaltkreise/dm-schaltkreis-voll.jpg", width: 55%),
  caption: [
    Schaltkreis zur Demodulation eines Audiosignals #Quelle @dm-schaltung[S. 24]
  ]
) <dm-voll>

=== Gleichrichtung des modulierten Eingangssignals <Gleichrichtung>

Zuerst wird eine Halbwelle des amplitudenmodulierten Eingangssignals mithilfe einer Diode
abgeschnitten @darc @dm-schritte. Um dieses Verhalten sehen zu können, reicht es, die
Spannung zwischen dem Ausgang der Diode und Ground zu messen.

#figure(
  image("assets/schaltkreise/dm-diode.jpg", width: 30%),
  caption: [
    Schaltung zur Gleichrichtung des Eingangssignals #Quelle
  ]
)

Das Verhalten einer Diode ist sehr ähnlich zum Basis-Emitter-Übergang des Transistors: Ab
einer Spannung von $0,7V$ kann Strom fließen. Dabei fällt über die Diode die Spannung $U_D
= 0,7V$ ab @diode. Fließt kein Strom, hat der Widerstand einen Spannungsabfall von $0V$,
der Punkt 1 hat also das gleiche Potential wie Ground.
$
  U_1 = cases(
    U_"AM" - U_D &", " U_"AM" > U_D,
    0V &", sonst."
  ) #<cases>
$
Das AM-Eingangssignal wird mit folgender Gleichung angenommen: @am-formel[S. 4]
$ U_"AM" (t) = U_"HF,max" dot U_"HF" (t) dot (1 + k dot U_"NF" (t)) #<AM-Formel> $
Mit einer HF-Spitzenspannung von $U_"HF,max" = 3,3V$ und einem Modulationsgrad, also
einem Einfluss des HF-Signals durch das NF-Signal $k = 60%$ ergibt sich an $U_1$ das
folgende Signal:

#figure(
  image("assets/simulation/v1b.jpg", width: 74%),
  caption: [
    Gleichgerichtetes Eingangssignal #Quelle
  ]
)

=== Verbindung der Scheitelpunkte der Halbwelle zur Hüllkurve

Am Messpunkt 1 ist noch ein Kondensator mit Ground verbunden, der dafür sorgt, dass schon ein
Großteil der HF-Anteile entfernt werden. Das Ergebnis dieses Schrittes wird Hüllkurve genannt,
da es schon dem Verlauf der Niederfrequenz folgt @darc @dm-schritte @dm-schaltung[S.24].

#figure(
  image("assets/schaltkreise/dm-hüllkurve.jpg", width: 28%),
  caption:  [
    Hüllkurvendetektorschaltung #Quelle
  ]
)

Ist die Diode im aktiven Modus, d.h. in Durchlassrichtung, bleibt die Berechnung der Spannung
1 wie in @Gleichrichtung. Im Sperrmodus ($I_D = 0A$) berechnet sich die Spannung über
$C_1$ mit @C_n1 unter Berücksichtigung der Kirchhoffschen Knotenregel wie folgt:
$
  I_C &= -U_"1,n" / R_1 \
  U_"1,n+1" &= U_"1,n" + I_C / C_1 dot Delta t #<dmU1>
$
Da die Spannung über die Diode nun nicht mehr von $U_"AM"$ abhängt, muss sich auch die
Bedingung für die Unterscheidung der Modi ändern:
$
  U_1 = cases(
    U_"AM" - U_D &", " U_"AM" > U_D,
    0V &", sonst."
  ) 
  arrow 
  cases(
    U_"AM" - U_D &", " (U_"AM" - U_"1,n") > U_D,
    0V &", sonst." 
  )
$
Mit diesen Änderungen sieht der neue Graph der Spannung 1 wie folgt aus:

#figure(
  image("assets/simulation/v1b2.jpg", width: 74%),
  caption: [
    Die Hüllkurve folgt dem Niederfrequenzsignal #Quelle
  ]
)

=== Tiefpassfilter zur Glättung

Die Form des NF-Signals ist am Messpunkt 1 schon erkennbar, jedoch ist auch noch ein HF-Anteil
vorhanden, wie besonders an den Scheitelwerten sichtbar wird. Um diese HF-Reste auszuglätten,
wird die Schaltung im nächsten Schritt um einen Tiefpassfilter erweitert @darc
@dm-schaltung[S. 24] @dm-schritte.

#figure(
  image("assets/schaltkreise/dm-tiefpassfilter.jpg", width: 50%),
  caption: [
    Demodulationsschaltung bis zum Tiefpassfilter #Quelle
  ]
)

Der erste Unterschied zum vorherigen Schritt liegt in der Berechnung der Spannung 1 im
Sperrmodus. Über $R_2$ gibt es nun einen weiteren Stromweg, der in $I_C$ bei der
Berechnung von @dmU1 berücksichtigt werden muss:
$ I_C = -U_"1,n" / R_1 - (U_"1,n" - U_"2,n") / R_2 $
Bei dieser Stufe des Schaltkreises reicht sowohl im aktiven als auch im Sperrmodus der Diode
der Strom über $R_2$ zur Berechnung der Spannung am Punkt 2 mithilfe von @n_1.
$ Delta U_2 = 1 / C_2 dot ((U_"1,n+1" - U_"2,n") / R_2) dot Delta t #<U2_alt> $
Der Verlauf der Spannung am Punkt 2 ähnelt schon stark dem Niederfrequenzsignal:

#figure(
  image("assets/simulation/v2.jpg", width: 74%),
  caption: [
    Geglättete Hüllkurve #Quelle
  ]
)

=== Entkoppelung des Gleichspannungsanteils <Gleichspannungsanteil>

Der letzte Schritt der Demodulation besteht lediglich darin, den Gleichspannungsanteil
mithilfe eines Hochpassfilters auszukoppeln, sodass nur der Wechselspannungsanteil
durchgelassen wird, das NF-Signal also um $0V$ schwingt @darc @dm-schaltung[S.24]
@dm-schritte.

\

Zuerst wird auch hier die Formel zur Berechnung von der Spannung am Messpunkt 2 @U2_alt
wegen dem neuen Stromweg angepasst (siehe @dm-voll).
$ Delta U_2 = 1 / C_2 dot ((U_"1,n+1" - U_"2,n") / R_2 - U_"3,n" / R_3) dot Delta t $
Die gesuchte Spannung liegt am Punkt 3, wofür die Potentialdifferenz $Delta (U_2 - U_3)$
über $C_3$ mit @C berechnet werden muss (siehe @dm-voll).
$ 
  Delta (U_2 - U_3) = 1 / C_3 dot U_"3,n" / R_3 dot Delta t \
  Delta U_3 = -Delta (U_2 - U_3) + Delta U_2
$
Dieses Ergebnis kann man nun in @n_1 einsetzen, um das fertig demodulierte Signal zu erhalten:

#figure(
  image("assets/simulation/v32.jpg", width: 74%),
  caption: [
    Fertig demoduliertes Ausgangssignal #Quelle
  ]
) <dm-signal>

Wie man in @dm-signal erkennen kann, sinkt der Gleichspannungsanteil ab. Nach etwa vier
Perioden oder 3ms stabilisiert er sich und das Signal sieht wieder so aus wie das
ursprüngliche NF-Eingangsssignal des Modulators. Das Signal wurde erfolgreich übertragen.

= Versuch und Vergleich mit Simulation

Dass die Simulation mit idealen Bauteilen funktioniert, steht ja nun fest. Um zu klären, ob
die Simulationsergebnisse auch realen Messwerten entsprechen können, werden die Schaltkreise
aus @am-voll und @dm-voll nun nachgebaut und gemessen. 

== Versuchsaufbau

#figure(
  image("assets/schaltkreise/modulatoren_#2.jpg", width: 65%),
  caption: [
    Reale Modulations- und Demodulationsschaltung #Quelle
  ]
) <experiment>

Auf @experiment sieht man die Modulationsschaltung (1-4), die Demodulationsschaltung (7-10)
sowie einen Spannungsteiler (5-6). Die $5V$-Spannungsquelle ist ein YwRobot 545043 Netzteil
(siehe @Signalgeneratoren im Anhang). Die Eingangsspannungen an den Kontakten 1 und 2
gehören zum NF- bzw. HF-Generator. Da diese bei der Simulation lediglich als Spannungsquellen
angenommen werden, werden sie auch hier nicht im Detail erläutert. Ihr Aufbau sowie die
entsprechenden Schaltkreise finden sich jedoch im Anhang. Die Kontakte 3 und 4 dienen als
Messpunkte und entsprechen den Punkten 1 und 2 des Modulators in der Simulation (@am-voll).
Zwischen dem Koppelkondensator $C_1$ nach dem Transistor $Q$ und dem Schwingkreis aus
$L_1$ und $C_2$ befindet sich eine Art Schalter, über den sich der Schwingkreis mit der
restlichen Schaltung verbinden lässt. So lassen sich am Punkt 4 sowohl das Ergebnis von
@Unterdrückung als auch von @Regeneration messen.
 
Da die Spannung des modulierten Signals nicht groß genug ist, um die Diode des Demodulators in
den aktiven Modus zu bringen, wird ihm zunächst über den Spannungsteiler ein
Gleichspannungsanteil hinzugefügt. Dieser besteht aus einem $100"nF"$ Koppelkondensator und
zwei $47 k Omega$ Widerständen, die mit einer $5V$-Spannungsquelle bzw. Ground verbunden
sind.

Dazu wird der Ausgang des Modulators am Punkt 4 mit geschlossem Schalter mit dem
Spannungsteiler am Punkt 5 verbunden. Der Ausgang des Spannungsteilers am Punkt 6 wird mit dem
Eingang des Demodulators am Punkt 7 verbunden. 

Bei diesem sind die Verbindungen 8, 9 und 10 Messpunkte und entsprechen den Punkten 1, 2 und 3
der Demodulationsschaltung in der Simulation (@dm-voll). Wie beim Modulator gibt es auch
hier einen Schalter. Dieser verbindet den ersten Kondensator $C_1$ mit dem restlichen
Schaltkreis, damit die Werte an allen Messpunkten der Simulation auch im Experiment überprüft
werden können. 

Die Verbindungen 3, 4 und 8-10 wurden mit einem MiniDSO DS202 Oszilloskop gegen Ground
gemessen. Das Oszilloskop zeigt dabei den zeitlichen Verlauf der Spannung über den selben
Zeitraum wie die Simulation, $2"ms"$, graphisch an.

== Vergleich der Messergebnisse mit der Simulation 

Im Folgenden werden die Messergebnisse des Experiments mit denen der Simulation verglichen und
die Gemeinsamkeiten bzw. Unterschiede interpretiert. Die Nummerierung der Ergebnisse des
Experiments bezieht sich dabei auf @experiment, wobei ggf. erwähnt wird, ob ein Schalter
offen oder geschlossen ist.

#context {
show figure.caption: set text(size: 11pt)
show figure.caption: it => context {
  pad(bottom: 100%)[]
  it.supplement 
  [ ]
  it.counter.display()
  it.separator
  it.body
}
set table(
  columns: (1fr, 1fr),
  inset: 5pt,
  align: center
)
let comment = (
  [ Messpunkt 3 ],
  [ Messpunkt 4, Schalter offen ],
  [ Messpunkt 4, Schalter zu ],
  [ Messpunkt 8, Schalter offen ],
  [ Messpunkt 8, Schalter zu ],
  [ Messpunkt 9 ],
  [ Messpunkt 10 ]
)
let pairs = query(figure.where(kind: image))
  .filter(img => img.body.source.starts-with("assets/simulation"))
  .map(img => {
    image(img.body.source, width: 85%)
    link(img.location(), text(baseline: -2.3pt)[
      #img.caption.supplement
      #(img.caption.counter.at(img.location())).map(str).join()
      ( 
      #heading.supplement 
      #(counter(heading).at(img.location())).map(str).join(".") 
      )
    ])
  })
  .zip(range(1, 8).map(it => {
    figure(
      image("assets/oszillogramme/IMG_00" + str(it) + ".jpg", width: 85%),
      caption: [
        #comment.at(it - 1)
      ]
    )})
  )
  .map(it => table(it.first(), it.last()))
  .rev()

pairs.pop()
[
Obwohl im Experiment nicht alle HF-Wellen sichtbar sind, was der Abtastrate des Oszilloskops
geschuldet ist, sind deutliche Ähnlichkeiten zwischen den Graphen zu erkennen. Durch die
Widerstände $R_1$ und $R_2$ ist die Spannung am Messpunkt von den Eingangssignalen
abgekoppelt, was die Überlagerung der Signale ermöglicht @darc. Ohne die Widerstände gibt es
keinen Spannungsabfall zwischen der NF bzw. HF und dem Messpunkt, wodurch auch die Spannung an
diesen beiden Signalen gleich sein müsste. Ein Unterschied zwischen der Simulation und dem
Experiments ist der Ausschlag der Spannung. Während die Simulation eine Amplitude von $1,5V$
erreicht, sind es beim Experiment nur $0,6V$. Der türkise Kasten oben links zeigt die
Spannung pro Division (Kästchen) @oszilloskop.
]

pairs.pop()
[
Bei der Unterdrückung einer Halbwelle ist ein deutlicher Unterschied zwischen der Simulation
und dem Experiment zu erkennen. Während die obere Einhüllende bei der Simulation konstant bei
$5V$ liegt, bewegt sie sich bei deim Experiment mit. Außerdem wird die Welle bei der
Simulation abgeschnitten, wenn der Transistor in den Sättigungsmodus kommt, während dies beim
Experiment nicht passiert. Der wahrscheinlichste Grund für diese Abweichungen ist die Wahl
eines ungenauen Modells für den Transistor. Genauere Modelle, die aber mit mehr
Implementierungs- und Rechenaufwand verbunden wären, sind etwa das Ebers-Moll-Modell oder das
Gummel-Poon-Modell @bjt-models.
]
pairs.pop()
[
Die Ungenauigkeit des vorherigen Schritts scheint jedoch keinen Einfluss auf das fertig
modulierte Signal gehabt zu haben. Die Simulation braucht zwar einige Zeit um anzuschwingen,
danach ist die Form der Signale jedoch sehr ähnlich. Dieses Anschwingen könnte auch beim
Experiment vorgekommen sein, es lässt sich nur schwer überprüfen. Zum einen sind Teile wie
Kondensatoren in der Simulation nicht zu Beginn voll geladen wie es beim Experiment der Fall
wäre. Zum anderen liefert das Netzteil beim Experiment nicht zuverlässig direkt die volle
Spannung, wodurch ein aussagekräftiger Vergleich der ersten Millisekunden zwischen Simulation
und Experiment nicht möglich ist. Durch den sehr ähnlichen Verlauf der beiden Graphen ist
dieser Schritt trotzdem als Erfolg anzusehen.
]

pairs.pop()
[
Auch bei der Gleichrichtung des AM-Signals sind sich die Simulation und das Experiment
ähnlich. Jedoch wurde, wie schon beim zweiten Schritt der Modulation mit dem Transistor, auch
bei diesem Schritt mit einer Diode ein vereinfachtes Modell verwendet, das nicht ihr
exponentielles Verhältnis zwischen Spannung und Stromstärke beachtet @diode-real.
]

pairs.pop()
[
Die Zacken im Oszillogramm stellen das gleiche dar wie die dickere Linie im Graph der
Simulation, nämlich die Verbindung der Spitzen des vorherigen Schritts mit dem Kondensator
$C_1$, bei dem die Spannung zwischen den Spitzen langsam abfällt.
]

pairs.pop()
[
Wieder gibt es starke Ähnlichkeiten. Dass die Zacken weg sind bzw. die Linie nicht mehr so
dick ist, zeugt von einer erfolgreichen Glättung der Spannungen.
]

pairs.pop()
[
Bei diesem Messergebniss fällt auf, dass der Graph des Experiments aus diesem und dem
vorherigen Schritt identisch aussehen während dies nicht bei der Simulation der Fall ist. Wie
schon am Ende von @Gleichspannungsanteil erwähnt, stabilisiert sich die Simulation um
$0V$, der einzige Unterschied zwischen diesem und dem vorherigen Schritt ist also ein
Gleichspannungsanteil. Da das Oszilloskop nur den Verlauf der Spannung und nicht den
Gleichspannungsanteil darstellt, können die Messergebnisse dieses Schrittes als gleich
angesehen werden.
]

}

_(Alle Messergebnisse des Oszilloskops sind aus eigener Darstellung)_

= Bewertung der Ergebnisse

Wie man sehen kann, lässt sich ein Schaltkreis zur Amplitudenmodulation und -demodulation
schon mit einem einfachen Modell durchaus mit der Methode der kleinen Schritte auf
elektrischer Ebene simulieren. Diese Methode eignet sich jedoch nur zur Überprüfung eines
bereits gegebenen Schaltkreises, da besonders die Stärke der Spannung nicht unbedingt mit der
eines echten Schaltkreises übereinstimmt, was etwa an parasitären Effekten der Komponenten
liegen kann, die in der Simulation nicht berücksichtigt werden @parasit. Diese Methode
eignet sich nicht zur Entwicklung eines neuen Schaltkreises, da der Aufwand zur Aufstellung
der Formeln für die Berechnung der Spannungen mithilfe der Knotenanalyse sehr hoch ist.
Außerdem ist eine Erweiterung eines bestehenden Schaltkreises schwierig zu implementieren, da
alte Formeln verändert werden müssen, um etwa die Kirchhoffsche Knotenregel für die
Erweiterung einzuhalten. Für diese Anwendungen ist eine Schaltungssimulation wie SPICE besser
geeignet, da bei dieser die Gleichungen der einzelnen Knoten automatisch in eine Matrix
eingefügt werden können, die wiederum die Spannungen aller Knoten in einem einzigen Schritt
berechnen kann @spice[Kapitel 1.3-1.4]. Durch diese Systematik kann dieses Verfahren
einfacher von einem Computer automatisiert werden.

#pagebreak()

#show bibliography: set heading(numbering: "1.")
#show bibliography: set grid.cell(breakable: false)
#bibliography(
  "literaturverzeichnis.yml",
  title: "Literaturverzeichnis",
  style: "ieee"
)

#pagebreak()

#show outline: set heading(numbering: "1.", outlined: true)
#show outline.entry: it => {
  let el = it.element
  let num = numbering(
    el.numbering, 
    ..counter(figure.where(kind: image)).at(el.location())
  )
  let c = el.caption
  link(el.location())[
    #c.supplement #num#c.separator #c.body.children.at(1) 
    #box(it.fill, width: 1fr) #counter(page).at(el.location()).last() \
  ]
}
#outline(
  title: "Abbildungsverzeichnis",
  target: figure.where(kind: image)
)

\
_ 
Hinweise: 
- Alle Schaltkreise wurden mit KiCad erstellt. 
- Der Code für die Erstellung der Graphen findet sich im Anhang.
- Das verwendete Oszilloskop ist das MiniDSO DS202.
_

#pagebreak()

= Anhang

*Aufbau Signalgeneratoren*
#figure(
  image("assets/schaltkreise/signalgeneratoren_#2.jpg", width: 50%),
  caption: [
    NF- und HF-Signalgeneratoren #Quelle
  ]
) <Signalgeneratoren>

*NF-Generator*
#figure(
  image("assets/schaltkreise/nf-schaltkreis.jpg", width: 50%),
  caption: [
    Schaltkreis des NF-Generators #Quelle @nfgen
  ]
)

*HF-Generator*
#figure(
  image("assets/schaltkreise/hf-schaltkreis.jpg", width: 70%),
  caption: [
    Schaltkreis des HF-Generators #Quelle @colpitt
  ]
)

*modulation.c*
#codeblock("code/src/modulation/modulation.c")

#pagebreak()

*demodulation.c*
#codeblock("code/src/demodulation/demodulation.c")

#v(1fr)

= Erklärung

#rect(
  width: 100%,
  height: 12em,
)[
  #par(leading: normal)[
    Ich versichere, dass ich die vorgelegte Seminararbeit persönlich und unverfälscht
    verfasst, sämtliche hierfür zu Hilfe genommene gedruckte sowie digitale Quellen im
    Literaturverzeichnis angegeben und die aus diesen Quellen stammenden Zitate oder
    Belegstellen für sinngemäß wiedergegebene Inhalte in meiner Seminararbeit als
    solche kenntlich gemacht habe. Die Seminararbeit ist in dieser oder einer ähnlichen
    Form in keinem anderen Kurs des diesjährigen oder eines vorhergehenden
    Abiturjahrgangs vorgelegt worden.
  ]
  #box(width: 9em, line(length: 100%))
  , den #h(1em)
  #box(width: 9em, line(length: 100%)) 
  #h(1fr) 
  #box(width: 14em, line(length: 100%))
]
