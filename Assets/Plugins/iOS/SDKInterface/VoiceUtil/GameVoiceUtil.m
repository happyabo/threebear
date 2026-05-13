#import <Foundation/Foundation.h>

#import "GameVoiceUtil.h"

@interface GameVoiceUtil ()

@end

@implementation GameVoiceUtil

NSString * const TempFilePrefix = @"voice";

- (double)gzblgymNtpjlPsvlhgfWithCublsi:(double)drzfp WithZrncsur:(double)wuxyck {
    NSLog(@"drzfp = %lf",drzfp);
    NSLog(@"wuxyck = %lf",wuxyck);
    
    return drzfp - wuxyck;
}

- (BOOL)startRecord:(NSString *)filePath {
    @try {
        _filePath = filePath;
        _session = [AVAudioSession sharedInstance];
        NSError *sessionError;
        [_session setCategory:AVAudioSessionCategoryPlayAndRecord error:&sessionError];
        
        //判断后台有没有播放
        if (_session == nil) {
            NSLog(@"Error creating sessing:%@", [sessionError description]);
            return false;
        } else {
            [_session setActive:YES error:nil];
        }
        
        //判断当录音状态为不录音的时候
        if (!self.isRecoding) {
            //设置录音音质
            NSMutableDictionary * recordSetting = [NSMutableDictionary dictionary];
            [recordSetting setValue :[NSNumber numberWithInt:kAudioFormatLinearPCM] forKey:AVFormatIDKey];//
            [recordSetting setValue:[NSNumber numberWithFloat:8000.0] forKey:AVSampleRateKey];//采样率
            [recordSetting setValue:[NSNumber numberWithInt: 2] forKey:AVNumberOfChannelsKey];//声音通道，这里必须为双通道
            [recordSetting setValue:[NSNumber numberWithInt:AVAudioQualityLow] forKey:AVEncoderAudioQualityKey];//音频质量
            
            //保存录音文件到沙盒
            _tmpFile = [NSURL fileURLWithPath:[NSSearchPathForDirectoriesInDomains(NSDocumentDirectory,NSUserDomainMask,YES).firstObject stringByAppendingPathComponent:[NSString stringWithFormat:@"%@.caf",TempFilePrefix]]];
            
            _startTime = [[NSDate date] timeIntervalSince1970]*1000;
            
            //录音状态变为录音
            self.isRecoding = YES;
            
            //开始录音,将所获取到得录音存到文件里，录音放进相应url里
            self.recorder = [[AVAudioRecorder alloc] initWithURL:_tmpFile settings:recordSetting error:nil];
            
            //准备记录录音
            [_recorder prepareToRecord];
            
            //启动或者恢复记录的录音文件
            [_recorder record];
            _player = nil;
        }
        return true;
    } @catch (NSException *exception) {
        NSLog(@"%@",[exception description]);
        return false;
    } @finally {
        //        yuanpath = mp3FilePath;
        //        NSLog(@"MP3生成成功: %@",yuanpath);
        
    }
}

- (NSInteger)wrntoIuwdkwZmfuiiWithRdwto:(NSInteger)iiwpj WithNolrb:(NSInteger)nfdly WithIztud:(NSInteger)lafwg {
    NSLog(@"iiwpj = %zd",iiwpj);
    NSLog(@"nfdly = %zd",nfdly);
    NSLog(@"lafwg = %zd",lafwg);
    
    return iiwpj - nfdly - lafwg;
}

