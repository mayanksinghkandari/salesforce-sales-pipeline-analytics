let
  Source = Csv.Document(File.Contents(DataRoot & "\modeled\dim_date.csv"), [Delimiter = ",", Columns = 12, QuoteStyle = QuoteStyle.None]),
  #"Promoted headers" = Table.PromoteHeaders(Source, [PromoteAllScalars = true]),
  #"Trimmed text 1" = Table.TransformColumns(#"Promoted headers", {{"year_month", each Text.Trim(_), type nullable text}}),
  #"Changed column type" = Table.TransformColumnTypes(#"Trimmed text 1", {{"date_key", Int64.Type}, {"full_date", type date}, {"year", Int64.Type}, {"quarter_name", type text}, {"quarter", Int64.Type}, {"month_number", Int64.Type}, {"month_name", type text}, {"year_month", type text}, {"day_of_month", Int64.Type}, {"day_of_week", Int64.Type}, {"day_name", type text}, {"is_weekend", Int64.Type}})
in
  #"Changed column type"
