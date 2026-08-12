data GPW.KGHM_R_M_T;
set GPW.kghm(keep=Data Kurs_otwarcia VAR8);
kurs_sredni = (Kurs_otwarcia + VAR8)/2;
nowa_data = INPUT(Data, yymmdd10.);
tydzien=week(nowa_data);
miesiac=month(nowa_data);
rok=year(nowa_data);
drop Data;
format nowa_data yymmdd10.;
run;

libname GPW 'H:\SAS\KGHM';
proc means data=gpw.kghm_r_m_t;
run;
proc means data=gpw.kghm_r_m_t;
/* DEFINIOWANIE ZMIENNYCH */
var Kurs_sredni;
run;
proc means data=gpw.kghm_r_m_t;
/*GRUPOWANIE DANYCH*/
by rok;
/* DEFINIOWANIE ZMIENNYCH */
var Kurs_sredni;
run;

data GPW.KGHM_2000;
set GPW.kghm_r_m_t(drop=tydzien);
where rok=2000;
run;
proc print data=GPW.KGHM_2000;/* PROC STEP Wyœwietla data set test1*/
run;
data GPW.KGHM_2001;
set GPW.kghm_r_m_t(drop=rok);
where ((nowa_data >= '01jan2001'd) and (nowa_data <= '31dec2021'd));
run;
proc print data=GPW.KGHM_2001; /* PROC STEP Wyœwietla data set test1*/
run;

proc means data=gpw.kghm_2000;
/*Grupowanie danych*/
by rok miesiac;
/*Definiowanie zmiennych*/
var Kurs_sredni;
run;

proc means data=gpw.kghm_2001;
/*Grupowanie danych*/
by miesiac tydzien;
/*Definiowanie zmiennych*/
var Kurs_sredni;
run;

proc means data=gpw.kghm_r_m_t;
/* Grupowanie danych */
by rok miesiac;
/* Definiowanie zmiennych */
var Kurs_sredni;
output out = gpw.statystyki;
run;
proc print data=gpw.statystyki; /* PROC STEP Wyœwietla data set test1*/
run;

proc means data=gpw.kghm_r_m_t median;
by rok miesiac;
var Kurs_sredni;
output out = gpw.statystyki2 median =;
format Kurs_sredni 8.2;
run;
proc print data=gpw.statystyki2;
run;

data GPW.khgmstopazwrotuiprzyrosty2000;
retain kursPoczatkowy;
retain kursKoncowy;
set GPW.kghm_2000 end=eof curobs=observ1;
if observ1 = 1 then do;
kursPoczatkowy = Kurs_sredni;
end;
if eof then do;
kursKoncowy = Kurs_sredni;
stopaZwrotu = ((kursKoncowy - kursPoczatkowy)/kursPoczatkowy)*100;
end;
przyrostAbsolutny = Kurs_sredni - kursPoczatkowy;
przyrostWzgledny = (Kurs_sredni - kursPoczatkowy)/kursPoczatkowy;
run;
proc print data=gpw.kghmstopazwrotuiprzyrosty2000;
run;

%MACRO addTables;
%DO i = 1997 %TO 2026;
data GPW.KGHM_&i;
set GPW.kghm_r_m_t(drop=tydzien);
where rok = &i;
run;
%END;
%MEND addTables;
%addTables;


/* wszystko to samo dla 2005 i 2006, to co bylo dla 2000 i 2001, mediane zrobic dla wartosci miesiecznych i stope zwrotu */
data GPW.KGHM_R_M_T;
set GPW.kghm(keep=Data Kurs_otwarcia VAR8);
kurs_sredni = (Kurs_otwarcia + VAR8)/2;
nowa_data = INPUT(Data, yymmdd10.);
tydzien=week(nowa_data);
miesiac=month(nowa_data);
rok=year(nowa_data);
drop Data;
format nowa_data yymmdd10.;
run;

libname GPW 'H:\SAS\KGHM';
proc means data=gpw.kghm_r_m_t;
run;
proc means data=gpw.kghm_r_m_t;
/* DEFINIOWANIE ZMIENNYCH */
var Kurs_sredni;
run;
proc means data=gpw.kghm_r_m_t;
/*GRUPOWANIE DANYCH*/
by rok;
/* DEFINIOWANIE ZMIENNYCH */
var Kurs_sredni;
run;

data GPW.KGHM_2005;
set GPW.kghm_r_m_t(drop=tydzien);
where rok=2005;
run;
proc print data=GPW.KGHM_2005;/* PROC STEP Wyœwietla data set test1*/
run;
data GPW.KGHM_2006;
set GPW.kghm_r_m_t(drop=rok);
where ((nowa_data >= '01jan2006'd) and (nowa_data <= '31dec2006'd));
run;
proc print data=GPW.KGHM_2006; /* PROC STEP Wyœwietla data set test1*/
run;

proc means data=gpw.kghm_2005;
/*Grupowanie danych*/
by rok miesiac;
/*Definiowanie zmiennych*/
var Kurs_sredni;
run;

proc means data=gpw.kghm_2006;
/*Grupowanie danych*/
by miesiac tydzien;
/*Definiowanie zmiennych*/
var Kurs_sredni;
run;

proc means data=gpw.kghm_r_m_t;
/* Grupowanie danych */
by rok miesiac;
/* Definiowanie zmiennych */
var Kurs_sredni;
output out = gpw.statystyki;
run;
proc print data=gpw.statystyki; /* PROC STEP Wyœwietla data set test1*/
run;

proc means data=gpw.kghm_r_m_t median;
by rok miesiac;
var Kurs_sredni;
output out = gpw.statystyki2 median =;
format Kurs_sredni 8.2;
run;
proc print data=gpw.statystyki2;
run;

data GPW.khgmstopazwrotuiprzyrosty2005;
retain kursPoczatkowy;
retain kursKoncowy;
set GPW.kghm_2005 end=eof curobs=observ1;
if observ1 = 1 then do;
kursPoczatkowy = Kurs_sredni;
end;
if eof then do;
kursKoncowy = Kurs_sredni;
stopaZwrotu = ((kursKoncowy - kursPoczatkowy)/kursPoczatkowy)*100;
end;
przyrostAbsolutny = Kurs_sredni - kursPoczatkowy;
przyrostWzgledny = (Kurs_sredni - kursPoczatkowy)/kursPoczatkowy;
run;
proc print data=gpw.kghmstopazwrotuiprzyrosty2005;
run;

data GPW.khgmstopazwrotuiprzyrosty2006;
retain kursPoczatkowy;
retain kursKoncowy;
set GPW.kghm_2006 end=eof curobs=observ1;
if observ1 = 1 then do;
kursPoczatkowy = Kurs_sredni;
end;
if eof then do;
kursKoncowy = Kurs_sredni;
stopaZwrotu = ((kursKoncowy - kursPoczatkowy)/kursPoczatkowy)*100;
end;
przyrostAbsolutny = Kurs_sredni - kursPoczatkowy;
przyrostWzgledny = (Kurs_sredni - kursPoczatkowy)/kursPoczatkowy;
run;
proc print data=gpw.kghmstopazwrotuiprzyrosty2006;
run;


/* POCZATEK LAB 5 */

goptions reset=all htitle=12pt htext=10pt;
title "Wykres notowan dla 2000 roku";
axis1 label=("Dni w roku") minor=(n=14);
axis2 label=(angle=90 "Kurs") minor=(n=14);
symbol interpol=join height=100;
proc gplot data=GPW.KGHM_2000;
plot Kurs_sredni*nowa_data / haxis=axis1 vaxis=axis2;
run;
