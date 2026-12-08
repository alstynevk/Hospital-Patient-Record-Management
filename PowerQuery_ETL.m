// ============================================================================
// Power Query (M) ETL Script for Hospital Patient Records
// Paste into Power BI Desktop -> Transform Data -> Advanced Editor
// ============================================================================
let
    Source = Csv.Document(File.Contents("data/hospital_patient_records_raw.csv"),[Delimiter=",", Columns=9, Encoding=65001, QuoteStyle=QuoteStyle.None]),
    PromotedHeaders = Table.PromoteHeaders(Source, [PromoteAllScalars=true]),
    ChangedTypes = Table.TransformColumnTypes(PromotedHeaders,{
        {"admission_id", type text},
        {"patient_id", type text},
        {"admit_date", type date},
        {"discharge_date", type date},
        {"department", type text},
        {"diagnosis", type text},
        {"length_of_stay", Int64.Type},
        {"outcome", type text},
        {"billing_amount", Currency.Type}
    }),
    AddedLOSHours = Table.AddColumn(ChangedTypes, "los_hours", each Number.Round([length_of_stay] / 60, 2), type number),
    AddedAdmitMonth = Table.AddColumn(AddedLOSHours, "admit_month", each Date.ToText([admit_date], "yyyy-MM"), type text)
in
    AddedAdmitMonth
