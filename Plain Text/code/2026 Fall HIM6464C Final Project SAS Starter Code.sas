/*************************************************************************/
/* HIM 6464C Final Project                                               */
/* Evidence-Based Quality Improvement Analytics Project                  */
/*************************************************************************/

/* Name(s): Sydni Davis, Julia Parys, & Ketwana Smith 
*/

/* Group #: 8 
*/

/* GitHub URL: https://github.com/Skdavis02/HIM6464_Final_Project_Group8
*/

 /* Research Question: 
   Among patients eligible for breast cancer screening,
   are those with prior breast imaging completed outside
   the health system less likely to be documented as
   up-to-date on breast cancer screening after adjusting
   for age, insurance type, rurality, annual wellness visit
   completion, and no-show history?
*/

/*************************************************************************/
/* LIBNAME STATEMENT                                                     */
/*************************************************************************/

libname final "/home/u64291420";

/*************************************************************************/
/* ODS HTML SETUP                                                       */
/*************************************************************************/

ods html path="/home/u64291420"
file="Final_Project.html"
style=htmlblue;

title;
footnote;

/* Added by Sydni Davis
   11/09/2026

   Completed initial SAS project setup:
   - Added group member information
   - Added GitHub repository URL
   - Added research question
   - Updated LIBNAME statement for SAS OnDemand
   - Updated ODS HTML output path
   - Verified connection to the BC dataset
   - Confirmed HTML output file generation
*/

/*************************************************************************/
/* PART 1: RESEARCH QUESTION                                         */
/*************************************************************************/

ods text = "
^{style [fontweight=bold fontsize=14pt] Research Question}

Research Question:

   Among patients eligible for breast cancer screening,
   are those with prior breast imaging completed outside
   the health system less likely to be documented as
   up-to-date on breast cancer screening after adjusting
   for age, insurance type, rurality, annual wellness visit
   completion, and no-show history?
   
Hypothesis:

   Patients with prior breast imaging completed outside
   the health system will have lower odds of being
   documented as up-to-date on breast cancer screening
   compared with patients without prior outside-system
   imaging after adjusting for age, insurance type,
   rurality, annual wellness visit completion, and
   no-show history.
";

/* Added by Sydni Davis
   11/09/2026

   Added project research question and hypothesis
   related to breast cancer screening documentation
   and prior imaging completed outside the health system.
   
*/

/*************************************************************************/
/* PART 2: ANALYSIS	                                                     */
/*************************************************************************/

ods text = "
^{style [fontweight=bold fontsize=14pt] Methods}

Data Preparation and Formats";




/*************************************************************************/
/* TABLE 1: DESCRIPTIVE ANALYSIS                                        */
/*************************************************************************/

title1 "Table 1. Study Population Characteristics";

proc freq data=final.bc_data;
tables ...
;
run;

/*************************************************************************/
/* GRAPH 1                                                              */
/*************************************************************************/

title1 "Figure 1";

proc sgplot data=final.bc_data;
...
run;

/*************************************************************************/
/* GRAPH 2                                                              */
/*************************************************************************/

title1 "Figure 2";

proc sgplot data=final.bc_data;
...
run;

/*************************************************************************/
/* CRUDE LOGISTIC REGRESSION                                            */
/*************************************************************************/

title1 "Crude Logistic Regression";

proc logistic data=final.bc_data descending;
...
run;

/*************************************************************************/
/* ADJUSTED LOGISTIC REGRESSION                                         */
/*************************************************************************/

title1 "Adjusted Logistic Regression";

proc logistic data=final.bc_data descending;
...
run;


/*************************************************************************/
/* PART 3: EHR DATA VALIDITY                                         */
/*************************************************************************/

ods text = "
^{style [fontweight=bold fontsize=14pt] EHR Data Validity Assessment}

Write here
";

/*************************************************************************/
/* PART 4: EXECUTIVE RECOMMENDATION                                  */
/*************************************************************************/

ods text = "
^{style [fontweight=bold fontsize=14pt] Executive Recommendation}

Include:

* Summary of findings
* Recommended interventions
* Data infrastructure recommendations
* Metrics to monitor
* Final recommendation
";

/*************************************************************************/
/* PART 5: AI EVALUATION			                                     */
/*************************************************************************/

ods text = "
^{style [fontweight=bold fontsize=14pt] Executive Recommendation}

Discuss the following 1-2 paragraphs:
•	Why that AI platform was selected instead of the others
•	What the AI did well
•	What information was missing
•	What information required verification
•	Any potential inaccuracies
•	Whether the output was appropriate for the audience

";
/*************************************************************************/
/* CLOSE ODS                                                            */
/*************************************************************************/

ods html close;
