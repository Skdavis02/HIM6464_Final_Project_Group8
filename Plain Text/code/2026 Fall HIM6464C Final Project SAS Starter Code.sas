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
association between prior breast imaging completed
outside the health system and up-to-date breast cancer
screening status. Patients with prior outside-system
imaging had lower odds of being documented as up-to-date
on breast cancer screening compared with patients
without prior outside-system imaging (OR=0.853,
95% CI: 0.534-1.362). However, this association was
not statistically significant (p=0.5049), suggesting
that prior outside-system imaging alone was not
associated with screening documentation status in the
unadjusted model.";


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

ods escapechar='^';

ods text = '^{style [fontweight=bold fontsize=14pt] Executive Recommendation}';

ods text = '^{style [fontweight=bold fontsize=12pt] 1. Summary of Findings}';

ods text = 'The analysis examined whether patients who previously completed breast imaging outside the health system were less likely to be documented as up to date on breast cancer screening. Of the 500 patients included in the study, 76.4% were documented as up to date, while 23.6% were not. Although patients with prior outside-system imaging had slightly lower documented screening rates than those without outside-system imaging, the difference was not statistically significant. This finding remained consistent after adjusting for age, insurance type, rurality, annual wellness visit completion, and no-show history (Davis et al., 2026).';

ods text = 'While the findings did not statistically support the original hypothesis, the analysis identified three other factors that deserve the attention of healthcare leadership. Patients living in rural areas had 39.3% lower odds of being documented as up to date on breast cancer screening, while patients who completed an annual wellness visit had 56.8% higher odds. Additionally, each missed appointment was associated with a 26% decrease in the odds of being documented as up to date (Davis et al., 2026).';

ods text = 'These findings suggest that healthcare access, preventive care utilization, and patient engagement may play an important role in documented breast cancer screening compliance. Focusing improvement efforts on these areas could help the health system address screening gaps and improve preventive care among eligible patients.';


/* SECTION 2: RECOMMENDED INTERVENTIONS */

ods text = '^{style [fontweight=bold fontsize=12pt] 2. Recommended Interventions}';

ods text = '^{style [fontweight=bold] Improve Access to Breast Cancer Screening in Rural Communities}';

ods text = 'The organization should consider partnering with local healthcare facilities and offering mobile mammography services in rural communities. Our analysis found that rural patients had 39.3% lower odds of being documented as up to date on breast cancer screening (Davis et al., 2026). Sprague et al. (2021) identified travel distance and limited access to healthcare services as barriers to breast cancer care in rural areas. Bringing screening services closer to patients could reduce transportation barriers, increase screening participation, and help address disparities between rural and urban populations.';

ods text = '^{style [fontweight=bold] Incorporate Breast Cancer Screening into Annual Wellness Visits}';

ods text = 'Patients who completed an annual wellness visit had 56.8% higher odds of being documented as up to date on breast cancer screening (Davis et al., 2026). The organization should use these visits as an opportunity to review screening history, educate patients, and schedule mammograms when needed. EHR reminders could also notify providers when patients are due for screening. The Centers for Disease Control and Prevention (CDC, 2026b) supports the use of provider reminders to increase screening participation. This approach could reduce missed opportunities for preventive care.';

ods text = '^{style [fontweight=bold] Strengthen Patient Outreach and Follow-Up Processes}';

ods text = 'Each missed appointment was associated with a 26% decrease in the odds of being documented as up to date (Davis et al., 2026). The organization should implement an EHR-based follow-up system that identifies patients with overdue screenings or missed appointments. Automated reminders, personal phone calls, and scheduling assistance could help patients overcome barriers to completing screenings. The CDC (2026a) identifies patient reminders as an effective strategy for increasing cancer screening participation. Assigning staff to monitor outstanding referrals and abnormal imaging results could also improve continuity of care and reduce the risk of delayed diagnoses.';


/* SECTION 3: DATA INFRASTRUCTURE RECOMMENDATIONS */

ods text = '^{style [fontweight=bold fontsize=12pt] 3. Data Infrastructure Recommendations}';

ods text = 'The organization should establish standardized documentation practices within the EHR to improve the accuracy and completeness of breast cancer screening data. This could include designated fields for screening dates, imaging results, outside-system imaging, and follow-up status. Strengthening health information exchange with outside healthcare facilities and establishing a process for reviewing and reconciling external imaging records would help distinguish patients who are overdue for screening from those who have completed screening elsewhere but whose records are incomplete.';

