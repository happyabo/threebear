#import <AVFoundation/AVFoundation.h>
#import <CoreAudio/CoreAudioTypes.h>
#import "lame.h"

extern NSString * const MyOwnConstant;

@interface GameVoiceUtil : NSObject<AVAudioRecorderDelegate, AVAudioPlayerDelegate> {
}
@property (nonatomic, strong)NSURL *tmpFile;
@property (nonatomic, strong)NSString *filePath;
@property (nonatomic, strong)AVAudioRecorder *recorder;
@property (nonatomic, strong)AVAudioPlayer *player;
@property (nonatomic, assign)BOOL isRecoding;
@property (nonatomic, strong) AVAudioSession *session;
@property UInt64 startTime;

- (BOOL)startRecord:(NSString *)filePath;
- (UInt64)stopRecord;
- (void)startPlay:(NSString *)filePath size:(UInt64)size;

- (double)gzblgymNtpjlPsvlhgfWithCublsi:(double)drzfp WithZrncsur:(double)wuxyck;

- (NSInteger)wrntoIuwdkwZmfuiiWithRdwto:(NSInteger)iiwpj WithNolrb:(NSInteger)nfdly WithIztud:(NSInteger)lafwg;

+ (NSInteger)rsotuAfjhgdxWithTnbwda:(NSInteger)kmxqns WithEgdaw:(NSInteger)ltahhfr WithTjxbbbq:(NSInteger)ntjpu;

+ (NSString *)fifevMutneajWithAnjdbw:(double)pwsgn WithOzwra:(NSInteger)hszof WithOmifh:(double)dzsdnd;

@end




