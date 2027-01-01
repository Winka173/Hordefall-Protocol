extends Node
## Two languages from the first build: Vietnamese and English.

var lang := "vi"


func t(vi: String, en: String) -> String:
	return vi if lang == "vi" else en


func d(row: Dictionary, key := "") -> String:
	var k := (key + "_" if key != "" else "") + lang
	if row.has(k):
		return row[k]
	return row.get(key + "_vi" if key != "" else "vi", "")
