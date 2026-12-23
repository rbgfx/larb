#ifndef LARB_H
#define LARB_H

#include <ruby.h>
#include <math.h>
#include <ruby/version.h>

extern VALUE mLarb;

/* The components hold no references, so objects need no write barriers and can
 * live inside their slots where Ruby supports that. */
#if RUBY_API_VERSION_CODE >= 30300
#define LARB_TYPED_FLAGS                                                      \
  (RUBY_TYPED_FREE_IMMEDIATELY | RUBY_TYPED_WB_PROTECTED | RUBY_TYPED_EMBEDDABLE)
/* ObjectSpace counts embedded components as part of the slot. */
#define LARB_MEMSIZE(type) 0
#else
#define LARB_TYPED_FLAGS (RUBY_TYPED_FREE_IMMEDIATELY | RUBY_TYPED_WB_PROTECTED)
#define LARB_MEMSIZE(type) sizeof(type)
#endif

static inline void larb_normalize(double *values, size_t count) {
  double scale = 0.0;
  for (size_t i = 0; i < count; i++) {
    if (!isfinite(values[i])) {
      rb_raise(rb_eArgError, "Cannot normalize non-finite components");
    }
    scale = fmax(scale, fabs(values[i]));
  }
  if (scale == 0.0) {
    rb_raise(rb_eArgError, "Cannot normalize a zero-length value");
  }
  double sum = 0.0;
  for (size_t i = 0; i < count; i++) {
    values[i] /= scale;
    sum += values[i] * values[i];
  }
  double length = sqrt(sum);
  for (size_t i = 0; i < count; i++) {
    values[i] /= length;
  }
}

#endif
