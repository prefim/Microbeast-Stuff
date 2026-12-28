% THE BLUE DANUBE, Op. 314 (1867), by Johann Strauss II, who died in 1899: the main theme, played twice
% Arranged for the MicroBeast's five voices. This arrangement: public domain (CC0)
tuneOne = { \transpose c d { \relative c' {
  c4 | c e g | g2 <e' g>4 | <e g>2 <c e>4 | <c e>2
  c,4 | c e g | g2 <f' g>4 | <f g>2 <b, f'>4 | <b f'>2
  b,4 | b d a' | a2 <f' a>4 | <f a>2 <b, f'>4 | <b f'>2
  b,4 | b d a' | a2 <e' a>4 | <e a>2 <c e>4 | <c e>2
  c,4 | c e g | c2 <g' c>4 | <g c>2 <e g>4 | <e g>2
  c,4 | c e g | c2 <a' c>4 | <a c>2 <f a>4 | <f a>2
  d,4 | d f a | a2. ~ | a4 fis g | e'2. ~ | e4 c e, | e2 d4 | a'2 g4 | } } }
endOne = { \transpose c d { \relative c'' { c4. b8 c4 | c2 } } }
endTwo = { \transpose c d { \relative c'' { c4. c'8 c4 | c4 g e | c g e | <e g c>2 r4 | <c e g c>2. } } }
bassOne = { \transpose c d {
  r4 | r2. | c4 <e g> <e g> | c <e g> <e g> | g, <e g> <e g> |
  c4 <e g> <e g> | d <f b> <f b> | g, <f b> <f b> | d <f b> <f b> |
  g, <f b> <f b> | d <f b> <f b> | g, <f b> <f b> | d <f b> <f b> |
  g, <f b> <f b> | c <e g> <e g> | g, <e g> <e g> | c <e g> <e g> |
  g, <e g> <e g> | e <g c'> <g c'> | c <g c'> <g c'> | e <g c'> <g c'> |
  c <g c'> <g c'> | f <a c'> <a c'> | c <a c'> <a c'> | f <a c'> <a c'> |
  a, <a d'> <a d'> | d <a d'> <a d'> | g, <f b> <f b> | c <g c'> <g c'> | e <g c'> <g c'> | f <a c'> <a c'> | g, <f b> <f b> | } }
bassTwo = { \transpose c d {
  r4 | c4 <e g c'> <e g c'> | c <g c'> <g c'> | g, <g c'> <g c'> | c <g c'> <g c'> |
  g, <e g c'> <e g c'> | d <g b> <g b> | g, <g b> <g b> | d <g b> <g b> |
  g, <f g b> <f g b> | d <g b> <g b> | g, <g b> <g b> | d <g b> <g b> |
  g, <f g b> <f g b> | c <g c'> <g c'> | g, <g c'> <g c'> | c <g c'> <g c'> |
  g, <e g c'> <e g c'> | e <g c'> <g c'> | c <g c'> <g c'> | e <g c'> <g c'> |
  c <e g bes> <e g bes> | f <a c'> <a c'> | c <a c'> <a c'> | f <a c'> <a c'> |
  a, <f a d'> <f a d'> | d <f a d'> <f a d'> | g, <f g b> <f g b> | c <e g c'> <e g c'> | e <g c'> <g c'> | f <a c'> <a c'> | g, <f g b> <f g b> | } }
bassEndOne = { \transpose c d { c4 <e g> <e g> | c2 } }
bassEndTwo = { \transpose c d { c4 <e g> <e g> | c <e g> r | g, <e g> r | c2 r4 | <c, c>2. } }
\score { <<
  \new Staff = "up" { \tuneOne \endOne \tuneOne \endTwo }
  \new Staff = "down" { \bassOne \bassEndOne \bassTwo \bassEndTwo }
>> }
