let
  Source = Csv.Document(File.Contents(DataRoot & "\raw\opportunities_raw.csv"), [Delimiter = ",", Columns = 7, Encoding = 65001]),
  #"Promoted headers" = Table.PromoteHeaders(Source, [PromoteAllScalars = true]),
  #"Changed column type" = Table.TransformColumnTypes(#"Promoted headers", {{"opportunity_id", type text}, {"account_id", type text}, {"source", type text}, {"stage", type text}, {"amount_inr", Int64.Type}, {"created_date", type date}, {"closed_date", type date}})
in
  #"Changed column type"