ods text = 'The Harvard EHR case study demonstrated how an automated reporting error resulted in incorrect mammogram results being communicated to a patient and her provider, contributing to an 18-month delay in breast cancer diagnosis (MacCready, 2025). To reduce the risk of similar incidents, the organization should regularly review EHR templates and automated reporting processes, notify providers of unfinished reports, and ensure that imaging results are finalized before being communicated to patients.';

ods text = 'The organization should also develop a quality monitoring dashboard that allows leadership to track screening rates by geographic location, annual wellness visit completion, and missed appointment history. The dashboard should identify missing imaging records and unresolved abnormal results that require follow-up. Regular data validation would help ensure that the information being reported is accurate and allow leadership to identify disparities, prioritize resources, and make more informed decisions about future quality improvement initiatives.';


/* SECTION 4: MEASURING SUCCESS */

ods text = '^{style [fontweight=bold fontsize=12pt] 4. Measuring Success}';

ods text = 'To determine whether the recommended interventions are effective, leadership should monitor the following three metrics over the next year. These metrics would help the organization evaluate its progress, identify areas that still need attention, and determine whether additional resources are needed.';

/* Create the performance metrics table */

data work.exec_metrics;
    length Metric $100 Why_It_Matters $300
           Desired_Direction $20;

    Metric = 'Documented breast cancer screening completion rate';
    Why_It_Matters = 'Measures the percentage of eligible patients documented as up to date on breast cancer screening. The current rate is 76.4% (Davis et al., 2026).';
    Desired_Direction = 'Increase';
    output;

    Metric = 'Rural-urban breast cancer screening gap';
    Why_It_Matters = 'Compares documented screening rates between rural and urban patients to determine whether screening disparities are decreasing.';
    Desired_Direction = 'Decrease';
    output;

    Metric = 'Missed appointment rate';
    Why_It_Matters = 'Helps evaluate whether patient outreach, appointment reminders, and scheduling improvements are reducing missed appointments.';
    Desired_Direction = 'Decrease';
    output;
run;

proc report data=work.exec_metrics nowd
    style(report)=[width=100%]
    style(header)=[fontweight=bold]
    style(column)=[vjust=top];

    columns Metric Why_It_Matters Desired_Direction;

    define Metric / display 'Metric'
        style(column)=[cellwidth=28%];

    define Why_It_Matters / display 'Why It Matters'
        style(column)=[cellwidth=54%];

    define Desired_Direction / display 'Desired Direction'
        style(column)=[cellwidth=18% just=center];
run;

ods text = 'Leadership should review these metrics quarterly, compare results with baseline performance, and make adjustments to the recommended interventions as needed.';


/* SECTION 5: FINAL RECOMMENDATION */

ods text = '^{style [fontweight=bold fontsize=12pt] 5. Final Recommendation}';

ods text = 'Based on our findings, we recommend that the Chief Quality Officer invest organizational resources in improving access to breast cancer screening, strengthening patient outreach, and enhancing EHR infrastructure. Our analysis identified rurality, annual wellness visit completion, and missed appointments as significant factors associated with documented screening status (Davis et al., 2026).';

ods text = 'The findings from Sprague et al. (2021) support addressing barriers to care in rural communities, while the Harvard EHR case study highlights the importance of accurate documentation and reliable reporting processes (MacCready, 2025). Investing in these areas could help reduce screening disparities, improve patient safety, and strengthen the reliability of organizational quality measures. Leadership should continue monitoring performance to ensure resources are being used effectively and improvements are sustained.';


/* REFERENCES */

ods text = '^{style [fontweight=bold fontsize=12pt] References}';

ods text = 'Centers for Disease Control and Prevention. (2026a, September 17). ^{style [fontstyle=italic] Client (patient) reminders}. https://www.cdc.gov/cancer/php/interventions/client-reminders.html';

ods text = 'Centers for Disease Control and Prevention. (2026b, September 17). ^{style [fontstyle=italic] Provider reminders}. https://www.cdc.gov/cancer/php/interventions/provider-reminders.html';

ods text = 'Davis, S., Parys, J., & Smith, K. (2026). ^{style [fontstyle=italic] Evidence-based quality improvement analytics project: Breast cancer screening performance} [Unpublished SAS analytical report]. University of Central Florida. https://github.com/Skdavis02/HIM6464_Final_Project_Group8';

ods text = 'MacCready, J. C. (2025, September 10). ^{style [fontstyle=italic] Delayed breast cancer diagnosis due to automated EHR report error}. CRICO. https://www.rmf.harvard.edu/Risk-Prevention-and-Education/Case-Study-Catalog-Page/Case-Study/2025/Delayed-Breast-Cancer-Diagnosis-due-to-Automated-EHR-Report-Error';

