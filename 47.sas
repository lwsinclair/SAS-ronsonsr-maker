ods results off;
dm 'log;clear';
dm 'output;clear';
dm 'odsresults; clear';
ods _all_ close;
ods rtf;
ods listing;

options nodate nonumber formchar="|----|+|---+=|-/\<>*";
options nomprint mlogic symbolgen notes; 
ods graphics on;


/*ods rtf file="C:/Users/Ronson.scott/OneDrive - USDA/FPSQ/RiceExtrusion/WholeIndustryRiceExtrusion/99Results_Brokens.rtf" style=journal;
ods pdf file="C:/Users/Ronson.scott/OneDrive - USDA/FPSQ/RiceExtrusion/WholeIndustryRiceExtrusion/99Results_Brokens.pdf" style=journal dpi=300;*/




options nodate nonumber nomprint mlogic symbolgen spool; ods graphics on;

/*=========================================================
  FILE PATHS
=========================================================*/

%let outpath = C:/Users/Ronson.scott/OneDrive - USDA/FPSQ/RiceExtrusion/;

/* RTF + PDF */
ods rtf file="&outpath./MilledRicePuffs/ParticleSize/99Particle_Size_Report.rtf" style=journal; 
ods pdf file="&outpath./MilledRicePuffs/ParticleSize/99Particle_Size_Report.pdf" style=journal dpi=300;

/* Excel */
ods excel file="&outpath./MilledRicePuffs/ParticleSize/99Particle_Size_Tables.xlsx" options(sheet_interval='proc');

/* Plot export folder */
ods listing gpath="&outpath./Paper/MilledFigures";

/*=========================================================
  LIBNAME
=========================================================*/

libname xldata xlsx
"C:/Users/Ronson.scott/OneDrive - USDA/FPSQ/RiceExtrusion/MilledRicePuffs/Extrusion_Raw_Data_2.xlsm";

/*=========================================================
  LOAD DATA
=========================================================*/

%let datasets = ER Hardness Crispiness L a b Bulk_Density WAI WSI SME Torque Die_Temp;

%macro load_all;
%do i=1 %to %sysfunc(countw(&datasets));
    %let d=%scan(&datasets,&i);
    data &d; set xldata.&d; run; quit;
%end;
%mend;

%load_all;

/*=========================================================
  SORT + MERGE
=========================================================*/

%macro sort_all;
%do i=1 %to %sysfunc(countw(&datasets));
    %let d=%scan(&datasets,&i);
    proc sort data=&d; by Size Feed Run Rep; run; quit; %end; %mend;

%sort_all;

data L;
set xldata.L;
L_num = input(L, best12.);
drop L;
rename L_num = L;
run;

data extrusion;
merge &datasets;
by Size Feed Run Rep;
if not missing(&var);
run;
quit;
/*ER
Hardness
Crispiness
L
a
b
Bulk_Density
WAI
WSI
SME
Torque
Die_Temp;

by Size Feed Run Rep;

run;*/

proc contents data=L; run;
proc contents data=ER; run;
/*=========================================================
  RESPONSE LIST
=========================================================*/

%let responses = &datasets;

/*=========================================================
  FIGURE COUNTER
=========================================================*/

%let fig=1;



data extrusion_reg;
set extrusion;

Size_clean = upcase(strip(Size));

/* Reference = SECONDHEAD */
Size_2mm = (Size_clean="2MM");
Size_3mm     = (Size_clean="3MM");

/* FEED LEVELS (ADJUST IF NEEDED) */
Feed_17 = (Feed = "17");
Feed_22 = (Feed = "22");

/* INTERACTIONS */
I2_17 	= Size_2mm*Feed_17;
I2_22	= Size_2mm*Feed_22;
I3_17   = Size_3mm*Feed_17;
I3_22   = Size_3mm*Feed_22;

run;
/*=========================================================
  ANOVA MACRO (FIXED)
=========================================================*/
proc glm data=extrusion;
class Size Feed;
model ER = Size Feed Size*Feed;
run;
quit;

