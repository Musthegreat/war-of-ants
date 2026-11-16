extends RefCounted
class_name Print

static func dprint(
	arg0:Variant,
	arg1: Variant = null,
	arg2: Variant = null,
	arg3: Variant = null,
	arg4: Variant = null,
	arg5: Variant = null,
	arg6: Variant = null,
	arg7: Variant = null,
	arg8: Variant = null,
	arg9: Variant = null) -> void:
	if OS.has_feature("console"): print(arg0, arg1, arg2, arg3, arg4, arg5, arg6, arg7, arg8, arg9)