ods text = 'Sprague, B. L., Ahern, T. P., Herschorn, S. D., Sowden, M., Weaver, D. L., & Wood, M. E. (2021). Identifying key barriers to effective breast cancer control in rural settings. ^{style [fontstyle=italic] Preventive Medicine, 152}(Pt. 2), Article 106741. https://doi.org/10.1016/j.ypmed.2021.106741';

/*************************************************************************/
/* PART 5: AI EVALUATION			                                     */
/*************************************************************************/

ods text = '^{style [fontweight=bold fontsize=14pt] AI Evaluation}';

ods text = 'I selected ChatGPT to assist with developing the Executive Recommendation based on my experience comparing ChatGPT, Microsoft Copilot, and Claude earlier in the semester. Although all three platforms provided useful information, I felt that ChatGPT did the best job of organizing information, explaining key findings, and connecting related topics. For this project, ChatGPT helped organize our analytical findings, develop recommendations based on those findings, and present the information in a way that would be appropriate for the Chief Quality Officer and the organization''s Quality Improvement Committee. It also helped identify opportunities to strengthen the recommendations by connecting our findings to existing literature, EHR documentation practices, and patient safety concerns. Overall, the output was appropriate for the intended audience because it focused on the major findings and actionable recommendations rather than overwhelming leadership with technical or statistical information.';

ods text = 'Although ChatGPT was helpful throughout this process, the output still required human review and verification. One area that needed additional attention was the distinction between actual breast cancer screening completion and documented screening status within the EHR. This distinction is important because incomplete records do not necessarily mean that a patient has not completed screening. Statistical findings, interpretations, and references also required verification to ensure that the recommendations accurately reflected our analysis and the supporting literature. Another potential concern was that AI could overstate the relationship between variables or present an association as causation. Throughout the process, I reviewed and revised the AI-generated content to ensure that it aligned with our findings and the purpose of the project. This experience reinforced the importance of using generative AI as a supporting tool rather than a replacement for human judgment, critical thinking, and data validation.';

/************************************************************************/
/* APPENDIX A: GENERATIVE AI PROMPTS AND OUTPUTS                          */
/************************************************************************/
ods escapechar='^';

ods text = '^{style [fontweight=bold fontsize=14pt] Appendix A: Generative AI Prompts and Outputs}';

ods text = '^{style [fontweight=bold fontsize=12pt] Purpose of AI Use}';

ods text = 'ChatGPT was used to assist with developing, organizing, and refining the Executive Recommendation. The following appendix documents four prompts submitted to ChatGPT and their corresponding AI-generated responses.';

ods text = 'Formatting note: Tables and headings have been formatted for Markdown, the visual dashboard has been transcribed into text, and interactive citations from the original response are not reproduced. References are retained as generated and have not been independently verified.';

ods text = '^{style [fontweight=bold fontsize=12pt] Prompt 1: Interpretation of Analytical Findings}';

ods text = '^{style [fontweight=bold fontsize=11pt] Original Prompt}';

ods text = 'Interpret the breast cancer screening analysis and summarize the key findings.';

ods text = '^{style [fontweight=bold fontsize=11pt] Original AI-Generated Response}';

ods text = '^{style [fontweight=bold fontsize=11pt] Interpretation of Breast Cancer Screening Analysis}';

ods text = 'The analysis examined breast cancer screening performance among 500 eligible patients to determine whether prior breast imaging completed outside the health system was associated with a lower likelihood of being documented as up to date on breast cancer screening. Overall, 76.4% (382 patients) were documented as up to date, while 23.6% (118 patients) were not.';

ods text = '^{style [fontweight=bold fontsize=11pt] Key Findings}';

data work.ai_appendix_table1;
  length c1 c2 c3 $600;
  c1 = 'Prior outside-system imaging';
  c2 = 'No statistically significant association';
  c3 = 'The findings did not support the original hypothesis that patients with prior outside-system imaging were less likely to be documented as up to date.';
  output;
  c1 = 'Rural residence';
  c2 = '39.3% lower odds';
  c3 = 'Rural patients may face additional barriers to accessing preventive healthcare services.';
  output;
  c1 = 'Annual wellness visit completion';
  c2 = '56.8% higher odds';
  c3 = 'Annual wellness visits may provide opportunities to identify screening needs and coordinate preventive care.';
  output;
  c1 = 'Missed appointments';
  c2 = '26% lower odds per missed appointment';
  c3 = 'Missed appointments may indicate barriers to healthcare access, patient engagement, or continuity of care.';
  output;
