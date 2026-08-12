/* 1. DEFINICJA BIBLIOTEKI W SAS ONDEMAND */

libname ASR '~/ASR';

%let stacja = LEGIONOWO; 


/* 2. MAKRO */
%macro import_rok(rok);

    %do m = 1 %to 12;
        %let mm = %sysfunc(putn(&m,z2.));   

        data praca_temp_&mm;
            infile "~/ASR/k_d_&mm._&rok..csv" 
                dlm=',' dsd truncover encoding='wlatin2';

            length NSP $10 POST $40 ROK $4 MC $2 DZ $2 stat_tmax $1 stat_tmin $1 stat_std $1 stat_gmin $1 stat_odob $1;
            input 
                NSP $ POST $ ROK $ MC $ DZ $       
                tmax stat_tmax $
                tmin stat_tmin $
                srednia stat_std $   
                gmin stat_gmin $
                o_dob stat_odob $
                w_rodz $ g_snieg $   
            ;

            if strip(POST) = "&stacja";
            
            /* Składanie daty */
            DATA_SAS = mdy(input(MC,2.), input(DZ,2.), input(ROK,4.));
            format DATA_SAS yymmdd10.;
            
            keep DATA_SAS POST srednia;
        run;
    %end;

    /* Zlepiamy 12 tabel w jedną dużą tabelę */
    data ASR.dane_&rok;
        set %do m=1 %to 12; %let mm = %sysfunc(putn(&m,z2.)); praca_temp_&mm %end; ;
    run;

%mend import_rok;

/* 3. URUCHOMIENIE MAKRA DLA 3 LAT I POŁĄCZENIE W JEDNĄ BAZĘ */

%import_rok(2021);
%import_rok(2022);
%import_rok(2023);

data ASR.baza_wszystko;
    set ASR.dane_2021 ASR.dane_2022 ASR.dane_2023;
run;

proc sort data=ASR.baza_wszystko;
    by DATA_SAS;
run;

/* 4. UZUPEŁNIANIE BRAKÓW (PROC EXPAND)*/

proc expand data=ASR.baza_wszystko out=ASR.szereg_pelny method=join;
    id DATA_SAS;
    convert srednia = srednia_imputowana; 
run;

/* ==================================================================== */
/* 5. ŚREDNIE RUCHOME I WYRÓWNYWANIE SZEREGU                            */
/* ==================================================================== */
proc expand data=ASR.szereg_pelny out=ASR.szereg_wygladzony;
    id DATA_SAS;
    convert srednia_imputowana = temp_MA7  / transformout=(movave 7);  
    convert srednia_imputowana = temp_MA30 / transformout=(movave 30); 
run;

title "Szereg czasowy temperatur ze srednimi ruchomymi - Stacja: &stacja";
proc sgplot data=ASR.szereg_wygladzony;
    series x=DATA_SAS y=srednia_imputowana / lineattrs=(color=lightgrey) legendlabel="Temp. zrodlowa";
    series x=DATA_SAS y=temp_MA7  / lineattrs=(color=blue thickness=1) legendlabel="Srednia 7-dniowa";
    series x=DATA_SAS y=temp_MA30 / lineattrs=(color=red thickness=2) legendlabel="Srednia 30-dniowa";
    xaxis label="Data";
    yaxis label="Srednia temperatura (C)";
run;
title; 


/* 6. DEKOMPOZYCJA SZEREGU CZASOWEGO */

ods graphics on;
title "Dekompozycja addytywna szeregu - Trend, cyklicznosc i szum";
proc timeseries data=ASR.szereg_pelny out=ASR.dekompozycja plots=(decomp);
    id DATA_SAS interval=day;
    var srednia_imputowana;
    decomp / mode=add; 
run;
title;

/* 7. MODELE OPISUJĄCE ZJAWISKO (PROGNOZOWANIE)*/

title "Model Wintersa - Prognoza temperatur na 30 dni w przod";
proc esm data=ASR.szereg_pelny out=ASR.prognoza_winters lead=30 plot=forecasts;
    id DATA_SAS interval=day;
    forecast srednia_imputowana / model=addwinters; 
run;
title;

title "Model Sezonowy - Prognoza temperatur na 30 dni w przod";
proc esm data=ASR.szereg_pelny out=ASR.prognoza_sezonowy lead=30 plot=forecasts;
    id DATA_SAS interval=day;
    forecast srednia_imputowana / model=seasonal; 
run;
title;
ods graphics off;
