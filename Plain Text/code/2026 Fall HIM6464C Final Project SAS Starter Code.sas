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

/************************************************************/
/* PART 2: ANALYSIS */
/************************************************************/

ods text = "
^{style [fontweight=bold fontsize=14pt] Methods}

Data Preparation and Formats";

ods text="
Data were reviewed using PROC CONTENTS and PROC FREQ
to verify variable coding, completeness, and
distribution characteristics. Variable labels were
applied to improve readability, and a custom format
was created for No_Show_History to provide descriptive
reporting categories.";

/* Review dataset structure */

proc contents data=final.bc;
run;

/* Review variable distributions */

proc freq data=final.bc;
tables
    Up_To_Date_Screening
    Prior_Imaging_Outside_System
    Insurance
    Rural_Urban
    Annual_Wellness_Visit
    No_Show_History
    / missing;
run;

/* Create formats */

proc format;
value noshowfmt
    0 = "0 Missed Appointments"
    1 = "1 Missed Appointment"
    2 = "2 Missed Appointments";
run;

/* Apply labels and formats */



data bc_data;
    set final.bc;

    label
        Patient_ID                   = "Patient Identifier"
        Age                          = "Patient Age (Years)"
        Race_Ethnicity               = "Race/Ethnicity"
        Insurance                    = "Primary Insurance Type"
        Rural_Urban                  = "Residence Classification"
        Clinic_ID                    = "Clinic Identifier"
        Annual_Wellness_Visit        = "Annual Wellness Visit Completed"
        No_Show_History              = "Number of Missed Appointments"
        PCP_Assigned                 = "Primary Care Provider Assigned"
        Reminder_Sent                = "Screening Reminder Sent"
        Up_To_Date_Screening         = "Up-to-Date on Breast Cancer Screening"
        Prior_Imaging_Outside_System = "Prior Imaging Completed Outside Health System"
        Prior_Imaging_Available      = "Prior Imaging Available to Clinicians"
        Callback_Required            = "Callback Required After Screening"
        Additional_Imaging           = "Additional Imaging Performed"
        Biopsy_Recommended           = "Biopsy Recommended"
        Follow_Up_Completed          = "Follow-Up Completed"
        HIE_Connected                = "Health Information Exchange Connected"
        Imaging_Record_Complete      = "Imaging Record Complete"
        EHR_Data_Validated           = "Electronic Health Record Data Validated"
        Missed_Screening_Opportunity = "Missed Screening Opportunity"
        Potential_Data_Quality_Issue = "Potential Data Quality Issue";

    format No_Show_History noshowfmt.;
run;


/*************************************************************************/
/* TABLE 1: DESCRIPTIVE ANALYSIS                                        */
/*************************************************************************/

title1 "Table 1. Study Population Characteristics";

ods text="
^{style [fontweight=bold fontsize=12pt] Table 1. Study Population Characteristics}

Table 1 summarizes the demographic and healthcare
utilization characteristics of patients included in
the breast cancer screening analysis.";

/* Age Summary */

proc means data=bc_data n mean std min max;
    var Age;
run;

/* Categorical Variables */

proc freq data=bc_data;
    tables
        Race_Ethnicity
        Insurance
        Rural_Urban
        Annual_Wellness_Visit
        No_Show_History
        PCP_Assigned
        Reminder_Sent
        Up_To_Date_Screening
        Prior_Imaging_Outside_System
        / nocum;
run;

/* Narrative Interpretation */

ods text="
The study population included 500 patients eligible
for breast cancer screening. Patient demographic,
insurance, geographic, and healthcare utilization
characteristics are summarized above. The descriptive
analysis provides context for evaluating factors
associated with breast cancer screening compliance,
including prior imaging completed outside the health
system.";

data Table1_StudyPopulation;
    set bc_data;

    keep Age
         Race_Ethnicity
         Insurance
         Rural_Urban
         Annual_Wellness_Visit
         No_Show_History
         Up_To_Date_Screening
         Prior_Imaging_Outside_System;
run;

proc export
    data=Table1_StudyPopulation
    outfile="/home/u64291420/Table1_StudyPopulation.csv"
    dbms=csv
    replace;
run;


/************************************************************************/
/* TABLE 2: RESEARCH QUESTION ANALYSIS                                  */
/************************************************************************/

title1 "Table 2. Association Between Prior Imaging Outside the Health System and Screening Status";