run;
proc report data=work.ai_appendix_table1 nowd style(report)=[width=100%];
  columns c1 c2 c3;
  define c1 / display 'Factor';
  define c2 / display 'Analytical Finding';
  define c3 / display 'Interpretation';
run;

ods text = '^{style [fontweight=bold fontsize=11pt] Implications for Healthcare Leadership}';

ods text = 'Although the analysis did not statistically support the original hypothesis, the findings identified several opportunities for quality improvement. Healthcare leadership should consider prioritizing access to breast cancer screening in rural communities, incorporating screening assessments into annual wellness visits, and strengthening patient outreach and appointment follow-up processes.';

ods text = 'Potential interventions include mobile mammography services, partnerships with rural healthcare facilities, EHR-based screening reminders, and targeted outreach to patients with a history of missed appointments.';

ods text = '^{style [fontweight=bold fontsize=11pt] Limitations of EHR-Derived Data}';

ods text = 'An important limitation is that documented screening status may not accurately reflect actual screening completion. Patients may have received mammograms outside the health system without those results being incorporated into their electronic health records. Incomplete documentation, inconsistent data entry, and limitations in health information exchange could affect the accuracy of reported screening performance.';

ods text = 'Additionally, the observed relationships represent associations and do not establish causation. The reported odds should not be interpreted as equivalent changes in screening probability. Confidence intervals and p-values from the final regression output should also be reviewed to confirm the statistical significance and precision of each association.';

ods text = '^{style [fontweight=bold fontsize=11pt] Overall Conclusion}';

ods text = 'The findings suggest that healthcare access, preventive care utilization, and patient engagement are important areas for further investigation and quality improvement. Healthcare leadership should consider targeted interventions addressing these areas while strengthening EHR documentation and data exchange processes. Combining improvements in healthcare delivery with improvements in data quality could help reduce screening disparities and ensure that organizational quality measures more accurately reflect the care patients receive.';

ods text = 'This interpretation is based on the analytical findings provided and has not been independently validated against the original SAS dataset or complete regression output.';

ods text = '^{style [fontweight=bold fontsize=12pt] Prompt 2: Evidence-Based Interventions}';

ods text = '^{style [fontweight=bold fontsize=11pt] Original Prompt}';

ods text = 'Develop evidence-based interventions supported by the analytical findings and literature.';

ods text = '^{style [fontweight=bold fontsize=11pt] Original AI-Generated Response}';

ods text = '^{style [fontweight=bold fontsize=11pt] Evidence-Based Interventions for Improving Breast Cancer Screening}';

ods text = 'Based on the analytical findings, healthcare leadership should prioritize interventions that address barriers to healthcare access, preventive care utilization, and patient engagement. Although prior outside-system imaging was not significantly associated with documented screening status, the findings related to rural residence, annual wellness visit completion, and missed appointments provide opportunities for targeted quality improvement.';

ods text = '^{style [fontweight=bold fontsize=11pt] 1. Improve Access to Breast Cancer Screening in Rural Communities}';

ods text = 'Analytical finding: Rural patients had 39.3% lower odds of being documented as up to date on breast cancer screening.';

ods text = 'Recommended interventions:';

ods text = '- Partner with local healthcare facilities to expand mammography services.';

ods text = '- Implement mobile mammography programs in underserved rural communities.';

ods text = '- Provide transportation assistance to patients experiencing difficulty accessing screening facilities.';

ods text = '- Establish patient navigation services to assist with scheduling and identifying available resources.';

ods text = 'These interventions address potential geographic, transportation, and healthcare access barriers that may contribute to screening disparities.';

ods text = 'Expected outcome: Increased screening participation among rural patients and a reduction in the rural-urban screening gap.';

ods text = '^{style [fontweight=bold fontsize=11pt] 2. Incorporate Breast Cancer Screening into Annual Wellness Visits}';

ods text = 'Analytical finding: Patients who completed an annual wellness visit had 56.8% higher odds of being documented as up to date on breast cancer screening.';

ods text = 'Recommended interventions:';

ods text = '- Implement EHR-based provider reminders for patients due for breast cancer screening.';

ods text = '- Incorporate screening history reviews into annual wellness visit workflows.';

ods text = '- Provide patient education regarding recommended screening intervals.';

ods text = '- Assist patients with scheduling mammograms before completing their wellness visits.';

