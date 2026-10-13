/// The one normalisation every passphrase entry goes through, so the six
/// words the user wrote down match however they are typed back: case,
/// leading/trailing space and the spacing between words do not count.
library;

String normalisePassphrase(String typed) => typed
    .trim()
    .toLowerCase()
    .split(RegExp(r'\s+'))
    .where((w) => w.isNotEmpty)
    .join(' ');
