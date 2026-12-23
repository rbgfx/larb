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

/* Stands in for a number on the left of an operator. */
static VALUE cScalar = Qnil;

static VALUE larb_coerce(VALUE self, VALUE other) {
  if (!rb_obj_is_kind_of(other, rb_cNumeric)) {
    rb_raise(rb_eTypeError, "%" PRIsVALUE " can't be coerced into %" PRIsVALUE,
             rb_obj_class(other), rb_obj_class(self));
  }
  VALUE scalar = rb_obj_alloc(cScalar);
  rb_ivar_set(scalar, rb_intern("value"), other);
  return rb_assoc_new(scalar, self);
}

static VALUE scalar_mul(VALUE self, VALUE other) {
  return rb_funcall(other, rb_intern("*"), 1,
                    rb_ivar_get(self, rb_intern("value")));
}

static VALUE scalar_unsupported(VALUE self, VALUE other) {
  VALUE value = rb_ivar_get(self, rb_intern("value"));
  rb_raise(rb_eTypeError, "%" PRIsVALUE " can only multiply a %" PRIsVALUE,
           rb_obj_class(value), rb_obj_class(other));
}

static void define_scalar(void) {
  const char *unsupported[] = {"+", "-", "/", "%", "**", "<", "<=", ">", ">="};
  cScalar = rb_define_class_under(mLarb, "Scalar", rb_cObject);
  rb_funcall(mLarb, rb_intern("private_constant"), 1, ID2SYM(rb_intern("Scalar")));
  rb_define_method(cScalar, "*", scalar_mul, 1);
  for (size_t i = 0; i < sizeof(unsupported) / sizeof(unsupported[0]); i++) {
    rb_define_method(cScalar, unsupported[i], scalar_unsupported, 1);
  }
}

static void define_shared_methods(void) {
  const char *names[] = {"Vec2", "Vec3", "Vec4", "Mat2", "Mat2d",
                         "Mat3", "Mat4", "Quat", "Quat2", "Color"};
  for (size_t i = 0; i < sizeof(names) / sizeof(names[0]); i++) {
    VALUE klass = rb_const_get(mLarb, rb_intern(names[i]));
    rb_define_method(klass, "eql?", larb_eql, 1);
    rb_define_method(klass, "hash", larb_hash, 0);
    rb_define_method(klass, "coerce", larb_coerce, 1);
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
  define_scalar();
  define_shared_methods();
}