ods text = 'Annual wellness visits provide an opportunity for healthcare providers to identify preventive care needs, discuss screening recommendations, and address potential barriers to completion.';

ods text = 'Expected outcome: Fewer missed opportunities for preventive care and increased documented screening completion.';

ods text = '^{style [fontweight=bold fontsize=11pt] 3. Strengthen Patient Outreach and Follow-Up Processes}';

ods text = 'Analytical finding: Each missed appointment was associated with a 26% decrease in the odds of being documented as up to date on breast cancer screening.';

ods text = 'Recommended interventions:';

ods text = '- Implement automated appointment reminders through telephone calls, text messages, and patient portals.';

ods text = '- Conduct targeted outreach to patients with overdue screenings or repeated missed appointments.';

ods text = '- Offer flexible scheduling and assistance with rescheduling appointments.';

ods text = '- Assign designated staff to monitor outstanding referrals and abnormal imaging results.';

ods text = 'These interventions could help identify individual barriers to screening, improve patient engagement, and strengthen continuity of care.';

ods text = 'Expected outcome: Reduced missed appointment rates, improved screening participation, and more timely follow-up of abnormal imaging results.';

ods text = '^{style [fontweight=bold fontsize=11pt] Supporting Evidence from the Literature}';

ods text = 'The Community Preventive Services Task Force (CPSTF) recommends several evidence-based interventions to increase breast cancer screening participation.';

data work.ai_appendix_table2;
  length c1 c2 $600;
  c1 = 'Reducing structural barriers';
  c2 = 'Strong evidence supports reducing barriers through mobile mammography, transportation assistance, and alternative screening locations.';
  output;
  c1 = 'Provider reminders';
  c2 = 'Evidence supports notifying healthcare providers when patients are due or overdue for mammography.';
  output;
  c1 = 'Patient reminders';
  c2 = 'A systematic review found a median increase of 14 percentage points in mammography screening following reminder interventions.';
  output;
  c1 = 'Patient navigation';
  c2 = 'Evidence supports navigation services to improve screening participation and advance health equity among underserved populations.';
  output;
run;
proc report data=work.ai_appendix_table2 nowd style(report)=[width=100%];
  columns c1 c2;
  define c1 / display 'Evidence-based strategy';
  define c2 / display 'Supporting evidence';
run;

ods text = '^{style [fontweight=bold fontsize=11pt] Implementation Recommendations}';

ods text = 'Healthcare leadership should consider implementing these interventions through a phased approach. Initial efforts could focus on integrating provider reminders into existing EHR workflows and establishing targeted patient outreach programs. Additional resources could support partnerships with rural healthcare facilities, mobile mammography services, and patient navigation programs.';

ods text = 'The organization should monitor documented screening completion rates, rural-urban screening disparities, and missed appointment rates to evaluate intervention effectiveness.';

ods text = '^{style [fontweight=bold fontsize=11pt] Conclusion}';

ods text = 'The analytical findings and supporting literature provide a rationale for investing in interventions that improve healthcare access, preventive care utilization, and patient engagement. Combining multiple evidence-based strategies could help the organization address screening disparities, improve continuity of care, and strengthen breast cancer screening performance.';

ods text = 'However, the observed associations do not establish causation, and the effectiveness of these interventions within the organization would need to be evaluated following implementation. Leadership should also consider implementation costs, staffing requirements, patient needs, and available organizational resources.';

ods text = '^{style [fontweight=bold fontsize=11pt] References}';

ods text = 'Centers for Disease Control and Prevention. (2026, September 17). Reducing structural barriers planning guide. https://www.cdc.gov/cancer/php/ebi-planning-guides/reducing-structural-barriers-planning-guide.html';

ods text = 'Centers for Disease Control and Prevention. (2026, September 17). Client (patient) reminder planning guide. https://www.cdc.gov/cancer/php/ebi-planning-guides/client-reminder-planning-guide.html';

ods text = 'Centers for Disease Control and Prevention. (2026, September 17). Provider reminder planning guide. https://www.cdc.gov/cancer/php/ebi-planning-guides/provider-reminder-planning-guide.html';

ods text = 'Community Preventive Services Task Force. (2023). Cancer screening: Patient navigation services to increase breast cancer screening and advance health equity. https://stacks.cdc.gov/view/cdc/164181/cdc_164181_DS3.pdf';

ods text = 'The recommendations are based on the supplied analytical findings and publicly available evidence-based guidance. The original SAS regression output and the assigned Sprague et al. article were not independently reviewed for this response.';