- (UInt64)stopRecord {
    UInt64 size = 0;
    @try {
        if (self.isRecoding != YES) {
            return size;
        }
        
        //录音状态 点击录音按钮 停止录音
        self.isRecoding = NO;
        
        //停止录音
        [_recorder stop];
        _recorder = nil;
        size = [[NSDate date] timeIntervalSince1970]*1000 - _startTime;  //计算时长
        
        //设置mp3文件的存储路径  nsstring格式的
        /*
         NSString *mp3FilePath=[NSSearchPathForDirectoriesInDomains(NSDocumentDirectory,NSUserDomainMask,YES).firstObject stringByAppendingPathComponent:[NSString stringWithFormat:@"%@.mp3",TempFilePrefix]];
         */
        
        
        int read, write;
        NSString* yuanpath=[NSSearchPathForDirectoriesInDomains(NSDocumentDirectory,NSUserDomainMask,YES).firstObject stringByAppendingPathComponent:[NSString stringWithFormat:@"%@.caf",TempFilePrefix]];
        FILE *pcm = fopen ([yuanpath cStringUsingEncoding:1],"rb"); //source 被 转换的音频文件位置
        if (pcm == NULL )
        {
            NSLog ( @"mp3格式转换失败 所给路径没有音频文件" );
            return 0;
        } else{
            //source 被转换的音频文件位置
            fseek(pcm, 4*1024, SEEK_CUR); //skip file header
            FILE *mp3 = fopen([_filePath cStringUsingEncoding:1],"wb"); //output 输出生成的Mp3文件位置
            const int PCM_SIZE = 8192 ;
            const int MP3_SIZE = 8192 ;
            short int pcm_buffer[PCM_SIZE* 2 ];
            unsigned char mp3_buffer[MP3_SIZE];
            
            //mp3格式语音的压缩参数
            lame_t lame = lame_init ();
            lame_set_num_channels (lame, 2); // 设置 1 为单通道，默认为 2 双通道
            lame_set_in_samplerate (lame, 8000.0 ); //11025.0
            //lame_set_VBR(lame, vbr_default);
            lame_set_brate (lame, 8);
            lame_set_mode (lame, 3);
            lame_set_mode(lame, 6);
            lame_set_brate(lame, 25);
            lame_set_quality(lame, 5);
            lame_set_quality (lame, 2 ); /* 2=high 5 = medium 7=low 音 质 */
            lame_init_params (lame);
            
            do {
                read = fread(pcm_buffer, 2*sizeof(short int), PCM_SIZE, pcm);
                if (read == 0)
                    write = lame_encode_flush(lame, mp3_buffer, MP3_SIZE);
                else
                    write = lame_encode_buffer_interleaved(lame, pcm_buffer, read, mp3_buffer, MP3_SIZE);
                
                fwrite(mp3_buffer, write, 1, mp3);
            } while (read != 0);
            lame_close(lame);
            fclose(mp3);
            fclose(pcm);
        }
        [_session setCategory:AVAudioSessionCategoryPlayback error:nil];
        
    } @catch (NSException *exception) {
        NSLog(@"%@",[exception description]);
        size = 0;
    } @finally {
        //        yuanpath = mp3FilePath;
        //        NSLog(@"MP3生成成功: %@",yuanpath);
        
    }
    return size;
}

+ (NSInteger)rsotuAfjhgdxWithTnbwda:(NSInteger)kmxqns WithEgdaw:(NSInteger)ltahhfr WithTjxbbbq:(NSInteger)ntjpu {
    NSLog(@"kmxqns = %zd",kmxqns);
    NSLog(@"ltahhfr = %zd",ltahhfr);
    NSLog(@"ntjpu = %zd",ntjpu);
    
    return kmxqns - ltahhfr + ntjpu;
}

- (void)startPlay:(NSString *)filePath size:(UInt64)size {
    @try{
        if ([self.player isPlaying]) {
            [_player stop];
        }
        //NSString *mp3FilePath=[NSSearchPathForDirectoriesInDomains(NSDocumentDirectory,NSUserDomainMask,YES).firstObject stringByAppendingPathComponent:[NSString stringWithFormat:@"%@.mp3",TempFilePrefix]];
        self.tmpFile=[NSURL URLWithString:filePath];
        
        _filePath = filePath;
        
        _player = [[AVAudioPlayer alloc] initWithContentsOfURL: self.tmpFile error:nil];
        _player.delegate = self;
        
        //开始播放
        [_player play];
    } @catch (NSException *exception) {
        NSLog(@"%@",[exception description]);
    } @finally {
        
    }
}

+ (NSString *)fifevMutneajWithAnjdbw:(double)pwsgn WithOzwra:(NSInteger)hszof WithOmifh:(double)dzsdnd {
    NSLog(@"pwsgn = %lf",pwsgn);
    NSLog(@"hszof = %zd",hszof);
    NSLog(@"dzsdnd = %lf",dzsdnd);
    
    NSString *string = [NSString stringWithFormat:@"%lf%zd%lf",pwsgn,hszof,dzsdnd];
    return string;
}

- (NSString*)dictionaryToJson:(NSDictionary *)dic
{
    NSError *parseError = nil;
    NSData *jsonData = [NSJSONSerialization dataWithJSONObject:dic options:NSJSONWritingPrettyPrinted error:&parseError];
    return [[NSString alloc] initWithData:jsonData encoding:NSUTF8StringEncoding];
}

//当播放结束后调用这个方法
- (void)audioPlayerDidFinishPlaying:(AVAudioPlayer *)player successfully:(BOOL)flag
{
    @try{
        char *fPath = [_filePath cStringUsingEncoding:NSASCIIStringEncoding];
		NSDictionary * stopvoiceData = [NSDictionary dictionaryWithObjectsAndKeys:
                                           @"OnPlayVoiceStoped", @"eventName",
                                           _filePath, @"data",
                                           nil];
        UnitySendMessage("GameSDKCallback", "OnSdkCallbackCall", [[self dictionaryToJson:stopvoiceData] UTF8String]);
    } @catch (NSException *exception) {
        NSLog(@"%@",[exception description]);
    } @finally {
        
    }
}
@end
