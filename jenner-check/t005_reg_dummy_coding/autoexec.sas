options obs=100;
options nodate nonumber;

/* ---------------------------------------------------------------
   Sample rice-extrusion data, matching the column shape that the
   original 47.sas reads from the xldata XLSX libname (factors Size,
   Feed, Run, Rep and the measured responses ER, Hardness, ...).
   This stands in for the local Extrusion_Raw_Data workbook so the
   analysis runs anywhere; the steps below are unchanged.
   --------------------------------------------------------------- */
data extrusion;
  length Size $4 Feed $4;
  input Size $ Feed $ Run Rep ER Hardness Crispiness L a b
        Bulk_Density WAI WSI SME Torque Die_Temp;
  datalines;
2mm 17 1 1 4.21 32.5 18.2 72.1 1.8 14.2 0.142 6.31 18.4 412 28.1 145
2mm 17 1 2 4.05 34.1 17.6 71.4 1.9 14.5 0.151 6.18 17.9 405 29.0 146
2mm 17 2 1 4.33 31.8 18.9 72.6 1.7 13.9 0.138 6.42 18.8 420 27.5 144
2mm 22 1 1 3.78 38.2 15.4 69.8 2.2 15.6 0.168 5.92 16.7 388 32.4 152
2mm 22 1 2 3.65 39.6 14.9 69.1 2.3 15.9 0.174 5.81 16.3 379 33.1 153
2mm 22 2 1 3.88 37.5 15.8 70.2 2.1 15.3 0.162 6.01 17.0 394 31.8 151
3mm 17 1 1 3.52 41.3 13.8 68.4 2.5 16.4 0.181 5.64 15.8 362 35.2 158
3mm 17 1 2 3.41 42.7 13.2 67.7 2.6 16.7 0.188 5.52 15.4 355 36.0 159
3mm 17 2 1 3.61 40.6 14.1 68.9 2.4 16.1 0.176 5.73 16.1 369 34.6 157
3mm 22 1 1 3.12 46.8 11.5 65.2 3.0 18.1 0.205 5.18 14.2 328 39.4 166
3mm 22 1 2 3.01 48.2 10.9 64.5 3.1 18.4 0.212 5.06 13.8 321 40.1 167
3mm 22 2 1 3.22 45.9 11.9 65.9 2.9 17.8 0.198 5.28 14.5 335 38.7 165
;
run;

/* Dummy-coded design matrix, verbatim from the extrusion_reg DATA step
   in 47.sas (reference cell = 2mm / Feed 17). */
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
