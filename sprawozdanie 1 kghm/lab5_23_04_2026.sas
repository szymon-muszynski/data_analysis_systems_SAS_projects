%MACRO addTables
%DO i = 1997 %TO 2025
data GPW.KGHM_&i;
set GPW.KGHM_r_m_t(drop=tydzien);
where rok =&i;
run;
%END;
%MEND addTables;
%addTables;

%MACRO wykresy;
%DO i = 1997 %TO 2019;
goptions reset=all htitle=12pt htext=10pt;
title "Wykres notowan dla &i roku";
axis1 label=("Dni w roku") minor=(n=14);
axis2 label=(angle=90 "Kurs") minor=(n=14);
symbol interpol=join height=100;
proc gplot data=GPW.KGHM_&i;
plot Kurs_sredni*nowa_data / haxis=axis1 vaxis=axis2;
run;
%END;
%MEND wykresy;
%wykresy;

proc reg data=gpw.kghm_2000;
model kurs_sredni=nowa_data;
run;


/*WYKRESY DO SPRAWOZDANIA*/

title "Sredni kurs KGHM w 2005 roku (wg miesiecy)";
proc sgplot data=gpw.kghm_2005;
    vbar miesiac / response=Kurs_sredni stat=mean datalabel;
    xaxis label="Miesiac";
    yaxis label="Sredni Kurs (PLN)";
run;

title "Sredni kurs KGHM w 2006 roku (wg miesiecy)";
proc sgplot data=gpw.kghm_2006;
    vbar miesiac / response=Kurs_sredni stat=mean datalabel;
    xaxis label="Miesiac";
    yaxis label="Sredni Kurs (PLN)";
run;

ods graphics on; 

title "Regresja liniowa KGHM - Rok 2005";
proc reg data=gpw.kghm_2005 plots(only)=fitplot;
    model Kurs_sredni = nowa_data;
run;
quit;

title "Regresja liniowa KGHM - Rok 2006";
proc reg data=gpw.kghm_2006 plots(only)=fitplot;
    model Kurs_sredni = nowa_data;
run;
quit;

ods graphics off;
title;

title "WYNIKI DLA 2005";
proc print data=gpw.khgmstopazwrotuiprzyrosty2005;
    var stopaZwrotu przyrostAbsolutny przyrostWzgledny;
    where stopaZwrotu is not missing;
run;

title "WYNIKI DLA 2006";
proc print data=gpw.khgmstopazwrotuiprzyrosty2006;
    var stopaZwrotu przyrostAbsolutny przyrostWzgledny;
    where stopaZwrotu is not missing;
run;
title;
