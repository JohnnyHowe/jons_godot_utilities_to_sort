class_name PathUtilityGetPathPartsTests


func test_getPathParts_splitsNormalizedSeparators():
	var input := "res:\\path\\to//file"
	var actual := PathUtility.get_path_parts(input)
	var expected := PackedStringArray(["res:", "path", "to", "file"])
	return TestCaseResult.from_equals(expected, actual)


func test_getPathParts_simplePath():
	var input := "a/b/c"
	var actual := PathUtility.get_path_parts(input)
	var expected := PackedStringArray(["a", "b", "c"])
	return TestCaseResult.from_equals(expected, actual)
