/* Dummy-coded regression from the %reg macro in 47.sas. The original
   fits   model &var = Size_2mm Size_3mm Feed_17 Feed_22 I2_17 I2_22
                       I3_17 I3_22;
   against the extrusion_reg design matrix. Shown here for ER. */

title "Regression (Dummy Coding): ER";

proc reg data=extrusion_reg;

model ER =
    Size_2mm Size_3mm
    Feed_17 Feed_22
    I2_17 I2_22
    I3_17 I3_22;
run;
quit;
