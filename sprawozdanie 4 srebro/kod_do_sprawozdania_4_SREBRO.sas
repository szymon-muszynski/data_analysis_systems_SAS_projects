/* 1. DEFINICJA BIBLIOTEKI I IMPORT DANYCH                              */

libname Srebro 'H:\SAS\srebro';

proc import datafile="H:\SAS\srebro\srebro.csv"
    out=Srebro.dane_raw
    dbms=csv replace;
    getnames=yes;
run;

/* 2. PRZYGOTOWANIE I OCZYSZCZANIE DANYCH                               */

data Srebro.baza;
    set Srebro.dane_raw;
    
    /* Gwarancja poprawnego odczytu daty w formacie SAS */
    if vtype(Data)='C' then nowa_data = input(Data, yymmdd10.);
    else nowa_data = Data;
    format nowa_data yymmdd10.;
    
    rok = year(nowa_data);
    cena = Zamkniecie; /* Jako wycenê srebra bierzemy cenê zamkniêcia */
    
    /* Oczyszczanie: usuniêcie obserwacji z brakuj¹c¹ cen¹ lub dat¹ */
    if missing(cena) or missing(nowa_data) then delete;
    
    /* Zostawiamy tylko badane lata */
    if rok in (2019, 2020);
    
    keep nowa_data rok cena;
run;

proc sort data=Srebro.baza; by nowa_data; run;

/* Podzia³ na lata */
data Srebro.srebro_2019; set Srebro.baza; where rok=2019; run;
data Srebro.srebro_2020; set Srebro.baza; where rok=2020; run;

/* 3. ANALIZA DLA ROKU 2019 (DANE DZIENNE I TYGODNIOWE)                 */

/* --- 2019: Dane dzienne --- */
proc expand data=Srebro.srebro_2019 out=Srebro.srebro_2019_dzien from=day;
    id nowa_data;
    convert cena;
run;

ods graphics on;
title "Regresja liniowa srebra - Rok 2019 (Dane dzienne)";
proc reg data=Srebro.srebro_2019_dzien plots(only)=fitplot;
    model cena = nowa_data;
run;
quit;

/* --- 2019: Dane tygodniowe --- */
proc expand data=Srebro.srebro_2019 out=Srebro.srebro_2019_tydzien from=day to=week;
    id nowa_data;
    convert cena;
run;

title "Regresja liniowa srebra - Rok 2019 (Dane tygodniowe)";
proc reg data=Srebro.srebro_2019_tydzien plots(only)=fitplot;
    model cena = nowa_data;
run;
quit;

/* 4. ANALIZA DLA ROKU 2020 (DANE DZIENNE I TYGODNIOWE)                 */

/* --- 2020: Dane dzienne --- */
proc expand data=Srebro.srebro_2020 out=Srebro.srebro_2020_dzien from=day;
    id nowa_data;
    convert cena;
run;

title "Regresja liniowa srebra - Rok 2020 (Dane dzienne)";
proc reg data=Srebro.srebro_2020_dzien plots(only)=fitplot;
    model cena = nowa_data;
run;
quit;

/* --- 2020: Dane tygodniowe --- */
proc expand data=Srebro.srebro_2020 out=Srebro.srebro_2020_tydzien from=day to=week;
    id nowa_data;
    convert cena;
run;

title "Regresja liniowa srebra - Rok 2020 (Dane tygodniowe)";
proc reg data=Srebro.srebro_2020_tydzien plots(only)=fitplot;
    model cena = nowa_data;
run;
quit;

ods graphics off;
title;