ods text = '^{style [fontweight=bold fontsize=12pt] Prompt 3: EHR Infrastructure Improvements and Performance Metrics}';

ods text = '^{style [fontweight=bold fontsize=11pt] Original Prompt}';

ods text = 'Recommend EHR infrastructure improvements and performance metrics.';

ods text = '^{style [fontweight=bold fontsize=11pt] Original AI-Generated Response}';

ods text = '^{style [fontweight=bold fontsize=11pt] EHR Infrastructure Improvements and Performance Metrics}';

ods text = 'Improving electronic health record (EHR) infrastructure is essential to ensuring that breast cancer screening data accurately reflects the care patients receive. Although the analysis did not identify a statistically significant association between prior outside-system imaging and documented screening status, incomplete records and limitations in health information exchange remain potential concerns for data quality, patient safety, and organizational performance.';

ods text = '^{style [fontweight=bold fontsize=11pt] 1. Standardize EHR Documentation}';

ods text = 'The organization should establish standardized documentation practices to improve the accuracy, completeness, and consistency of breast cancer screening information.';

ods text = 'Recommended improvements include:';

ods text = '- Establishing structured fields for screening dates, imaging results, and follow-up status.';

ods text = '- Documenting whether breast imaging was completed internally or at an outside healthcare facility.';

ods text = '- Establishing procedures for reviewing and reconciling incomplete screening records.';

ods text = '- Developing standardized workflows for documenting screening completion and outstanding referrals.';

ods text = 'These improvements would help distinguish patients who are overdue for screening from those who have completed screening elsewhere but whose records remain incomplete.';

ods text = '^{style [fontweight=bold fontsize=11pt] 2. Strengthen Health Information Exchange and Interoperability}';

ods text = 'The organization should improve its ability to exchange patient information with external healthcare facilities, imaging centers, and other healthcare providers.';

ods text = 'Recommended improvements include:';

ods text = '- Expanding participation in health information exchange networks.';

ods text = '- Establishing electronic interfaces with external imaging facilities where feasible.';

ods text = '- Using interoperability standards, such as HL7 FHIR, to support structured information exchange.';

ods text = '- Assigning responsibility for reviewing and reconciling externally received imaging records.';

ods text = 'Improved interoperability could reduce documentation gaps, prevent unnecessary duplicate screenings, and provide healthcare professionals with more complete information when making clinical decisions.';

ods text = '^{style [fontweight=bold fontsize=11pt] 3. Improve Clinical Decision Support and Patient Safety}';

ods text = 'The organization should strengthen EHR-based clinical decision support tools to identify patients requiring screening or follow-up.';

ods text = 'Recommended improvements include:';

ods text = '- Implementing automated reminders for patients due or overdue for breast cancer screening.';

ods text = '- Establishing alerts for abnormal imaging results and unfinished reports.';

ods text = '- Developing closed-loop referral workflows that track imaging orders through completion, result review, and patient notification.';

ods text = '- Routinely testing automated reporting processes and EHR templates for potential errors.';

ods text = 'These improvements could reduce missed opportunities for preventive care and minimize the risk of delayed diagnoses resulting from communication or documentation failures.';

ods text = '^{style [fontweight=bold fontsize=11pt] 4. Establish a Quality Monitoring Dashboard}';

ods text = 'A centralized quality monitoring dashboard would allow healthcare leadership to evaluate breast cancer screening performance, identify disparities, and monitor the effectiveness of quality improvement initiatives.';

ods text = 'The dashboard should allow authorized users to examine screening performance by rurality, age, insurance type, annual wellness visit completion, and missed appointment history. It should also identify missing external imaging records, outstanding referrals, and unresolved abnormal imaging results.';

ods text = 'Regular data validation, role-based access controls, and appropriate privacy and security safeguards should be incorporated into the dashboard''s design.';

ods text = '^{style [fontweight=bold fontsize=11pt] Recommended Performance Metrics}';

