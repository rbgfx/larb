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

typedef struct {
  const char *name;
  VALUE (*to_a)(VALUE self);
  VALUE (*initialize)(int argc, VALUE *argv, VALUE self);
  int from_array;
} LarbType;

static const LarbType types[] = {
    {"Vec2", vec2_to_a, vec2_initialize, 0},
    {"Vec3", vec3_to_a, vec3_initialize, 0},
    {"Vec4", vec4_to_a, vec4_initialize, 0},
    {"Mat2", mat2_to_a, mat2_initialize, 1},
    {"Mat2d", mat2d_to_a, mat2d_initialize, 1},
    {"Mat3", mat3_to_a, mat3_initialize, 1},
    {"Mat4", mat4_to_a, mat4_initialize, 1},
    {"Quat", quat_to_a, quat_initialize, 0},
    {"Quat2", quat2_to_a, quat2_initialize, 1},
    {"Color", color_to_a, color_initialize, 0},
};
#define TYPE_COUNT (sizeof(types) / sizeof(types[0]))

static const LarbType *larb_type(VALUE self) {
  for (size_t i = 0; i < TYPE_COUNT; i++) {
    VALUE klass = rb_const_get(mLarb, rb_intern(types[i].name));
    if (rb_obj_is_kind_of(self, klass)) return &types[i];
  }
  rb_raise(rb_eTypeError, "not a Larb value");
}

/* Marshal calls these for native data and keeps instance variables itself.
 * They bypass overrides, so subclasses may change initialize. */
static VALUE larb_dump_data(VALUE self) {
  return larb_type(self)->to_a(self);
}

static VALUE larb_load_data(VALUE self, VALUE data) {
  const LarbType *type = larb_type(self);
  if (type->from_array) return type->initialize(1, &data, self);

  Check_Type(data, T_ARRAY);
  VALUE values[4];
  long count = RARRAY_LEN(type->to_a(self));
  if (RARRAY_LEN(data) != count) {
    rb_raise(rb_eArgError, "expected %ld components", count);
  }
  for (long i = 0; i < count; i++) values[i] = rb_ary_entry(data, i);
  return type->initialize((int)count, values, self);
}

static void define_shared_methods(void) {
  for (size_t i = 0; i < TYPE_COUNT; i++) {
    VALUE klass = rb_const_get(mLarb, rb_intern(types[i].name));
    rb_define_method(klass, "eql?", larb_eql, 1);
    rb_define_method(klass, "hash", larb_hash, 0);
    rb_define_method(klass, "coerce", larb_coerce, 1);
    rb_define_private_method(klass, "_dump_data", larb_dump_data, 0);
    rb_define_private_method(klass, "_load_data", larb_load_data, 1);
  }
}

void Init_larb(void) {
  rb_ext_ractor_safe(true);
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
