# drumseq
a simple drum sequencer for your terminal!

## usage
usage: `drumseq [options] [pattern]`

#### options:
*  `-x` : loop pattern indefinitely
*  `-bpm=VAL` : set tempo in BPM (default 120)
*  `-v` : verbose mode (print info)
*  `-d DIR` : use drum kit from DIR instead of generating sounds

#### pattern elements:
* `k`   : kick            (kick.wav)
* `s`   : snare           (snare.wav)
* `ch`  : closed hi-hat   (chihat.wav)
* `h`   : open hi-hat     (ohihat.wav)

#### notes:
  press `q` at any time to quit

#### split sequence example:
  `drumseq -x -v -bpm=120 k k s - k k k s`
  * => `plays 'k k s' once, then loops 'k k k s' indefinitely`
