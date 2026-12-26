class_name PathUtilityNormalizeSeparatorsTests


func test_normalizeSeparators_replacesBackslashesAndDoubleSlashes():
	var input := "res:\\path\\to//file"
	var expected := "res:/path/to/file"
	var actual := PathUtility.normalize_separators(input)
	return TestCaseResult.from_equals(expected, actual)


func test_normalizeSeparators_keepsForwardSlashes():
	var input := "res:/path/to/file"
	var expected := input
	var actual := PathUtility.normalize_separators(input)
	return TestCaseResult.from_equals(expected, actual)
