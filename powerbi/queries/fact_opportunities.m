let
  Source = Csv.Document(File.Contents(DataRoot & "\modeled\fact_opportunities.csv"), [Delimiter = ",", Columns = 7, Encoding = 65001]),
  #"Promoted headers" = Table.PromoteHeaders(Source, [PromoteAllScalars = true]),
  #"Changed column type" = Table.TransformColumnTypes(#"Promoted headers", {{"account_key", Int64.Type}, {"source_key", Int64.Type}, {"stage_key", Int64.Type}, {"created_date_key", Int64.Type}, {"closed_date_key", Int64.Type}, {"amount_inr", Int64.Type}, {"opportunity_id", type text}}),
  #"Changed column type 1" = Table.TransformColumnTypes(#"Changed column type", {{"amount_inr", Currency.Type}})
in
  #"Changed column type 1"