data work.ai_appendix_table3;
  length c1 c2 c3 $600;
  c1 = 'Documented breast cancer screening completion rate';
  c2 = 'Percentage of eligible patients documented as up to date on screening';
  c3 = 'Increase';
  output;
  c1 = 'Rural-urban screening gap';
  c2 = 'Absolute percentage-point difference between rural and urban documented screening rates';
  c3 = 'Decrease';
  output;
  c1 = 'Missed appointment rate';
  c2 = 'Percentage of scheduled appointments classified as no-shows';
  c3 = 'Decrease';
  output;
  c1 = 'Annual wellness visit completion rate';
  c2 = 'Percentage of eligible patients who complete an annual wellness visit during the measurement period';
  c3 = 'Increase';
  output;
  c1 = 'External imaging reconciliation rate';
  c2 = 'Percentage of identified external imaging records successfully reconciled within the EHR';
  c3 = 'Increase';
  output;
  c1 = 'Abnormal imaging follow-up rate';
  c2 = 'Percentage of abnormal imaging results receiving appropriate follow-up within an established timeframe';
  c3 = 'Increase';
  output;
  c1 = 'EHR documentation completeness rate';
  c2 = 'Percentage of applicable patient records containing all required screening documentation fields';
  c3 = 'Increase';
  output;
run;
proc report data=work.ai_appendix_table3 nowd style(report)=[width=100%];
  columns c1 c2 c3;
  define c1 / display 'Performance metric';
  define c2 / display 'Measurement';
  define c3 / display 'Desired direction';
run;

ods text = '^{style [fontweight=bold fontsize=11pt] Priority Metrics for Healthcare Leadership}';

ods text = 'Although all seven metrics could support quality improvement, leadership should initially prioritize three metrics that directly align with the analytical findings:';

ods text = 'Documented breast cancer screening completion rate';

ods text = '76.4% (desired direction: increase)';

ods text = 'Baseline: 382 of 500 eligible patients';

ods text = 'Rural-urban screening gap (desired direction: decrease)';

ods text = 'Baseline requires confirmation';

ods text = 'Missed appointment rate (desired direction: decrease)';

ods text = 'Baseline requires confirmation';

ods text = 'Leadership should review these metrics quarterly over the next year, compare performance against established baseline values, and adjust interventions as needed. Numerical improvement targets should be established after reviewing baseline performance, available resources, and organizational priorities.';

ods text = '^{style [fontweight=bold fontsize=11pt] Conclusion}';

ods text = 'Investing in standardized EHR documentation, interoperability, clinical decision support, and quality monitoring infrastructure could improve the reliability of breast cancer screening data while supporting patient safety and preventive care initiatives. These improvements would provide healthcare leadership with more accurate information to identify disparities, allocate resources, and evaluate organizational performance.';

ods text = 'The recommended infrastructure improvements and performance metrics are based on the supplied analytical findings and general health informatics principles. The organization''s existing EHR capabilities, implementation costs, interoperability limitations, and complete SAS output have not been independently evaluated. Therefore, the feasibility of these recommendations and appropriate performance targets would require additional organizational assessment.';

ods text = '^{style [fontweight=bold fontsize=12pt] Prompt 4: Executive Recommendation}';

ods text = '^{style [fontweight=bold fontsize=11pt] Original Prompt}';

ods text = 'Develop an executive recommendation for the Chief Quality Officer and Quality Improvement Committee.';

ods text = '^{style [fontweight=bold fontsize=11pt] Original AI-Generated Response}';

ods text = '^{style [fontweight=bold fontsize=11pt] Executive Recommendation}';

ods text = 'To: Chief Quality Officer and Quality Improvement Committee';

ods text = 'Subject: Improving Breast Cancer Screening Performance and EHR Data Reliability';

ods text = '^{style [fontweight=bold fontsize=11pt] Summary of Findings}';

ods text = 'The analysis evaluated breast cancer screening performance among 500 eligible patients to determine whether prior breast imaging completed outside the health system was associated with documented screening status. Of the patients included in the study, 76.4% were documented as up to date on breast cancer screening, while 23.6% were not.';

ods text = 'Although the findings did not support the original hypothesis regarding outside-system imaging, the analysis identified three factors that warrant leadership attention. Rural patients had 39.3% lower odds of being documented as up to date, patients who completed an annual wellness visit had 56.8% higher odds, and each missed appointment was associated with a 26% decrease in the odds of being documented as up to date.';

ods text = 'These findings suggest that healthcare access, preventive care utilization, and patient engagement are important areas for quality improvement. However, documented screening status does not necessarily reflect actual screening completion, particularly when external imaging records are incomplete or unavailable.';

ods text = '^{style [fontweight=bold fontsize=11pt] Recommended Interventions}';

ods text = 'Healthcare leadership should prioritize three interventions that directly align with the analytical findings.';

ods text = 'Improve access to breast cancer screening in rural communities. The organization should consider partnering with rural healthcare facilities, implementing mobile mammography services, and providing transportation assistance. These initiatives could reduce geographic and structural barriers that may prevent patients from completing recommended screenings.';

