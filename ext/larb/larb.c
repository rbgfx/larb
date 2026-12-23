#include "larb.h"
#include "vec2.h"
#include "vec3.h"
#include "vec4.h"
#include "mat2.h"
#include "mat3.h"
#include "mat4.h"
#include "quat.h"
#include "mat2d.h"
#include "color.h"
#include "quat2.h"

VALUE mLarb = Qnil;

static VALUE larb_eql(VALUE self, VALUE other) {
  if (rb_obj_class(self) != rb_obj_class(other)) return Qfalse;
  return rb_equal(self, other);
}

static VALUE larb_hash(VALUE self) {
  return rb_hash(rb_funcall(self, rb_intern("to_a"), 0));
}

static void define_value_equality(void) {
  const char *names[] = {"Vec2", "Vec3", "Vec4", "Mat2", "Mat2d",
                         "Mat3", "Mat4", "Quat", "Quat2", "Color"};
  for (size_t i = 0; i < sizeof(names) / sizeof(names[0]); i++) {
    VALUE klass = rb_const_get(mLarb, rb_intern(names[i]));
    rb_define_method(klass, "eql?", larb_eql, 1);
    rb_define_method(klass, "hash", larb_hash, 0);
  }
}

void Init_larb(void) {
  mLarb = rb_define_module("Larb");
  Init_vec2(mLarb);
  Init_vec3(mLarb);
  Init_vec4(mLarb);
  Init_mat2(mLarb);
  Init_mat3(mLarb);
  Init_quat(mLarb);
  Init_mat4(mLarb);
  Init_mat2d(mLarb);
  Init_color(mLarb);
  Init_quat2(mLarb);
  define_value_equality();
}
