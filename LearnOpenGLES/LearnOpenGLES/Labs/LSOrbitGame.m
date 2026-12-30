#import "LSOrbitGame.h"

static CGFloat clamp(CGFloat x, CGFloat lo, CGFloat hi) {
    return MAX(lo, MIN(x, hi));
}

static const CGFloat dt = 1. / 120;
@implementation LSOrbitGame {
    NSArray<NSArray<NSValue *> *> *_layouts;
    NSMutableIndexSet *_active;
    LSParticle _dust[LSParticleCount];
    NSUInteger _tick;
}

- (instancetype)initWithStage:(LSStage)stage {
    if ((self = [super init])) {
        _stage = stage;
        NSURL *url = [NSBundle.mainBundle URLForResource:@"Orbits"
                                           withExtension:@"json"
                                            subdirectory:@"Models"];
        NSData *data = url ? [NSData dataWithContentsOfURL:url] : nil;
        NSArray *levels = data ? [NSJSONSerialization JSONObjectWithData:data options:0 error:nil] : nil;
        if (![levels isKindOfClass:NSArray.class] || levels.count != 2)
            return nil;
        NSMutableArray *layouts = [NSMutableArray array];
        for (NSArray *level in levels) {
            if (![level isKindOfClass:NSArray.class] || !level.count)
                return nil;
            NSMutableArray *points = [NSMutableArray array];
            for (NSArray *pair in level) {
                if (![pair isKindOfClass:NSArray.class] || pair.count != 2 ||
                    ![pair[0] isKindOfClass:NSNumber.class] || ![pair[1] isKindOfClass:NSNumber.class])
                    return nil;
                CGPoint p = CGPointMake([pair[0] doubleValue], [pair[1] doubleValue]);
                if (!CGRectContainsPoint(CGRectMake(.05, .25, .9, .66), p))
                    return nil;
                [points addObject:[NSValue valueWithCGPoint:p]];
            }
            [layouts addObject:points];
        }
        _layouts = layouts;
        [self restart];
    }
    return self;
}

- (NSArray<NSValue *> *)centers {
    return _layouts[_level];
}

- (NSIndexSet *)lit {
    return _active;
}

- (const LSParticle *)particles {
    return _dust;
}

- (CGFloat)halfWidth {
    return _boost > 0 ? .19 : .115;
}

- (void)setPilot:(CGFloat)x {
    _pilot = clamp(x, self.halfWidth, 1 - self.halfWidth);
}

- (BOOL)finished {
    return _lives == 0 || _won;
}

- (void)serve {
    _pilot = .5;
    _ball = CGPointMake(.43, .204);
    _velocity = CGVectorMake(.21, .72);
    memset(_dust, 0, sizeof(_dust));
}

- (void)loadLevel:(NSInteger)level {
    _level = level;
    _active = [NSMutableIndexSet indexSet];
    _boost = 0;
    _chip = CGPointMake(.47, -1);
    if (_stage >= LSPower)
        _chip = CGPointMake(.61, .52);
    [self serve];
}

- (void)restart {
    _lives = 3;
    _won = NO;
    _tick = 0;
    [self loadLevel:0];
}

- (void)nextLayout {
    [self loadLevel:(_level + 1) % _layouts.count];
}

// 圆心向矩形投影。返回从最近点指向球心的向量，供检测和响应共用。
- (LSEvent)hitBeacon {
    if (_stage == LSDetect)
        [_active removeAllIndexes];
    for (NSUInteger i = 0; i < self.centers.count; i++) {
        if ([_active containsIndex:i])
            continue;
        CGPoint c = self.centers[i].CGPointValue;
        CGFloat dx = _ball.x - clamp(_ball.x, c.x - .042, c.x + .042),
                dy = _ball.y - clamp(_ball.y, c.y - .023, c.y + .023);
        CGFloat dist = hypot(dx, dy);
        if (dist > LSBallRadius)
            continue;
        [_active addIndex:i];
        if (_stage == LSDetect)
            continue;
        if (dist < 1e-6) {
            dx = 0;
            dy = _velocity.dy > 0 ? -1 : 1;
        } else {
            dx /= dist;
            dy /= dist;
        }
        _ball.x += dx * (LSBallRadius - dist);
        _ball.y += dy * (LSBallRadius - dist);
        CGFloat approach = _velocity.dx * dx + _velocity.dy * dy;
        if (approach < 0) {
            _velocity.dx -= 2 * approach * dx;
            _velocity.dy -= 2 * approach * dy;
        }
        if (_stage >= LSPower && _chip.y < 0 && _active.count % 3 == 1)
            _chip = c;
        if (_active.count == self.centers.count) {
            if (_stage == LSFinal && _level == 0)
                [self loadLevel:1];
            else
                _won = YES;
        }
        return LSBounce;
    }
    return 0;
}

- (LSEvent)step {
    if (self.finished || (_stage != LSStart && _stage < LSBall))
        return 0;
    _tick++;
    LSEvent event = 0;
    _ball.x += _velocity.dx * dt;
    _ball.y += _velocity.dy * dt;
    if (_ball.x < LSBallRadius || _ball.x > 1 - LSBallRadius) {
        _ball.x = clamp(_ball.x, LSBallRadius, 1 - LSBallRadius);
        _velocity.dx *= -1;
        event |= LSBounce;
    }
    if (_ball.y > 1 - LSBallRadius) {
        _ball.y = 1 - LSBallRadius;
        _velocity.dy *= -1;
        event |= LSBounce;
    }
    if (_stage == LSStart || _stage >= LSDetect)
        event |= [self hitBeacon];
    if (_stage == LSBall || _stage == LSDetect) {
        if (_ball.y < LSBallRadius) {
            _ball.y = LSBallRadius;
            _velocity.dy *= -1;
        }
        return event;
    }
    if (_velocity.dy < 0 && _ball.y <= .13 && _ball.y >= .11 &&
        fabs(_ball.x - _pilot) <= self.halfWidth + LSBallRadius * .5) {
        CGFloat a = clamp((_ball.x - _pilot) / self.halfWidth, -1, 1) * 1.04;
        _velocity = CGVectorMake(.76 * sin(a), .76 * cos(a));
        _ball.y = .131;
        event |= LSBounce;
    }
    if (_ball.y < -LSBallRadius) {
        _lives--;
        [self serve];
        return event;
    }
    if (_stage >= LSPower) {
        _boost = MAX(0, _boost - dt);
        if (_chip.y > 0) {
            _chip.y -= .32 * dt;
            if (_chip.y < .13 && _chip.y > .08 && fabs(_chip.x - _pilot) < self.halfWidth + .016) {
                _boost = 5;
                self.pilot = _pilot;
                _chip.y = -1;
                event |= LSCollect;
            }
        }
    }
    if (_stage >= LSTrail) {
        for (int i = 0; i < LSParticleCount; i++) {
            LSParticle *p = &_dust[i];
            p->remaining -= dt;
            p->position.x += p->drift.dx * dt;
            p->position.y += p->drift.dy * dt;
        }
        _dust[_tick % LSParticleCount] =
            (LSParticle){_ball, CGVectorMake(.12 * cos(_tick * 1.7), .12 * sin(_tick * 1.7)), .33};
    }
    return event;
}

@end