%macro analyze;

%do i=1 %to %sysfunc(countw(&responses));
    %let var=%scan(&responses,&i);


title "ANOVA for &var";

ods output 
    	ModelANOVA 	= _anova_&var	
		Diffs 		= diffs_&var
    	LSMeans 	= lsm_&var
		LSMLines 	= tukey_&var;

proc glm data=extrusion plots=interaction plots=diagnostics;


    class Size Feed;

    model &var = Size Feed Size*Feed / ss3 solution;
    store GLMModel_&var;

/* */

	lsmeans Size / adjust=tukey lines cl;

	/**/
    lsmeans Size*Feed /slice=Size pdiff;
    lsmeans Size*Feed /slice=Feed pdiff;

    /* FIXED LSMEANS */
    lsmeans Size*Feed / pdiff adjust=tukey cl;


run;
quit;

proc sort data=lsm_&var; by Size; run;
proc sort data=tukey_&var; by Size; run;
    data final_&var;
        
        merge lsm_&var(rename=(LSMean=Mean StdErr=SE) in=hasMean) 
              tukey_&var;
        by Size;
        
        length Group $10;
		if missing(Line) then Group="";
		else Group=Line;
		/*
        Group = compress(catx('', of Line:)); */
        
        length Mean_SE_Tukey $40;
        Mean_SE_Tukey = put(Mean, 6.2) || "  ± " || put(SE, 6.2) || "  " || Group;
        if hasMean; 
    run;

/* Interaction plots *//*
proc plm restore=GLMModel_&var;
    effectplot interaction(x=Size sliceby=Feed) / clm;
    effectplot interaction(x=Feed sliceby=Size) / clm;
run;*/

/* Mean plots */


proc sgplot data=extrusion;
    styleattrs wallcolor=white;
    vline Size / response=&var stat=mean group=Feed markers;
run;
%end;
/*=========================================================
  REGRESSION DATASET (FIXED)
=========================================================*/
/*

title "&var vs Feed Rate";

proc sgplot data=extrusion_reg;

scatter x=Feed y=&var / group=Size;

reg x=Feed y=&var;

run;

title "&var vs Particle";

proc sgplot data=extrusion_reg;
scatter x=Size y=&var / group=Feed;

xaxis label="Particle Size";
run;
*/
/* Label datasets *//*
data _anova_&var; set _anova_&var; Dependent="&var"; run; data tukey_&var; set tukey_&var; Dependent="&var"; run; 
data lsm_&var; set lsm_&var; Dependent="&var"; run; 



/*==========================
  EXPORT TABLES TO EXCEL
==========================*/

/*ods excel options(sheet_name="_anova_&var"); proc print data=_anova_&var; run; quit;




ods excel options(sheet_name="Tukey_&var"); proc print data=tukey_&var; run; quit;




ods excel options(sheet_name="LSMeans_&var"); proc print data=lsm_&var; run; quit;

ods select all;*/



%let i=%eval(&i+1);
%let var=%scan(&responses,&i);

%end;




%mend

%analyze;


/*=========================================================
  REGRESSION LOOP (FIXED)
=========================================================*/
%macro reg;


title "Regression (Dummy Coding): &var";

proc reg data=extrusion_reg;

model &var =
    Size_2mm Size_3mm
    Feed_17 Feed_22
    I2_17 I2_22
    I3_17 I3_22;
run;
quit;



%mend;

%reg;


/*=========================================================
  SUMMARY STATS
=========================================================*/
proc means data=extrusion mean std;
class Size Feed;
var &responses;
run;

/*=========================================================
  CORRELATION
=========================================================*/
proc corr data=extrusion;
var
ER Bulk_Density
Hardness Crispiness
WAI WSI
L a b
SME Torque Die_Temp;
run;
quit;
/*=========================================================
  CLOSE OUTPUT
=========================================================*/
ods pdf close;
ods rtf close;
ods excel close;

ods graphics off;

libname xldata clear;
