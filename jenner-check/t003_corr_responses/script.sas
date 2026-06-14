/* Correlation matrix across the extrusion responses, verbatim from the
   PROC CORR block at the end of 47.sas. */

title "Correlations among extrusion responses";

proc corr data=extrusion;
var
ER Bulk_Density
Hardness Crispiness
WAI WSI
L a b
SME Torque Die_Temp;
run;
quit;
