







#import "IAPManager.h"


@implementation IAPManager

//Loading layer
CAReplicatorLayer *replicatorLayer;

-(void) attachObserver{
    NSLog(@"AttachObserver");
    [[SKPaymentQueue defaultQueue] addTransactionObserver:self];
}

-(BOOL) CanMakePayment{
    return [SKPaymentQueue canMakePayments];
}

-(void) requestProductData:(NSString *)productIdentifiers{
    NSArray *idArray = [productIdentifiers componentsSeparatedByString:@"\t"];
    NSSet *idSet = [NSSet setWithArray:idArray];
    [self sendRequest:idSet];
}

-(void)sendRequest:(NSSet *)idSet{
    SKProductsRequest *request = [[SKProductsRequest alloc] initWithProductIdentifiers:idSet];
    request.delegate = self;
    [request start];
}

-(void)productsRequest:(SKProductsRequest *)request didReceiveResponse:(SKProductsResponse *)response{
    NSArray *products = response.products;
    
    for (SKProduct *p in products) {
        // UnitySendMessage("Main", "ShowProductList", [[self productInfo:p] UTF8String]);
    }
    
    for(NSString *invalidProductId in response.invalidProductIdentifiers){
        NSLog(@"Invalid product id:%@",invalidProductId);
    }
    
    [request autorelease];
}

-(void)buyRequest:(NSString *)productIdentifier{
    [self showLoading];
    SKPayment *payment = [SKPayment paymentWithProductIdentifier:productIdentifier];
    [[SKPaymentQueue defaultQueue] addPayment:payment];
}

-(NSString *)productInfo:(SKProduct *)product{
    NSArray *info = [NSArray arrayWithObjects:product.localizedTitle,product.localizedDescription,product.price,product.productIdentifier, nil];
    
    return [info componentsJoinedByString:@"\t"];
}

-(NSString *)transactionInfo:(SKPaymentTransaction *)transaction{
    
    return [self encode:(uint8_t *)transaction.transactionReceipt.bytes length:transaction.transactionReceipt.length];
    
    //return [[NSString alloc] initWithData:transaction.transactionReceipt encoding:NSASCIIStringEncoding];
}


-(void) provideContent:(SKPaymentTransaction *)transaction{
    NSDictionary * callData = [NSDictionary dictionaryWithObjectsAndKeys:
                               @"onAppstorePaySucess",@"eventName",
                               @"",@"data",
                               nil];
    UnitySendMessage("GameSDKCallback", "OnSdkCallbackCall", [[self dictionaryToJson:callData] UTF8String]);
}

- (NSString*)dictionaryToJson:(NSDictionary *)dic
{
    NSError *parseError = nil;
    NSData *jsonData = [NSJSONSerialization dataWithJSONObject:dic options:NSJSONWritingPrettyPrinted error:&parseError];
    return [[NSString alloc] initWithData:jsonData encoding:NSUTF8StringEncoding];
}

-(void)paymentQueue:(SKPaymentQueue *)queue updatedTransactions:(NSArray *)transactions{
    for (SKPaymentTransaction *transaction in transactions) {
        switch (transaction.transactionState) {
            case SKPaymentTransactionStatePurchased:
                [self hideLoading];
                [self completeTransaction:transaction];
                break;
            case SKPaymentTransactionStateFailed:
                [self hideLoading];
                [self failedTransaction:transaction];
                break;
            case SKPaymentTransactionStateRestored:
                [self restoreTransaction:transaction];
                break;
            default:
                break;
        }
    }
}

-(void) completeTransaction:(SKPaymentTransaction *)transaction{
    NSLog(@"Comblete transaction : %@",transaction.transactionIdentifier);
    [self provideContent:transaction];
    [[SKPaymentQueue defaultQueue] finishTransaction:transaction];
}

-(void) failedTransaction:(SKPaymentTransaction *)transaction{
    NSLog(@"Failed transaction : %@",transaction.transactionIdentifier);
    
    if (transaction.error.code != SKErrorPaymentCancelled) {
        NSLog(@"!Cancelled");
    }
    [[SKPaymentQueue defaultQueue] finishTransaction:transaction];
}

-(void) restoreTransaction:(SKPaymentTransaction *)transaction{
    NSLog(@"Restore transaction : %@",transaction.transactionIdentifier);
    [[SKPaymentQueue defaultQueue] finishTransaction:transaction];
}


-(void)showLoading{
    if(replicatorLayer == nil){
        CGRect rx = [ UIScreen mainScreen ].bounds;
        CGPoint centerPoint = CGPointMake(rx.size.width/2, rx.size.height/2);
        //UIView *myView = [[UIView alloc] initWithFrame:CGRectMake(0, 0, rx.size.width, rx.size.height)];
        //myView.userInteractionEnabled = YES;
        replicatorLayer = [CAReplicatorLayer layer];
        replicatorLayer.bounds          = CGRectMake(0, 0, rx.size.width, rx.size.height);
        replicatorLayer.cornerRadius    = 10.0;
        replicatorLayer.position        =  centerPoint;
        replicatorLayer.backgroundColor = [UIColor colorWithRed:0 green:0 blue:0 alpha:0.6].CGColor;
        
        UIViewController *viewCtr = UnityGetGLViewController();
        viewCtr.view.userInteractionEnabled = NO;
        [viewCtr.view.layer addSublayer:replicatorLayer];
        
        CALayer *dotLayer        = [CALayer layer];
        dotLayer.bounds          = CGRectMake(0, 0, 10, 10);
        dotLayer.position        = CGPointMake(centerPoint.x+25, replicatorLayer.frame.size.height/2 );
        dotLayer.backgroundColor = [UIColor colorWithRed:1 green:0.9 blue:0.5 alpha:1].CGColor;
        dotLayer.cornerRadius    = 5;
        [replicatorLayer addSublayer:dotLayer];
        
        CGFloat count                     =  10.0;
        replicatorLayer.instanceCount     = count;
        replicatorLayer.instanceDelay = 0.5/count;
        dotLayer.transform = CATransform3DMakeScale(0, 0, 0);
        CGFloat angel                     = 2* M_PI/count;
        replicatorLayer.instanceTransform = CATransform3DMakeRotation(angel, 0, 0, 0.5);
        CABasicAnimation *animation = [CABasicAnimation animationWithKeyPath:@"transform.scale"];
        animation.duration    = 0.5;
        animation.fromValue   = @1;
        animation.toValue     = @0;
        animation.repeatCount = MAXFLOAT;
        [dotLayer addAnimation:animation forKey:nil];
    }
}

-(void)hideLoading{
    if(replicatorLayer != nil){
        [replicatorLayer removeFromSuperlayer];
        UIViewController *viewCtr = UnityGetGLViewController();
        viewCtr.view.userInteractionEnabled = YES;
        replicatorLayer = nil;
    }
}

@end