proc freq data=bc_data;
    tables Prior_Imaging_Outside_System*
           Up_To_Date_Screening / chisq;
run;

ods text="
Table 2 presents the relationship between prior imaging
completed outside the health system and up-to-date breast
cancer screening status. A chi-square test was performed
to evaluate whether screening status differed between
patients with and without prior outside-system imaging.";


/*************************************************************************/
/* GRAPH 1: SCREENING STATUS BY PRIOR OUTSIDE IMAGING                                                             */
/*************************************************************************/

title1 "Figure 1. Breast Cancer Screening Status by Prior Imaging Outside the Health System";

proc sgplot data=bc_data;
    vbar Prior_Imaging_Outside_System /
        group=Up_To_Date_Screening
        groupdisplay=cluster
        datalabel;

    xaxis label="Prior Imaging Outside Health System";
    yaxis label="Number of Patients";
run;

ods text="
Figure 1 displays the distribution of breast cancer
screening status among patients with and without prior
imaging completed outside the health system. This figure
provides an initial visual assessment of the relationship
between external imaging history and documented screening
compliance.";


proc freq data=bc_data noprint;
    tables Prior_Imaging_Outside_System*
           Up_To_Date_Screening
           / out=Table2_ResearchQuestion;
run;

proc export
    data=Table2_ResearchQuestion
    outfile="/home/u64291420/Table2_ResearchQuestion.csv"
    dbms=csv
    replace;
run;



/*************************************************************************/
/* GRAPH 2: BREAST CANCER SCREENING STATUS BY ANNUAL WELLNESS VISIT                                                           */
/*************************************************************************/

title1 "Figure 2. Breast Cancer Screening Status by Annual Wellness Visit Completion";

proc sgplot data=bc_data;
    vbar Annual_Wellness_Visit /
        group=Up_To_Date_Screening
        groupdisplay=cluster
        datalabel;

    xaxis label="Annual Wellness Visit Completion";
    yaxis label="Number of Patients";
run;

ods text="
Figure 2 displays breast cancer screening status among
patients who did and did not complete an annual wellness
visit during the measurement period. Completion of an
annual wellness visit may influence preventive care
utilization, including adherence to recommended breast
cancer screening guidelines.";


/*************************************************************************/
/* CRUDE LOGISTIC REGRESSION                                            */
/*************************************************************************/

title1 "Crude Logistic Regression";

proc logistic data=bc_data descending;

    class Prior_Imaging_Outside_System (ref='No') /
          param=ref;

    model Up_To_Date_Screening =
          Prior_Imaging_Outside_System;

run;

ods text="
The crude logistic regression model examined the
association between prior imaging completed outside
the health system and up-to-date breast cancer screening
status. Patients with prior outside-system imaging had
lower odds of being documented as up-to-date on breast
cancer screening compared with patients without prior
outside-system imaging (OR=0.853, 95% CI: 0.534-1.362).
However, this association was not statistically
significant (p=0.5049).";


/*************************************************************************/
/* ADJUSTED LOGISTIC REGRESSION                                         */
/*************************************************************************/

title1 "Adjusted Logistic Regression";

proc logistic data=bc_data descending;

    class
        Prior_Imaging_Outside_System (ref='No')
        Insurance (ref='Commercial')
        Rural_Urban (ref='Urban')
        Annual_Wellness_Visit (ref='No')
        / param=ref;

    model Up_To_Date_Screening =
        Prior_Imaging_Outside_System
        Age
        Insurance
        Rural_Urban
        Annual_Wellness_Visit
        No_Show_History;

run;

ods text="
The adjusted logistic regression model examined the
association between prior imaging completed outside the
health system and up-to-date breast cancer screening
status after controlling for age, insurance type,
rurality, annual wellness visit completion, and no-show
history. Prior imaging completed outside the health
system was not significantly associated with screening
status (OR=0.842, 95% CI: 0.519-1.365, p=0.4852).

Several adjustment variables demonstrated significant
associations with screening status. Patients who
completed an annual wellness visit had greater odds of
being up-to-date on breast cancer screening (OR=1.568,
95% CI: 1.008-2.441, p=0.0461). Rurality (OR=0.607,
95% CI: 0.393-0.937, p=0.0240) and no-show history
(OR=0.740, 95% CI: 0.565-0.969, p=0.0288) were also
significantly associated with screening compliance.";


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
