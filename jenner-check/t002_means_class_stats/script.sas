/* Summary statistics block from 47.sas. The original uses
       proc means data=extrusion mean std; class Size Feed; var &responses;
   where &responses expands to the full list of measured variables.
   That macro list is written out here so the step runs standalone. */

title "Summary statistics by Size and Feed";

proc means data=extrusion mean std;
    class Size Feed;
    var ER Hardness Crispiness L a b Bulk_Density WAI WSI SME Torque Die_Temp;
run;
