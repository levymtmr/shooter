uniform sampler2D floor_albedo : source_color,repeat_enable,filter_linear_mipmap;
uniform sampler2D floor_normal : hint_normal,repeat_enable,filter_linear_mipmap;
uniform sampler2D floor_orm : repeat_enable,filter_linear_mipmap;
uniform sampler2D floor_roughness : repeat_enable,filter_linear_mipmap;
uniform bool has_albedo=false;
uniform bool has_normal=false;
uniform bool has_orm=false;
uniform bool has_roughness=false;
