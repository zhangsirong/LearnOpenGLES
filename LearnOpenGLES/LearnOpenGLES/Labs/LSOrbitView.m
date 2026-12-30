#import "LSLabs.h"
#import "LSBatch.h"
#import "LSOrbitAssets.h"

@implementation LSOrbitView {
    LSBatch *_sprites;
    LSFont *_font;
    LSTarget _scene;
    GLuint _post;
    AVAudioPlayer *_hit, *_pickup;
    NSInteger _steps;
}

- (BOOL)animated {
    return YES;
}

- (LSStage)stage {
    return LSStart;
}

- (void)prepareGL {
    _game = [[LSOrbitGame alloc] initWithStage:self.stage];
    if (!_game) {
        [self fail:@"星港关卡缺失或坐标无效"];
        return;
    }
    _sprites = [[LSBatch alloc] initWithView:self texture:LSIconAtlas()];
    if (self.stage >= LSPost) {
        _scene = [self target:480 colors:1 format:GL_RGBA8 depth:NO];
        _post = [self screenShader:@"Orbit"];
    }
    if (self.stage == LSStart || self.stage >= LSSound)
        _font = [[LSFont alloc] initWithView:self];
    if (self.stage >= LSSound) {
        _hit = LSImpactSound(NO);
        _pickup = LSImpactSound(YES);
        if (!_hit || !_pickup)
            [self fail:@"音效解码失败"];
    }
    UIPanGestureRecognizer *pan = [[UIPanGestureRecognizer alloc] initWithTarget:self
                                                                          action:@selector(drag:)];
    [self addGestureRecognizer:pan];
    [self addGestureRecognizer:[[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(tap)]];
}

- (void)drag:(UIPanGestureRecognizer *)pan {
    [self moveTo:[pan locationInView:self].x / CGRectGetWidth(self.bounds)];
}

- (void)moveTo:(CGFloat)x {
    if (!self.paused)
        _game.pilot = x;
}

- (void)tap {
    if (self.paused)
        return;
    if (_game.finished)
        [_game restart];
    else if (self.stage == LSLevels)
        [_game nextLayout];
    else if (self.stage >= LSSound) {
        _soundEnabled = !_soundEnabled;
        if (!_soundEnabled) {
            [_hit stop];
            [_pickup stop];
        }
    }
}

- (void)icon:(LSIcon)icon
           x:(float)x
           y:(float)y
       width:(float)w
      height:(float)h
       color:(GLKVector3)c
       alpha:(float)a {
    CGRect uv = CGRectMake(((float)icon + .01) / (float)IconCount, .01, .98 / (float)IconCount, .98);
    [_sprites quad:CGRectMake(x - w / 2, y - h / 2, w, h) uv:uv tint:c alpha:a];
}

- (void)sky:(float)t {
    LSBackground(.018, .045, .113);
    for (int i = 0; i < 128; i++) {
        float x = fmodf(.618034f * i, 1), y = fmodf(.137f * i * i + t * (.04 + .025 * (i % 4)), 1);
        float size = .008 + .006 * (i % 4);
        [self icon:Star x:x y:1 - y width:size height:size color:V(.59, .79, 1) alpha:.85];
    }
}

- (void)playfield {
    LSStage stage = self.stage;
    if (stage == LSLoop) {
        [self icon:Square x:_game.pilot y:.1 width:.23 height:.031 color:V(.3, .91, 1) alpha:1];
        return;
    }
    if (stage == LSSprites) {
        [self icon:Beacon x:.5 y:.77 width:.4 height:.19 color:V(.27, .86, 1) alpha:1];
        [self icon:Orb x:.5 y:.48 width:.15 height:.15 color:V(1, 1, 1) alpha:1];
        [self icon:Ship x:_game.pilot y:.22 width:.52 height:.2 color:V(1, 1, 1) alpha:1];
        return;
    }
    for (NSUInteger i = 0; i < _game.centers.count; i++) {
        CGPoint p = _game.centers[i].CGPointValue;
        BOOL lit = [_game.lit containsIndex:i];
        GLKVector3 color = lit ? V(1, .92, .42) : i % 3 ? V(.25, .84, 1) : V(.71, .5, 1);
        if (lit)
            [self icon:Star x:p.x y:p.y width:.21 height:.21 color:V(1, .66, .22) alpha:.91];
        [self icon:Beacon x:p.x y:p.y width:.084 height:.046 color:color alpha:1];
    }
    if (stage == LSLevels)
        return;
    if (stage >= LSTrail) {
        for (int i = 0; i < LSParticleCount; i++) {
            LSParticle p = _game.particles[i];
            if (p.remaining <= 0)
                continue;
            float fade = p.remaining / .33;
            [self icon:Star
                     x:p.position.x
                     y:p.position.y
                 width:.046 * fade
                height:.047 * fade
                 color:V(1, .54, .18)
                 alpha:fade];
        }
    }
    if (stage >= LSPower && _game.chip.y > 0)
        [self icon:Chip x:_game.chip.x y:_game.chip.y width:.068 height:.068 color:V(1, 1, 1) alpha:1];
    if (_game.boost > 0)
        [self icon:Square
                 x:_game.pilot
                 y:.046
             width:.36 * _game.boost / 5
            height:.008
             color:V(.26, 1, .62)
             alpha:1];
    [self icon:Orb
             x:_game.ball.x
             y:_game.ball.y
         width:2 * LSBallRadius
        height:2 * LSBallRadius
         color:V(1, 1, 1)
         alpha:1];
    [self icon:Ship x:_game.pilot y:.095 width:2 * _game.halfWidth height:.082 color:V(1, 1, 1) alpha:1];
}

- (void)overlay {
    GLKVector3 gold = V(1, .77, .32), cyan = V(.39, .94, 1);
    if (self.stage == LSStart) {
        [_font text:@"STAR HARBOR" at:CGPointMake(.25, .918) size:.076 tint:gold];
    }
    if (self.stage >= LSHUD) {
        NSString *score = [NSString stringWithFormat:@"LIT %02lu/%lu", (unsigned long)_game.lit.count,
                                                     (unsigned long)_game.centers.count];
        [_font text:score at:CGPointMake(.036, .936) size:.045 tint:cyan];
        [_font text:[NSString stringWithFormat:@"HP %ld", (long)_game.lives]
                 at:CGPointMake(.84, .936)
               size:.044
               tint:gold];
        if (self.stage == LSFinal)
            [_font text:[NSString stringWithFormat:@"SECTOR %ld", (long)_game.level + 1]
                     at:CGPointMake(.425, .936)
                   size:.041
                   tint:V(.85, .86, 1)];
    }
    if (self.stage >= LSSound)
        [_font text:_soundEnabled ? @"SFX ON" : @"SFX OFF" at:CGPointMake(.028, .03) size:.034 tint:cyan];
    if (_game.finished) {
        if (!_font)
            _font = [[LSFont alloc] initWithView:self];
        [self icon:Square x:.5 y:.46 width:1 height:.23 color:V(.02, .04, .11) alpha:.95];
        [_sprites flush];
        [_font text:_game.won ? @"ALL LIT" : @"NO FUEL" at:CGPointMake(.294, .48) size:.098 tint:gold];
        [_font text:@"TAP TO REPLAY" at:CGPointMake(.297, .39) size:.052 tint:cyan];
    }
    [_font flush];
}

- (void)drawAtTime:(NSTimeInterval)t {
    // 以整数步对齐逻辑时钟。显示刷新率变化时，同一时刻的球位置保持一致。
    NSInteger goal = (NSInteger)floor(t * 120);
    if (goal < _steps) {
        [_game restart];
        _steps = 0;
    }
    LSEvent events = 0;
    while (_steps < goal) {
        events |= [_game step];
        _steps++;
    }
    if (_soundEnabled) {
        if (events & LSBounce) {
            _hit.currentTime = 0;
            [_hit play];
        }
        if (events & LSCollect) {
            _pickup.currentTime = 0;
            [_pickup play];
        }
    }
    if (_post)
        LSUseTarget(_scene);
    [self sky:_steps / 120.f];
    [self playfield];
    [_sprites flush];
    if (_post) {
        [self bindDrawable];
        glUseProgram(_post);
        LSBind(_post, "scene", 0, GL_TEXTURE_2D, _scene.color[0]);
        LSQuad();
    }
    [self overlay];
}

@end

@implementation LSIntroView

- (LSStage)stage {
    return LSStart;
}

@end

@implementation LSSetupView

- (LSStage)stage {
    return LSLoop;
}

@end

@implementation LSSpritesView

- (LSStage)stage {
    return LSSprites;
}

@end

@implementation LSLevelsView

- (LSStage)stage {
    return LSLevels;
}

@end

@implementation LSBallView

- (LSStage)stage {
    return LSBall;
}

@end

@implementation LSDetectView

- (LSStage)stage {
    return LSDetect;
}

@end

@implementation LSResolveView

- (LSStage)stage {
    return LSResolve;
}

@end

@implementation LSParticlesView

- (LSStage)stage {
    return LSTrail;
}

@end

@implementation LSPostView

- (LSStage)stage {
    return LSPost;
}

@end

@implementation LSPowerView

- (LSStage)stage {
    return LSPower;
}

@end

@implementation LSSoundView

- (LSStage)stage {
    return LSSound;
}

@end

@implementation LSHUDView

- (LSStage)stage {
    return LSHUD;
}

@end

@implementation LSFinalView

- (LSStage)stage {
    return LSFinal;
}

@end