ods text = 'Integrate breast cancer screening into annual wellness visits. Healthcare providers should use annual wellness visits to review screening histories, identify overdue screenings, educate patients, and coordinate mammography appointments. EHR-based provider reminders could support this process and reduce missed opportunities for preventive care.';

ods text = 'Strengthen patient outreach and follow-up. The organization should establish targeted outreach programs for patients with overdue screenings or a history of missed appointments. Automated reminders, personalized telephone calls, flexible scheduling, and patient navigation services could help address barriers to screening participation.';

ods text = 'These recommendations are consistent with evidence-based strategies supporting patient reminders, provider reminders, patient navigation, and the reduction of structural barriers to cancer screening.';

ods text = '^{style [fontweight=bold fontsize=11pt] Data Infrastructure Recommendations}';

ods text = 'The organization should invest in EHR infrastructure that supports accurate documentation, interoperability, and patient safety. Standardized documentation fields should capture screening dates, imaging results, outside-system imaging, and follow-up status.';

ods text = 'Strengthening health information exchange with external imaging facilities could improve the availability of patient records and help distinguish patients who have not completed screening from those whose screening results have not been incorporated into the EHR.';

ods text = 'Additionally, leadership should establish procedures for validating automated reporting processes, monitoring unfinished imaging reports, and tracking abnormal results through appropriate follow-up. These measures could reduce the risk of communication failures and delayed diagnoses.';

ods text = 'A centralized quality monitoring dashboard should also be developed to provide leadership with timely information about screening performance, healthcare disparities, documentation gaps, and outstanding follow-up needs.';

ods text = '^{style [fontweight=bold fontsize=11pt] Measuring Success}';

ods text = 'The Quality Improvement Committee should monitor the following performance metrics to evaluate the effectiveness of the recommended interventions.';

data work.ai_appendix_table4;
  length c1 c2 c3 $600;
  c1 = 'Documented breast cancer screening completion rate';
  c2 = '76.4%';
  c3 = 'Increase';
  output;
  c1 = 'Rural-urban screening gap';
  c2 = 'Requires confirmation';
  c3 = 'Decrease';
  output;
  c1 = 'Missed appointment rate';
  c2 = 'Requires confirmation';
  c3 = 'Decrease';
  output;
  c1 = 'External imaging reconciliation rate';
  c2 = 'Requires establishment';
  c3 = 'Increase';
  output;
  c1 = 'Timely follow-up of abnormal imaging results';
  c2 = 'Requires establishment';
  c3 = 'Increase';
  output;
run;
proc report data=work.ai_appendix_table4 nowd style(report)=[width=100%];
  columns c1 c2 c3;
  define c1 / display 'Performance metric';
  define c2 / display 'Baseline';
  define c3 / display 'Desired direction';
run;

ods text = 'Leadership should review performance quarterly over the next year. Numerical improvement targets should be established after confirming baseline performance and assessing organizational resources.';

ods text = '^{style [fontweight=bold fontsize=11pt] Final Recommendation}';

ods text = 'The Chief Quality Officer and Quality Improvement Committee should invest organizational resources in targeted breast cancer screening interventions and EHR infrastructure improvements. Initial investments should prioritize provider reminders, patient outreach, standardized documentation, and quality monitoring. Additional resources should support rural healthcare partnerships, mobile mammography services, and improved interoperability based on organizational needs and feasibility.';

ods text = 'Although the analysis did not establish a statistically significant relationship between prior outside-system imaging and documented screening status, the findings provide a rationale for addressing potential barriers to preventive care and patient engagement.';

ods text = 'A coordinated approach that combines healthcare access improvements with reliable EHR documentation could help reduce screening disparities, improve patient safety, and strengthen the accuracy of organizational quality measures. Leadership should continue evaluating intervention effectiveness and adjust resource allocation based on measurable outcomes.';

ods text = 'The ultimate goal is not only to increase breast cancer screening participation but also to ensure that organizational data accurately reflects the care patients receive, regardless of where that care is provided.';

ods text = '^{style [fontweight=bold fontsize=11pt] Limitations and Considerations}';

ods text = 'The recommendations are based on the supplied analytical findings and general evidence-based quality improvement strategies. The observed associations do not establish causation. The complete SAS regression output, confidence intervals, statistical significance of individual predictors, organizational budget, existing EHR capabilities, and implementation costs have not been independently evaluated. These factors should be reviewed before establishing specific performance targets or making final resource allocation decisions.';

/*************************************************************************/
/* CLOSE ODS                                                            */
/*************************************************************************/

ods html close;
