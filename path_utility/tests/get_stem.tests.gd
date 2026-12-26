class_name PathUtilityGetStemTests


func test_getStem_stripsExtension():
	var input := "res://dir/file.ext"
	var actual := PathUtility.get_stem(input)
	return TestCaseResult.from_equals("file", actual)


func test_getStem_handlesMultipleDots():
	var input := "res://dir/archive.tar.gz"
	var actual := PathUtility.get_stem(input)
	return TestCaseResult.from_equals("archive.tar", actual)


func test_getStem_noExtension():
	var input := "res://dir/file"
	var actual := PathUtility.get_stem(input)
	return TestCaseResult.from_equals("file", actual)
