#import "LSLabView.h"
#import <AVFoundation/AVFoundation.h>

typedef NS_ENUM(int, LSIcon) { Star, Ship, Beacon, Orb, Chip, Square, IconCount };
GLuint LSIconAtlas(void);
AVAudioPlayer *LSImpactSound(BOOL pickup);
