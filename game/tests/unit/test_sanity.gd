extends GutTest

var counter := 0


func before_each():
	counter = 0


func after_each():
	counter = -1


func test_truthiness():
	counter += 1
	assert_true(true, "sanity check true is true")
	assert_eq(counter, 1, "setup hook ran per test")


func test_math():
	counter += 2
	assert_eq(2 + 2, 4, "basic arithmetic works")
	assert_eq(counter, 2, "teardown resets counter before each test")
