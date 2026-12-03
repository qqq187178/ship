require "luascript/script/config/gameconfig/relativeCfg"
require "luascript/script/config/gameconfig/abilityCfg"

tank = {
    container,
    sprite, --坦克图片
    shellSp, --子弹
    tankBarrelSP, --坦克炮管
    lightSp, --开火闪光
    tid,
    num, --剩余坦克数量
    isSpace, --坦克站位，因为此位置没有坦克
    pos,
    area, -- 1=右上角 2=左下角
    isG, --是否是G 红色子弹效果
    willDie = false,
    abilityPos,
    --30度角
    leftDownPos = {ccp(139, 507), ccp(240, 341), ccp(409, 370), ccp(104, 291), ccp(146, 125), ccp(338, 178)}, --左下角6个坦克位置
    
    rightTopPos = {ccp(230, 694), ccp(359, 603), ccp(510, 512), ccp(291, 821), ccp(427, 738), ccp(557, 658)}, --右上角6个坦克位置
    
    leftDownShellEndPos = {ccp(640, 713), ccp(640, 542), ccp(640, 383), ccp(640, 560), ccp(640, 415), ccp(640, 273)}, --左方每个坦克的子弹终点值,6个
    
    rightTopShellEndPos = {ccp(-40, 560), ccp(-40, 415), ccp(-40, 250), ccp(-40, 668), ccp(0, 535), ccp(0, 380)}, --右方每个坦克的子弹终点值,6个
    tankPosition = nil,
    randMoveDirect = 1, --1:前进 -1:后退
    randMove = false,
    tickIndex = 0,
    randPosition,
    tankFireSp, --坦克开火动画
    needShock = false,
    shockIndex = 1,
    inBattle = false,
    fireNum = 0, --开火次数
    fireNum2 = 0, -- 第二种开火方式的开火次数
    tankNumSp, --坦克数量容器
    tankNumLb, --坦克数量label
    subLife, --扣除血量
    leftNum, --剩余坦克数量
    subLifeLb, --扣除血量飘字提示
    
    greatRouteLandId, -- 伟大航线要塞id，用于找到boss数据
    
    beAttackedEffectFrameCount = {[1] = 21, [2] = 36, [4] = 16, [8] = 20},
    beAttackedEffectScale = {[1] = 1, [2] = 0.8, [4] = 0.9, [8] = 0.95, 1, 1},
    tankRippleScale = {[1] = 1, [2] = 1, [4] = 1, [8] = 1.5},
    attackType = {[10001] = 1, [10002] = 3, [10003] = 3, [10004] = 3, [10005] = 3, [10011] = 1, [10012] = 1, [10013] = 1, [10014] = 1, [10015] = 1, [10021] = 1, [10022] = 2, [10023] = 2, [10024] = 2, [10025] = 2, [10031] = 6, [10032] = 6, [10033] = 6, [10034] = 6, [10035] = 6, [10041] = 2, [10042] = 2, [10043] = 2, [10044] = 2, [10045] = 2, [10051] = 1, [10052] = 1, [10053] = 1, [10054] = 1, [10055] = 1, [10061] = 2, [10062] = 2, [10063] = 2, [10064] = 2, [10065] = 2, [10071] = 3, [10072] = 3, [10073] = 3, [10074] = 3, [10075] = 3, [10081] = 6, [10082] = 6, [10083] = 6, [10084] = 6, [10085] = 6, [10006] = 3, [10016] = 1, [10026] = 2, [10036] = 6, [10093] = 3, [10103] = 1, [10113] = 1, [10123] = 3, [10007] = 3, [10017] = 1, [10027] = 2, [10037] = 6, [10094] = 3, [10114] = 1, [10124] = 3, [20153] = 6, [20154] = 6, [20155] = 6, [10095] = 3, [20055] = 1, [20065] = 2, [20115] = 1, [20125] = 3, [99998] = 6, [99999] = 6, [10163] = 6, [10164] = 6, [10165] = 6, [10008] = 7, [10018] = 8, [10028] = 9, [10038] = 10,[99997] = 6,}, --(轻型战列舰、轻型护卫舰、轻型潜艇的攻击类型是单体，除此以外所有的战列舰的攻击类型都是横排（3）、所有的护卫舰的攻击类型都是纵排（2）、所有潜艇的攻击类型都是单体（1）、所有航母的攻击类型都是全体（6）)
    l_tankBulletRotate = {[10001] = 30, [10002] = 30, [10003] = 30, [10004] = 30, [10005] = 30, [10011] = 30, [10012] = 30, [10013] = 30, [10014] = 30, [10015] = 30, [10021] = 41.77, [10022] = 41.77, [10023] = 39.68, [10024] = 39.68, [10025] = 40.3, [10031] = 45, [10032] = 45, [10033] = 45, [10034] = 45, [10035] = 45, [10041] = 30, [10042] = 30, [10043] = 30, [10044] = 30, [10045] = 30, [10051] = 30, [10052] = 30, [10053] = 30, [10054] = 30, [10055] = 30, [10061] = 53.68, [10062] = 53.68, [10063] = 53.68, [10064] = 53.68, [10065] = 53.68, [10071] = 30, [10072] = 30, [10073] = 30, [10074] = 30, [10075] = 30, [10081] = 45, [10082] = 45, [10083] = 45, [10084] = 45, [10085] = 45, [10006] = 30, [10016] = 30, [10026] = 40.3, [10036] = 45, [10093] = 30, [10103] = 30, [10113] = 30, [10123] = 30, [10007] = 30, [10017] = 30, [10027] = 40.3, [10037] = 45, [10094] = 30, [10114] = 30, [10124] = 30, [20153] = 45, [20154] = 45, [20155] = 45, [10095] = 30, [20055] = 30, [20065] = 30, [20115] = 30, [20125] = 30, [99998] = 45, [99999] = 45, [10163] = 45, [10164] = 45, [10165] = 45, [10008] = 30, [99997] = 45,}, --右方向上旋转为正数 控制子弹飞行角度
    r_tankBulletRotate = {[10001] = -150, [10002] = -150, [10003] = -150, [10004] = -150, [10005] = -150, [10011] = -150, [10012] = -150, [10013] = -150, [10014] = -150, [10015] = -150, [10021] = 180, [10022] = 185, [10023] = 190, [10024] = 190, [10025] = 190, [10031] = 180, [10032] = 190, [10033] = 190, [10034] = 190, [10035] = 190, [10041] = -150, [10042] = -150, [10043] = -150, [10044] = -150, [10045] = -150, [10051] = -150, [10052] = -150, [10053] = -150, [10054] = -150, [10055] = -150, [10061] = 180, [10062] = 180, [10063] = 180, [10064] = 180, [10065] = 180, [10071] = -150, [10072] = -150, [10073] = -150, [10074] = -150, [10075] = -150, [10081] = 180, [10082] = 190, [10083] = 190, [10084] = 190, [10085] = 190, [10006] = -150, [10016] = -150, [10026] = 190, [10036] = 190, [10093] = -150, [10103] = -150, [10113] = -150, [10123] = -150, [10007] = -150, [10017] = -150, [10027] = 190, [10037] = 190, [10094] = -150, [10114] = -150, [10124] = -150, [20153] = 190, [20154] = 190, [20155] = 190, [10095] = -150, [20055] = -150, [20065] = -150, [20115] = -150, [20125] = -150, [99998] = 190, [99999] = 190, [10163] = 190, [20153] = 190, [20153] = 190, [10008] = 30, [99997] = 190, },
    
    leftDownShellStartPos = {[10001] = {ccp(80, 0), ccp(-5, 53), ccp(-33, 43)}, [10002] = {ccp(75, 10), ccp(45, 40), ccp(-15, 50)}, [10003] = {ccp(80, 0), ccp(45, 20), ccp(-20, 40)}, [10004] = {ccp(75, 10), ccp(50, 15), ccp(-20, 50)}, [10005] = {ccp(90, 10), ccp(25, 40), ccp(-10, 60)}, [10011] = ccp(42, 35), [10012] = ccp(42, 35), [10013] = ccp(42, 35), [10014] = ccp(42, 35), [10015] = ccp(42, 35), [10021] = {ccp(-16, 50), ccp(-27, -13 - 10)}, [10022] = {ccp(-7, 33), ccp(-19, 39 - 10)}, [10023] = {ccp(45, -12), ccp(31, -1 - 10)}, [10024] = {ccp(-14, 27), ccp(-29, 38 - 10)}, [10025] = {ccp(-9, 26), ccp(-30, 32 - 10)}, [10031] = ccp(-70, -45), [10032] = ccp(-70, -45), [10033] = ccp(-70, -45), [10034] = ccp(-70, -45), [10035] = ccp(-70, -45), [10041] = ccp(80, 50), [10042] = ccp(80, 50), [10043] = {ccp(-20, 43), ccp(-39, 52 - 10)}, [10044] = {ccp(-42, 44), ccp(-55, 51 - 10)}, [10045] = {ccp(3, 14), ccp(-42, 35 - 10)}, [10051] = ccp(80, 50), [10052] = ccp(80, 50), [10053] = ccp(80, 50), [10054] = ccp(80, 50), [10055] = ccp(80, 50), [10061] = ccp(80, 85), [10062] = ccp(80, 85), [10063] = {ccp(-29, 38), ccp(-57, 50 - 10)}, [10064] = {ccp(-18, 25), ccp(-61, 46 - 10)}, [10065] = ccp(80, 85), [10071] = ccp(80, 60), [10072] = ccp(80, 60), [10073] = {ccp(80, -25), ccp(-35, 50), ccp(-55, 55)}, [10074] = {ccp(75, -15), ccp(-40, 55), ccp(-60, 60)}, [10075] = {ccp(70, 5), ccp(-5, 40), ccp(-15, 50)}, [10081] = ccp(40, 50), [10082] = ccp(-70, -45), [10083] = ccp(84, 75), [10084] = ccp(84, 78), [10085] = ccp(90, 87), [10006] = {ccp(65, -15), ccp(-5, 53), ccp(-33, 43)}, [10016] = ccp(42, 35), [10026] = {ccp(-33, 31), ccp(-67, 44 - 10)}, [10036] = {ccp(92, -5), ccp(65, 5), ccp(-45, 60)}, [10093] = {ccp(75, -17), ccp(57, -2), ccp(-45, 45)}, [10103] = ccp(80, 50), [10113] = ccp(80, 50), [10123] = {ccp(92, -5), ccp(65, 5), ccp(-45, 60)}, [10007] = {ccp(75, -0), ccp(-30, 40), ccp(-65, 55)}, [10017] = ccp(42, 35), [10027] = {ccp(-52, 30), ccp(-77, 50 - 10)}, [10037] = ccp(92, -5), [10094] = {ccp(100, 5), ccp(35, 35), ccp(-20, 60)}, [10114] = ccp(42, 35), [10124] = {ccp(90, 0), ccp(25, 45), ccp(-35, 70)}, [20153] = ccp(-70, -45), [20154] = ccp(-70, -45), [20155] = ccp(-70, -45), [10095] = {ccp(55, -10), ccp(35, 0), ccp(-28, 40)}, [20055] = ccp(42, 35), [20065] = {ccp(20, 5), ccp(-42, 42 - 10)}, [20115] = ccp(42, 35), [20125] = {ccp(55, -10), ccp(-40, 35), ccp(-55, 45)}, [99998] = {ccp(80, -25), ccp(-35, 50), ccp(-55, 55), ccp(-105, 55)}, [99999] = {ccp(80, -25), ccp(-35, 50), ccp(-55, 55), ccp(-105, 55)}, [10163] = ccp(84, 75), [10164] = ccp(84, 75), [10165] = ccp(84, 75), [10008] = {ccp(55, -10), ccp(35, 0), ccp(-28, 40)}, [10028] = {ccp(20, 5), ccp(-10, 20), ccp(-42, 42 - 10)}, [99997] = {ccp(80, -25), ccp(-35, 50), ccp(-55, 55), ccp(-105, 55)},}, --每个坦克子弹相对坦克本身的坐标偏移 [10026]=ccp(-62,21)
    rightTopShellStartPos = {[10001] = {ccp(-90, 5), ccp(5, -53), ccp(25, -43)}, [10002] = {ccp(-90, 5), ccp(-50, -5), ccp(-10, -35)}, [10003] = {ccp(-90, 5), ccp(-70, -15), ccp(15, -45)}, [10004] = {ccp(-90, 5), ccp(-45, -10), ccp(5, -35)}, [10005] = {ccp(-100, 5), ccp(-35, -15), ccp(5, -35)}, [10011] = ccp(-40, -35), [10012] = ccp(-40, -35), [10013] = ccp(-40, -35), [10014] = ccp(-40, -35), [10015] = ccp(-40, -35), [10021] = {ccp(34, 0), ccp(43, -5)}, [10022] = {ccp(21, -3), ccp(26, -11)}, [10023] = {ccp(-49, 36), ccp(-28, 30)}, [10024] = {ccp(27, -10), ccp(50, -15)}, [10025] = {ccp(19, -9), ccp(44, -14)}, [10031] = ccp(70, 55), [10032] = ccp(70, 55), [10033] = ccp(70, 55), [10034] = ccp(70, 55), [10035] = ccp(70, 55), [10041] = ccp(-80, -30), [10042] = ccp(-80, -30), [10043] = {ccp(13, 4), ccp(27, -2)}, [10044] = {ccp(45, 4), ccp(58, -2)}, [10045] = {ccp(-6, 6), ccp(41, -5)}, [10051] = ccp(-80, -30), [10052] = ccp(-80, -30), [10053] = ccp(-80, -30), [10054] = ccp(-80, -30), [10055] = ccp(-80, -30), [10061] = ccp(-80, 20), [10062] = ccp(-80, 20), [10063] = {ccp(20, -2), ccp(49, -7)}, [10064] = {ccp(17, 9), ccp(59, -11)}, [10065] = ccp(-80, 20), [10071] = ccp(-80, -30), [10072] = ccp(-80, -30), [10073] = {ccp(-65, 20), ccp(35, -30), ccp(55, -40)}, [10074] = {ccp(-75, 20), ccp(30, -30), ccp(60, -40)}, [10075] = {ccp(-80, 0), ccp(-10, -40), ccp(5, -45)}, [10081] = ccp(-10, 35), [10082] = ccp(70, 55), [10083] = ccp(-14, 27), [10084] = ccp(-45, 15), [10085] = ccp(-50, 25), [10006] = {ccp(-65, 15), ccp(5, -53), ccp(25, -43)}, [10016] = ccp(-40, -35), [10026] = {ccp(24, -1), ccp(60, -30)}, [10036] = {ccp(-90, 35), ccp(-65, 20), ccp(40, -40)}, [10093] = {ccp(-76, 10), ccp(-65, 5), ccp(45, -55)}, [10103] = ccp(-80, -30), [10113] = ccp(-80, -30), [10123] = {ccp(-90, 35), ccp(-65, 20), ccp(40, -40)}, [10007] = {ccp(-85, 25), ccp(-15, -13), ccp(45, -35)}, [10017] = ccp(-40, -35), [10027] = {ccp(51, -15), ccp(75, -26)}, [10037] = ccp(-90, 35), [10094] = {ccp(-110, 10), ccp(-45, -15), ccp(15, -35)}, [10114] = ccp(-80, -30), [10124] = {ccp(-100, 10), ccp(-30, -30), ccp(40, -55)}, [20153] = ccp(70, 55), [20154] = ccp(70, 55), [20155] = ccp(70, 55), [10095] = {ccp(-60, 10), ccp(-45, 0), ccp(30, -30)}, [20055] = ccp(-80, -30), [20065] = {ccp(-22, 31), ccp(39, 8)}, [20115] = ccp(-80, -30), [20125] = {ccp(-60, 10), ccp(30, -25), ccp(55, -40)}, [99998] = {ccp(-65, 20), ccp(-5, -30), ccp(35, -30), ccp(55, -40), ccp(105, -40), ccp(155, -40)}, [99999] = {ccp(-65, 20), ccp(-5, -30), ccp(35, -30), ccp(55, -40), ccp(105, -40), ccp(155, -40)}, [10163] = ccp(-14, 27), [10164] = ccp(-14, 27), [10165] = ccp(-14, 27), [10008] = {ccp(-60, 10), ccp(-45, 0), ccp(30, -30)}, [10028] = {ccp(-22, 31), ccp(8, 16), ccp(39, 8)}, [99997] = {ccp(-65, 20), ccp(-5, -30), ccp(35, -30), ccp(55, -40), ccp(105, -40), ccp(155, -40)}, }, --每个坦克子弹相对坦克本身的坐标偏移[10026]=ccp(28,30)
    
    rtankFirePos = {[10001] = {ccp(-80, 0), ccp(5, -53), ccp(25, -43)}, [10002] = {ccp(-80, 0), ccp(-45, -15), ccp(5, -35)}, [10003] = {ccp(-95, 15), ccp(-55, -10), ccp(25, -40)}, [10004] = {ccp(-90, 5), ccp(-45, -20), ccp(15, -35)}, [10005] = {ccp(-90, 5), ccp(-25, -15), ccp(5, -40)}, [10011] = ccp(-70, -20), [10012] = ccp(-70, -20), [10013] = ccp(-70, -20), [10014] = ccp(-70, -20), [10015] = ccp(-70, -20), [10021] = ccp(-27, -8), [10022] = ccp(-70, 40), [10023] = ccp(-70, 40), [10024] = ccp(-70, 40), [10025] = ccp(-70, 40), [10031] = ccp(-50, 25), [10032] = ccp(-50, 25), [10033] = ccp(-50, 25), [10034] = ccp(-50, 25), [10035] = ccp(-50, 25), [10041] = ccp(-70, -20), [10042] = ccp(-70, -20), [10043] = {ccp(-70, -20), ccp(-40, -20)}, [10044] = {ccp(40, 30), ccp(50, 40)}, [10045] = {ccp(40, 30), ccp(50, 40)}, [10051] = ccp(-70, -20), [10052] = ccp(-70, -20), [10053] = ccp(-70, -20), [10054] = ccp(-70, -20), [10055] = ccp(-70, -20), [10061] = ccp(-70, 10), [10062] = ccp(-70, 10), [10063] = {ccp(40, 30), ccp(50, 40)}, [10064] = ccp(-70, 10), [10065] = ccp(-70, 10), [10071] = ccp(-70, -20), [10072] = ccp(-70, -20), [10073] = {ccp(-90, 10), ccp(10, -40), ccp(30, -50)}, [10074] = {ccp(-95, 20), ccp(10, -40), ccp(35, -45)}, [10075] = {ccp(-80, 0), ccp(-10, -40), ccp(5, -45)}, [10081] = ccp(-70, -20), [10082] = ccp(-50, 25), [10083] = ccp(-70, -20), [10084] = ccp(-70, -20), [10085] = ccp(-70, -20), [10006] = {ccp(-65, 15), ccp(5, -53), ccp(25, -43)}, [10016] = ccp(-70, -20), [10026] = {ccp(-136, 8), ccp(-36, 8)}, [10036] = {ccp(-115, 20), ccp(-90, 10), ccp(20, -50)}, [10093] = {ccp(-100, 5), ccp(-85, 0), ccp(25, -60)}, [10103] = ccp(-70, -20), [10113] = ccp(-70, -20), [10123] = {ccp(-115, 20), ccp(-90, 10), ccp(20, -50)}, [10007] = {ccp(-85, 15), ccp(-35, -23), ccp(25, -43)}, [10017] = ccp(-70, -20), [10027] = {ccp(-136, 8), ccp(-36, 8)}, [10037] = ccp(-115, 20), [10094] = {ccp(-110, 10), ccp(-45, -15), ccp(15, -35)}, [10114] = ccp(-70, -20), [10124] = {ccp(-100, 10), ccp(-30, -30), ccp(40, -55)}, [20153] = ccp(-50, 25), [20154] = ccp(-50, 25), [20155] = ccp(-50, 25), [10095] = {ccp(-75, 5), ccp(-55, -2), ccp(15, -32)}, [20055] = ccp(-70, -20), [20065] = {ccp(40, 30), ccp(50, 40)}, [20115] = ccp(-70, -20), [20125] = {ccp(-85, 10), ccp(12, -35), ccp(33, -45)}, [99998] = {ccp(-100, 5), ccp(-85, 0), ccp(25, -60), ccp(65, -60)}, [99999] = {ccp(-100, 5), ccp(-85, 0), ccp(25, -60), ccp(65, -60)}, [10163] = ccp(-70, -20), [10164] = ccp(-70, -20), [10165] = ccp(-70, -20), [10008] = {ccp(-75, 5), ccp(-55, -2), ccp(15, -32)}, [99997] = {ccp(-100, 5), ccp(-85, 0), ccp(25, -60), ccp(65, -60)},}, --右边坦克开火动画位置
    ltankFirePos = {[10001] = {ccp(100, 0), ccp(-5, 53), ccp(-33, 43)}, [10002] = {ccp(90, 0), ccp(45, 25), ccp(-5, 40)}, [10003] = {ccp(90, 0), ccp(65, 15), ccp(-10, 40)}, [10004] = {ccp(95, 5), ccp(55, 20), ccp(0, 50)}, [10005] = {ccp(100, 5), ccp(55, 25), ccp(0, 45)}, [10011] = ccp(80, 50), [10012] = ccp(80, 50), [10013] = ccp(80, 50), [10014] = ccp(80, 50), [10015] = ccp(80, 50), [10021] = ccp(22, 28), [10022] = ccp(80, 100), [10023] = ccp(80, 93), [10024] = ccp(80, 100), [10025] = ccp(80, 100), [10031] = ccp(85, 70), [10032] = ccp(85, 70), [10033] = ccp(85, 70), [10034] = ccp(85, 70), [10035] = ccp(85, 70), [10041] = ccp(80, 50), [10042] = ccp(80, 50), [10043] = {ccp(80, 50), ccp(50, 50)}, [10044] = {ccp(-65, 0), ccp(-80, 10)}, [10045] = {ccp(-65, 0), ccp(-80, 10)}, [10051] = ccp(80, 50), [10052] = ccp(80, 50), [10053] = ccp(80, 50), [10054] = ccp(80, 50), [10055] = ccp(80, 50), [10061] = ccp(80, 75), [10062] = ccp(80, 75), [10063] = {ccp(-65, 0), ccp(-80, 10)}, [10064] = ccp(80, 75), [10065] = ccp(80, 75), [10071] = ccp(80, 60), [10072] = ccp(80, 60), [10073] = {ccp(105, -5), ccp(-5, 60), ccp(-30, 70)}, [10074] = {ccp(105, -5), ccp(-5, 60), ccp(-30, 70)}, [10075] = {ccp(70, 5), ccp(-5, 40), ccp(-15, 50)}, [10081] = ccp(40, 50), [10082] = ccp(85, 70), [10083] = ccp(65, 55), [10084] = ccp(80, 63), [10085] = ccp(85, 70), [10006] = {ccp(65, -15), ccp(-5, 53), ccp(-33, 43)}, [10016] = ccp(80, 50), [10026] = {ccp(-55, 36), ccp(25, 36)}, [10036] = {ccp(117, 0), ccp(90, 15), ccp(-15, 70)}, [10093] = {ccp(100, -5), ccp(82, 10), ccp(-20, 50)}, [10103] = ccp(80, 50), [10113] = ccp(80, 50), [10123] = {ccp(117, 0), ccp(90, 15), ccp(-15, 70)}, [10007] = {ccp(100, 10), ccp(0, 45), ccp(-35, 65)}, [10017] = ccp(80, 50), [10027] = {ccp(-55, 36), ccp(25, 36)}, [10037] = ccp(117, 0), [10094] = {ccp(100, 5), ccp(35, 35), ccp(-20, 60)}, [10114] = ccp(80, 50), [10124] = {ccp(90, 0), ccp(25, 45), ccp(-35, 70)}, [20153] = ccp(85, 70), [20154] = ccp(85, 70), [20155] = ccp(85, 70), [10095] = {ccp(75, 5), ccp(60, 16), ccp(-10, 50)}, [20055] = ccp(80, 50), [20065] = {ccp(-65, 0), ccp(-80, 10)}, [20115] = ccp(80, 50), [20125] = {ccp(70, 5), ccp(-12, 48), ccp(-26, 55)}, [99998] = ccp(85, 70), [99999] = ccp(85, 70), [10163] = ccp(65, 55), [10164] = ccp(65, 55), [10165] = ccp(65, 55), [10008] = {ccp(75, 5), ccp(60, 16), ccp(-10, 50)}, [99997] = ccp(85, 70),}, --左边坦克开火动画位置
    
    tankBulletCfg = {[1] = {"paodan.png", "paodan.png"}, [2] = {"yulei.png", "yulei.png"}, [4] = {"newDaoDan_1.png", "newDaoDan_1.png"}, [8] = {"plane1_1.png", "plane2_1.png"}},
    --爆炸动画偏移
    bombPos = {[1] = {ccp(-40, -20), ccp(5, 5), ccp(40, -20)}, [2] = {ccp(-30, -10), ccp(-5, 0), ccp(40, 5)}, [4] = {ccp(-40, 15), ccp(-10, -5), ccp(20, 20)}, [8] = {ccp(-40, -10), ccp(-10, -5), ccp(10, 5), ccp(30, -10)}},

    -- 飞艇伤害导弹位移动画的起始点{左下角的起始点, 右上角的起始点}
    airShipAttackStartPos = {ccp(500,280), ccp(140,G_SH-230)},

    monsterFireTime=0, -- 银龙部队boss已经攻击的次数

    --舰队编制技能特效名字
    shipFormationSkillName={["LA"] = 1, ["LB"] = 1, ["LC"] = 1, ["LD"] = 1, ["LE"] = 1, ["LF"] = 1, ["LG"] = 1, ["LH"] = 1, ["LI"] = 1, ["LJ"] = 1, ["LK"] = 1, ["LL"] = 1, ["LM"] = 1, ["LN"] = 1, ["LO"] = 1, ["LP"] = 1},
    TAG_mechaSkillMH = false, -- m4机甲的技能燃烧状态标识，如果有此标识，每回合结束都会受到燃烧伤害mechartMh
    effectTag = {
        EFFECT_BUFF_M6_mb = 7117, -- 麻痹
        EFFECT_BUFF_M6_ss = 7118, -- 受损
        EFFECT_BUFF_M6_hd = 7119, -- 护盾
        EFFECT_BUFF_M6_hdsl = 7120, -- 护盾碎裂
    },
}

-- 是否能攻击，机甲m6技能，麻痹效果不能攻击
function tank:canAtt()
    local mbSp = tolua.cast(self.container:getChildByTag(self.effectTag.EFFECT_BUFF_M6_mb), "CCSprite")
    if mbSp then
        return false
    end
    return true
end

--实例化一个坦克 tid:坦克类型(1-20),num:坦克数量 pos:坦克位置1-6  area:坦克所在的区域 1：右上角 2:左下角
function tank:new(tid, num, pos, area, isSpace, parent, greatRouteLandId, initialData)
    local nc = {
        
    }
    setmetatable(nc, self)
    self.__index = self
    nc.tid = tid
    nc.num = num
    nc.pos = pos
    nc.area = area
    nc.isSpace = isSpace
    nc.tickIndex = pos * 7 + (pos + 13) * 20
    nc.parent = parent
    nc.bufPicDataTb = {}--显示坦克buf debuf 图片的 数据信息（存放sp,buf的key,排列位置）
    nc.bufAllTb = {}--保存当前坦克所拥有的所有buf,debuf的key
    nc.bufShowMask = nil--显示buf图片的容器
    nc.bufSmallDialog = nil
    nc.moreBufShow = {}
    nc.curTankNums = nil
    nc.maxTankNums = nil -- 初始血量
    nc.beSkillCD = {}--当前坦克被攻击时中的技能，用于回合结束后，判断是否消除
    nc.greatRouteLandId = greatRouteLandId
    nc.initialData = initialData
    nc.dtEquipPoint = 0 -- 海域科技 核心装备 能量点

    -- 飞艇对船造成的技能效果的数据
    nc.asSkillInfo = {s3={}, s4={}, s5={}, s106={}, s107={}, s108={}, s109={}, s110={}, s10={}, s11={}, s11_hd={}} -- 印记效果的当前层数
    nc.asSkillSpTagCfg = {s3 = 10000, s4 = 20000, s5 = 30000, s6=70000, s106=40000, s107=40000, s108=40000, s109=40000, s110=40000, s101=50000, s102=50000, s103=50000, s104=50000, s105=50000, s111=60000, s112=60000, s113=60000, s114=60000, s115=60000, s9=70000, s10=80000, s11=90000}


    nc:init()
    
    return nc
end

function tank:init()
    if G_isIphone5() == true then
        self.rightTopPos = {ccp(215, 722.5), ccp(374, 758.5), ccp(450, 600.5), ccp(303, 911.5), ccp(454, 956.5), ccp(526, 797.5)}
        self.leftDownPos = {ccp(163, 456.5), ccp(255, 289.5), ccp(416, 323.5), ccp(124, 239.5), ccp(165, 98.5), ccp(355, 119.5)}
    elseif G_isIphoneX() == true then
        self.rightTopPos = {ccp(215, 722.5 + 100), ccp(374, 758.5 + 100), ccp(450, 600.5 + 100), ccp(303, 911.5 + 100), ccp(454, 956.5 + 100), ccp(526, 797.5 + 100)}
        self.leftDownPos = {ccp(163, 456.5), ccp(255, 289.5), ccp(416, 323.5), ccp(124, 239.5), ccp(165, 98.5), ccp(355, 119.5)}
    else
        self.rightTopPos = {ccp(224, 593.5), ccp(385, 607.5), ccp(498, 459.5), ccp(284, 749.5), ccp(454, 759.5), ccp(526, 629.5)}
        self.leftDownPos = {ccp(144, 392.5), ccp(251, 245.5), ccp(417, 258.5), ccp(116, 218.5), ccp(187, 89.5), ccp(352, 102.5)}
    end
    self.tankId = tonumber(RemoveFirstChar(self.tid))
    self.tid = GetTankOrderByTankId(tonumber(RemoveFirstChar(self.tid)))

    self.isYlbd = false
    if self.initialData and self.initialData.battleType == G_FIGHT_TYPE_YLBD and self.area == 1 and self.tankId == 99999 then
        self.isYlbd = true
    end

    self.isYbtzMonster = false
    if self.initialData and self.initialData.data.islandType and self.initialData.data.islandType == G_landType_YbtzMonster and self.area == 1 then
        self.isYbtzMonster = true
    end
    
    self.container = CCNode:create()
    if self.isSpace == true then
        self.container:setVisible(false)
    end
    
    local skinId = nil
    if self.initialData and self.initialData.data and self.initialData.data.report and self.initialData.data.report.d and self.initialData.data.report.d.boatskin then
        local areaTmp = self.initialData.data.report.d.boatskin[3 - self.area]--reportVoApi:getBoatSkinData(self.initialData.data,self.initialData.isAttacker)
        if areaTmp then
            skinId = areaTmp["a"..self.tankId]
        end
    end
    local tankFrameName, showSkinFlag = boatSkinVoApi:getFleetPicWithSkin(self.area, "a"..self.tankId, skinId, true) --"t"..self.tid.."_"..self.area..".png" --第5层
    if showSkinFlag == true then
        self.plist = boatSkinVoApi:loadBattleSkinPlist("a"..self.tankId)
    end
    if self.initialData and self.initialData.piaoLeiFlag == true and self.area == 1 then
        tankFrameName = "seaWar_piaoLei.png"
    elseif self.isYlbd == true then
        tankFrameName = "acYlbd_dragon0_eff0.png"
    elseif self.isYbtzMonster then
        local tType = tankCfg[self.tankId].type
        tankFrameName = "ybtz_idle"..tType.."_0.png"
    end
    self.sprite = CCSprite:createWithSpriteFrameName(tankFrameName)
    self:addShipMoveAction(0)
    self.container:addChild(self.sprite, 5) --坦克本身
    self.container:setScale(1)
    if skinId then
        self.effectPlist = boatSkinVoApi:addSkinEffect(self.tankId, self.area, self.sprite, nil, nil, skinId)
    end
    
    -- 船身底下的水波
    if self.tankId == 99998 or self.tankId == 99999 then
        self.sprite:setCascadeColorEnabled(true)
        if self.isYlbd == true then
        else
            for i = 1, 3 do
                local particleS = CCParticleSystemQuad:create("boatImage/Ripple.plist")
                particleS:setPositionType(kCCPositionTypeGrouped)
                particleS:setPosition(-360 + i * 150, -i * 80 + 130)
                self.container:addChild(particleS, 1)
                particleS:setScale(self.tankRippleScale[tonumber(tankCfg[self.tankId].type)])
            end
        end
    else
        local particleS = CCParticleSystemQuad:create("boatImage/Ripple.plist")
        particleS:setPositionType(kCCPositionTypeGrouped)
        particleS:setPosition(0, 0)
        self.container:addChild(particleS, 1)
        if self.initialData and self.initialData.piaoLeiFlag == true and self.area == 1 then
            particleS:setScale(0.8)
        else
            particleS:setScale(self.tankRippleScale[tonumber(tankCfg[self.tankId].type)])
        end
        if self.isYbtzMonster then
            particleS:setVisible(false)
        end
    end
    
    local function inEnd()
        self.container:stopAllActions()
        self.inBattle = true
    end
    if self.area == 1 then
        local delayT = 1.5
        if self.tankId == 99998 or self.tankId == 99999 then
            if G_isIphone5() == true then
                self.rightTopPos[self.pos] = ccp(self.rightTopPos[self.pos].x + 50, self.rightTopPos[self.pos].y + 50)
            elseif G_isIphoneX() == true then
                self.rightTopPos[self.pos] = ccp(self.rightTopPos[self.pos].x + 100, self.rightTopPos[self.pos].y + 100)
            else
                self.rightTopPos[self.pos] = ccp(self.rightTopPos[self.pos].x + 70, self.rightTopPos[self.pos].y + 70)
            end
            delayT = 3.5
        end
        if self.isYlbd == true then
            self.rightTopPos[self.pos] = ccp(430, G_SH-350)
        end
        local stPos = self.rightTopPos[self.pos]
        self.container:setPosition(ccp(stPos.x + 120, stPos.y - 75))
        self.tankPosition = self.rightTopPos[self.pos]
        self.randPosition = self.rightTopPos[self.pos]
        
        if self.isYlbd == true then -- 银龙部队直接站那
            self.container:setPosition(self.tankPosition)
            self.container:runAction(G_getActionSequence({CCDelayTime:create(delayT), CCCallFuncN:create(inEnd)}))
        else
            local inMvTo = CCMoveTo:create(delayT, self.tankPosition)
            local ffunc = CCCallFuncN:create(inEnd)
            local fseq = CCSequence:createWithTwoActions(inMvTo, ffunc)
            self.container:runAction(fseq)
        end
    else
        local stPos = self.leftDownPos[self.pos]
        
        self.container:setPosition(ccp(stPos.x - 120, stPos.y + 75))
        self.tankPosition = self.leftDownPos[self.pos]
        self.randPosition = self.leftDownPos[self.pos]
        
        local inMvTo = CCMoveTo:create(1.5, self.tankPosition)
        local ffunc = CCCallFuncN:create(inEnd)
        local fseq = CCSequence:createWithTwoActions(inMvTo, ffunc)
        self.container:runAction(fseq)
    end
    
    if self.parent and self.parent.tankLayer then
        local zorder = 2
        if self.isYlbd == true then
            zorder = 3
        end
        self.parent.tankLayer:addChild(self.container, zorder) --添加到战场
    end
    local capInSet = CCRect(5, 5, 1, 1)
    self.curTankNums = self.num
    self.maxTankNums = self.curTankNums
    local numBgPic = "BattleTankNumBg.png"
    self.tankNumSp = LuaCCScale9Sprite:createWithSpriteFrameName(numBgPic, capInSet, function()end)
    self.tankNumSp:setAnchorPoint(ccp(0, 0))
    self.tankNumSp:setContentSize(CCSizeMake(40, 24))
    self.tankNumSp:setPosition(ccp(-10, -30))
    self.container:addChild(self.tankNumSp, 8)
    self.tankNumLb = GetTTFLabel(self.curTankNums, 25)
    self.tankNumLb:setColor(G_ColorRed)
    self.tankNumLb:setAnchorPoint(ccp(0.5, 0.5))
    self.tankNumLb:setPosition(ccp(self.tankNumSp:getContentSize().width / 2, self.tankNumSp:getContentSize().height / 2))
    self.tankNumSp:addChild(self.tankNumLb)
    if self.tankNumLb:getContentSize().width > 40 then
        self.tankNumSp:setContentSize(CCSizeMake(self.tankNumLb:getContentSize().width + 10, 24))
        self.tankNumLb:setPosition(ccp(self.tankNumSp:getContentSize().width / 2, self.tankNumSp:getContentSize().height / 2))
    end
    
    local posCfg = homeCfg.tankPosition[self.tankId]
    if posCfg and posCfg.level then
        local lbColor
        local tLevel = tonumber(posCfg.level)
        if tLevel == 1 then
            lbColor = ccc3(61, 180, 55)--绿
        elseif tLevel == 2 then
            lbColor = ccc3(48, 151, 230)--蓝
        elseif tLevel == 3 then
            lbColor = ccc3(154, 79, 255)--紫
        elseif tLevel == 4 then
            lbColor = ccc3(208, 111, 17)--橙
        elseif tLevel == 5 then
            lbColor = ccc3(231, 34, 44)--红
        elseif tLevel == 5.5 then
            lbColor = ccc3(202, 180, 2)--黄
        elseif tLevel == 6 then
            lbColor = ccc3(202, 180, 2)--黄
        elseif tLevel == 6.5 then
            lbColor = ccc3(233, 76, 128)--粉
        elseif tLevel == 7 then
            lbColor = ccc3(233, 76, 128)--粉
        elseif tLevel == 7.5 or tLevel == 8 then
            lbColor = ccc3(53, 195, 193)--青
        end
        
        if lbColor then
            self.tankNumLb:setColor(lbColor)
        end
    end

    if self.initialData and self.initialData.piaoLeiFlag == true and self.area == 1 then
        self.tankNumLb:setColor(G_ColorWhite)
    end
    
    if self.tankId == 99998 or self.tankId == 99999 then
        self:addDestoryBossTank()
        self.tankNumSp:setVisible(false)
    else
        self.tankNumSp:setVisible(true)
    end

    if self.initialData then
        self.dtEquipPoint = domainTechVoApi:battleSceneFormatEquipPoint(self.initialData.data.report.d.dtEquip, self.area, self.pos)
        domainTechVoApi:battleSceneInitEquipPoint(
            self.container, 
            ccp(self.tankNumSp:getPositionX()+self.tankNumSp:getContentSize().width/2-20,self.tankNumSp:getPositionY()-2), 
            self.dtEquipPoint)
    end
    
end

-- 给船添加动作
function tank:addShipMoveAction(status) -- 0 待机状态 1 攻击状态 
    if self.sprite and self.isYlbd == true then
        if status == 0 then
            -- 水纹
            local waveShowInfo = {
                {ccp(195,230), 1}, --左下
                {ccp(270,200), 1}, --右下
                {ccp(225,275), 1}, --左上
                {ccp(305,258), 1}, --右上
            }
            for i = 1, #waveShowInfo, 1 do
                local waveSp = G_addOneEff(self.container, ccpAdd(waveShowInfo[i][1],ccp(-250,-200)), 9, "acYlbd_BossEff3_", {startIdx=0,blendInfo={GL_SRC_ALPHA,GL_ONE},anchorCcp=ccp(0.5,0.5),delay=0.1,childNum=11,scale=waveShowInfo[i][2]})
            end

            G_addOneEff(self.container, ccp(G_getW(self.container)/2-20,G_getH(self.container)/2-60), 9, "acYlbd_BossEff1_", {startIdx=0,blendInfo={GL_SRC_ALPHA,GL_ONE},anchorCcp=ccp(0.5,0.5),delay=0.1,childNum=-1,scale=2.1})
        elseif status == 1 and self.monsterFireTime <= 0 then
            local snakeL = G_addSp(self.container, ccp(G_getW(self.container)/2-0,G_getH(self.container)/2-0), "acYlbd_sL.png", {anchorCcp=ccp(0.5,0.5), childNum=11})
            snakeL:setOpacity(0)

            local ccFadeInC1 = CCFadeIn:create(0.5)
            local ccMoveByC1=CCMoveBy:create(0.5,ccp(0,-25))
            local ccSpawnC1 = CCSpawn:createWithTwoActions(ccFadeInC1,ccMoveByC1)

            local ccMoveByC3=CCMoveBy:create(0.5,ccp(0,5))
            local function showLaser()
                local laserL = G_addOneEff(self.container, ccp(G_getW(self.container)/2+284-370,G_getH(self.container)/2+194-50), 9, "acYlbd_BossEff2_", {isOne=true,startIdx=0,blendInfo={GL_SRC_ALPHA,GL_ONE},anchorCcp=ccp(0,0.5),delay=0.1,childNum=11,scale=0.8})
                laserL:setRotation(108)
                local laserR = G_addOneEff(self.container, ccp(G_getW(self.container)/2+509-370,G_getH(self.container)/2+140-50), 9, "acYlbd_BossEff2_", {isOne=true,startIdx=0,blendInfo={GL_SRC_ALPHA,GL_ONE},anchorCcp=ccp(0,0.5),delay=0.1,childNum=11,scale=0.8})
                laserR:setRotation(108)
                local laserM = G_addOneEff(self.container, ccp(G_getW(self.container)/2+397-370,G_getH(self.container)/2+208-50), 9, "acYlbd_BossEff2_", {isOne=true,startIdx=0,blendInfo={GL_SRC_ALPHA,GL_ONE},anchorCcp=ccp(0,0.5),delay=0.1,childNum=11,scale=1})
                laserM:setRotation(105)

                local ccDelay1=CCDelayTime:create(0.1)
                local ccRotate1=CCRotateTo:create(0.3, 80)
                local ccRotate2=CCRotateTo:create(0.3, 110)
                local acArr = CCArray:create()
                acArr:addObject(ccDelay1)
                acArr:addObject(ccRotate1)
                acArr:addObject(ccRotate2)
                laserL:runAction(CCSequence:create(acArr))

                local ccDelay1=CCDelayTime:create(0.1)
                local ccRotate1=CCRotateTo:create(0.3, 130)
                local ccRotate2=CCRotateTo:create(0.3, 100)
                local acArr = CCArray:create()
                acArr:addObject(ccDelay1)
                acArr:addObject(ccRotate1)
                acArr:addObject(ccRotate2)
                laserR:runAction(CCSequence:create(acArr))
            end
            local callFunc = CCCallFunc:create(showLaser)
            local ccDelayC1=CCDelayTime:create(1)
            local ccMoveByC5=CCMoveBy:create(0.5,ccp(0,-5))

            local ccFadeOutC1 = CCFadeOut:create(0.5)
            local ccMoveByC6=CCMoveBy:create(0.5,ccp(0,25))
            local ccSpawnC2 = CCSpawn:createWithTwoActions(ccFadeOutC1,ccMoveByC6)

            local acArr3 = CCArray:create()
            acArr3:addObject(ccSpawnC1)
            acArr3:addObject(ccMoveByC3)
            acArr3:addObject(callFunc)
            acArr3:addObject(ccDelayC1)
            acArr3:addObject(ccMoveByC5)
            acArr3:addObject(ccSpawnC2)

            snakeL:runAction(CCSequence:create(acArr3))

            local snakeR = G_addSp(self.container, ccp(G_getW(self.container)/2-0,G_getH(self.container)/2-0), "acYlbd_sR.png", {anchorCcp=ccp(0.5,0.5), childNum=11})
            snakeR:setOpacity(0)

            local ccFadeInC1 = CCFadeIn:create(0.5)
            local ccMoveByC1=CCMoveBy:create(0.5,ccp(0,-25))
            local ccSpawnC1 = CCSpawn:createWithTwoActions(ccFadeInC1,ccMoveByC1)

            local ccMoveByC3=CCMoveBy:create(0.5,ccp(0,5))
            local ccDelayC1=CCDelayTime:create(1)
            local ccMoveByC5=CCMoveBy:create(0.5,ccp(0,-5))

            local ccFadeOutC1 = CCFadeOut:create(0.5)
            local ccMoveByC6=CCMoveBy:create(0.5,ccp(0,25))
            local ccSpawnC2 = CCSpawn:createWithTwoActions(ccFadeOutC1,ccMoveByC6)

            local acArr4 = CCArray:create()
            acArr4:addObject(ccSpawnC1)
            acArr4:addObject(ccMoveByC3)
            acArr4:addObject(ccDelayC1)
            acArr4:addObject(ccMoveByC5)
            acArr4:addObject(ccSpawnC2)
            snakeR:runAction(CCSequence:create(acArr4))

            self.monsterFireTime = self.monsterFireTime + 1
        end
    elseif self.sprite and self.isYbtzMonster == true then
        -- 身体水波、尾巴水波
        G_addOneEff(self.container, ccp(self.sprite:getPositionX(), self.sprite:getPositionY()), 9, "ybtz_bodyRipple_", {anchorCcp=ccp(0.5,0.5),delay=0.1,childNum=4,isblend=false,startIdx=0})
        G_addOneEff(self.container, ccp(self.sprite:getPositionX(), self.sprite:getPositionY()), 9, "ybtz_water2_", {anchorCcp=ccp(0.5,0.5),delay=0.1,childNum=4,isblend=false,startIdx=0})
        local tType = tankCfg[self.tankId].type

        if status == 0 then -- 待机
            local function showIdle()

                local effPicName = "ybtz_idle"..tType.."_"
    
                local action1 = G_getImageSequenceAnimate(effPicName, 0, 16, 0.1)
                local seq = G_getActionSequence({action1})
                self.sprite:runAction(CCRepeatForever:create(seq))
            end
            self.sprite:runAction(G_getActionSequence({CCDelayTime:create(math.random()), CCCallFunc:create(showIdle)}))
        elseif status == 1 and self.monsterFireTime <= 0 then
            self.sprite:setOpacity(0)
            local atkSp
            local waterSp = CCSprite:createWithSpriteFrameName("ybtz_water1_18.png")
            waterSp:setPosition(ccp(self.sprite:getPositionX(), self.sprite:getPositionY()))
            G_setBlendFunc(waterSp, GL_SRC_ALPHA, GL_ONE)
            self.container:addChild(waterSp, 6)
            local function stopAttack()
                if waterSp then
                    waterSp:removeFromParentAndCleanup(true)
                    waterSp = nil
                end
                if atkSp then
                    atkSp:removeFromParentAndCleanup(true)
                    atkSp = nil
                end
                self.sprite:setOpacity(255)
            end
            local action = G_getImageSequenceAnimate("ybtz_water1_", 18, 27, 0.1)
            waterSp:runAction(G_getActionSequence({CCDelayTime:create(0.2), action}))

            atkSp = G_addOneEff(self.container, ccp(self.sprite:getPositionX(), self.sprite:getPositionY()), 32, "ybtz_atk"..tType.."_", {anchorCcp=ccp(0.5,0.5),delay=0.1,childNum=5,isblend=false,startIdx=23,isOne=true,callBack=stopAttack})
            self.monsterFireTime = self.monsterFireTime + 1
        end
    end
end

function tank:addDestoryBossTank()
    if self.isYlbd == true then
        do return end
    end
    local tankTb = self:getBossTankNum()
    
    local destoryPos = {ccp(198, 271), ccp(290, 258), ccp(358, 218), ccp(291, 353), ccp(426, 363), ccp(469, 289)}
    for i = 1, 6 do
        if tankTb[i] == nil then -- 遍历所有炮头，若某一个炮头损失了就添加损坏的图片
            local sp1 = self.sprite:getChildByTag(1010 + i)
            if sp1 == nil then
                local addDestoryTankSp = CCSprite:createWithSpriteFrameName("t"..self.tankId.."_1_2_"..i..".png")
                addDestoryTankSp:setAnchorPoint(ccp(0.5, 0.5))
                addDestoryTankSp:setPosition(getCenterPoint(self.sprite))
                self.sprite:addChild(addDestoryTankSp, 5)
                addDestoryTankSp:setTag(1010 + i)
                
                if i == 6 then
                    local smokePos = {ccp(130, 305), ccp(326, 188)}
                    for i = 1, 2 do
                        local p1 = CCParticleSystemQuad:create("public/boss/smoke.plist")
                        p1:setPositionType(kCCPositionTypeGrouped)
                        p1:setPosition(smokePos[i])
                        addDestoryTankSp:addChild(p1)
                    end
                end
            end
        end
    end
end

function tank:setDestroyColor(isRed)
    for i = 1, 6 do
        local sp1 = tolua.cast(self.sprite:getChildByTag(1010 + i), "CCSprite")
        if sp1 ~= nil then
            if isRed then
                sp1:setColor(G_ColorRed)
            else
                sp1:setColor(G_ColorWhite)
            end
        end
    end
end

function tank:getBossTankNum()
    local tankTb = {}
    local paotou = {}
    if BossBattleVoApi then
        paotou = BossBattleVoApi:getBossPaotou()
    end
    if self.tankId == 99998 then
        paotou = acNewYearsEveVoApi:getBossPaotou()
    end
    if self.num == -3 then
        paotou = allianceFubenVoApi:getBossPaotou()
    elseif self.num == -100 then
        paotou = greatRouteVoApi:getBossPaotou(self.greatRouteLandId)
    end
    for k, v in pairs(paotou) do
        if v and v == 1 then
            tankTb[k] = v
        end
    end
    return tankTb
end
--rate:开火动画频率 fireNum:开火次数
function tank:fire(rate, fireNum, norecord)
    -- print("tank:fire: ", self.tankId, self.fireNum,self.fireNum2)
    local tankTypeIndex = 1
    if tankCfg[self.tankId].type == "1" then
        PlayEffect(audioCfg.tank_1)
        tankTypeIndex = 1
    elseif tankCfg[self.tankId].type == "2" then
        PlayEffect(audioCfg.tank_2)
        tankTypeIndex = 2
    elseif tankCfg[self.tankId].type == "4" then
        PlayEffect(audioCfg.tank_3)
        tankTypeIndex = 3
    elseif tankCfg[self.tankId].type == "8" then
        PlayEffect(audioCfg.tank_4)
        tankTypeIndex = 4
    end

    -- 每次攻击获得1层转移印记，上限2层
    local curS3Data = self.asSkillInfo["s3"]
    if curS3Data then
        local curS3Num = curS3Data.imprintNum
        local hhNum = curS3Data.hhNum
        local curHhNum = self.parent.hhNum
        if curS3Data.maxImprintNum and curS3Num > 0 and curS3Num < curS3Data.maxImprintNum and curHhNum > hhNum then
            self.asSkillInfo["s3"].imprintNum = self.asSkillInfo["s3"].imprintNum + 1
            self:animationCtrlByAsSkill({skillId = "s3"})
        end
    end
    
    if self.tankId == 99998 or self.tankId == 99999 then
        tankTypeIndex = 1
    end
    
    self:showCircleLight()

    if self.isYbtzMonster == true then
        self:addShipMoveAction(1)
    end
    
    if tankCfg[self.tankId].type == "8" then
        if self.isYlbd == true and self.pos == 2 then
            self:addShipMoveAction(1)
            do return end
        end
        self:fireForMissile(rate, fireNum, norecord)
        if (self.tankId == 99998 or self.tankId == 99999) and self.fireNum2 > 0 then
            -- 世界Boss继续向下执行像战列舰一样开火~~
            local tb = BossBattleVoApi:getBossPaotou()
            if self.tankId == 99998 then
                tb = acNewYearsEveVoApi:getBossPaotou()
            end
            if self.num == -3 then
                tb = allianceFubenVoApi:getBossPaotou()
            elseif self.num == -100 then
                tb = greatRouteVoApi:getBossPaotou(self.greatRouteLandId)
            end
            if tb and tb[4 - self.fireNum2 + 1] ~= 1 then-- 炮头坏掉就不要开火了
                do
                    return
                end
            end
        else
            do
                return
            end
        end
    end
    if norecord == nil then
        if fireNum == nil then
            self.fireNum = 1
            if self.tankId == 99998 or self.tankId == 99999 then
                self.fireNum2 = 1
            end
        else
            self.fireNum = fireNum
            if self.tankId == 99998 or self.tankId == 99999 then
                self.fireNum2 = fireNum
            end
        end
    end
    
    self.needShock = true
    self.shockIndex = 1
    --************ 以下代码是开火动画
    --只有战列舰和世界Boss船才有开火动画
    if tankTypeIndex == 1 then
        
        if self.firePosNum == nil then
            self.firePosNum = 0
        end
        self.firePosNum = tonumber(self.firePosNum) + 1
        
        local tankFireFrameName = "newFire"..tankTypeIndex.."_1.png" --开火动画
        local tankFireSp = CCSprite:createWithSpriteFrameName(tankFireFrameName)
        
        local fireArr = CCArray:create()
        for kk = 1, 20 do
            local nameStr = "newFire"..tankTypeIndex.."_"..kk..".png"
            local frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(nameStr)
            fireArr:addObject(frame)
        end
        local animation = CCAnimation:createWithSpriteFrames(fireArr)
        
        if rate == nil then
            animation:setDelayPerUnit(0.05 / self.parent.warSpeed)
        else
            animation:setDelayPerUnit(rate / self.parent.warSpeed)
        end
        
        local animate = CCAnimate:create(animation)
        tankFireSp:setPosition(ccp(0, 0))
        if self.tankId == 99998 or self.tankId == 99999 then
            self.sprite:addChild(tankFireSp, 7)
        else
            self.container:addChild(tankFireSp, 7) --开火动画
        end
        
        if self.area == 1 then
            if self.tankId == 99998 or self.tankId == 99999 then
                local firePos = {ccp(116, 235), ccp(188, 197), ccp(234, 176), ccp(306, 138)}-- boss 开炮坐标
                local firePosIndex = SizeOfTable(firePos) - self.fireNum2 + 1
                if firePosIndex < 1 then
                    firePosIndex = 1
                end
                
                if firePosIndex > SizeOfTable(firePos) then
                    firePosIndex = SizeOfTable(firePos)
                end
                tankFireSp:setPosition(firePos[firePosIndex])
            else
                tankFireSp:setPosition(self.rtankFirePos[self.tankId][self.firePosNum])
            end
            local brato = 180 - (self.r_tankBulletRotate[self.tankId] < 0 and (360 + self.r_tankBulletRotate[self.tankId]) or self.r_tankBulletRotate[self.tankId])
            tankFireSp:setRotation(brato)
        elseif self.area == 2 then --左方坦克
            local posTb = self.ltankFirePos[self.tankId][self.firePosNum]
            if posTb then
                tankFireSp:setPosition(posTb)
                local brato = 0 - (self.r_tankBulletRotate[self.tankId] < 0 and (360 + self.r_tankBulletRotate[self.tankId]) or self.r_tankBulletRotate[self.tankId])
                tankFireSp:setRotation(brato)
            else
                print("为什么会打这里呢,...", self.tankId, self.firePosNum)
            end
        end
        
        local function removeFireSp()
            tankFireSp:removeFromParentAndCleanup(true)
            tankFireSp = nil
            if (self.tankId == 99998 or self.tankId == 99999) and self.fireNum2 > 0 then
                self:fire(0.04, 0, true)
                self.fireNum2 = self.fireNum2 - 1
            end
        end
        local ffunc = CCCallFuncN:create(removeFireSp)
        local fseq = CCSequence:createWithTwoActions(animate, ffunc)
        tankFireSp:runAction(fseq)
        tankFireSp:setScale(0.8)
        
        if self.tankId ~= 99998 and self.tankId ~= 99999 then
            local fireWave = CCSprite:createWithSpriteFrameName("newFireWave1_1.png")
            local fireWaveArr = CCArray:create()
            for kk = 1, 27 do
                local nameStr = "newFireWave1_"..kk..".png"
                local frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(nameStr)
                fireWaveArr:addObject(frame)
            end
            local fireWaveAnimation = CCAnimation:createWithSpriteFrames(fireWaveArr)
            if rate == nil then
                fireWaveAnimation:setDelayPerUnit(0.05 / self.parent.warSpeed)
            else
                fireWaveAnimation:setDelayPerUnit(rate / self.parent.warSpeed)
            end
            self.container:addChild(fireWave, 3)
            fireWave:setPosition(tankFireSp:getPosition())
            if self.firePosNum == 3 then
                fireWave:setPosition(tankFireSp:getPositionX() + 2, tankFireSp:getPositionY() - 3)
            end
            fireWave:setRotation(tankFireSp:getRotation())
            
            local function removeFireWaveSp()
                fireWave:removeFromParentAndCleanup(true)
                fireWave = nil
            end
            local ffunc = CCCallFuncN:create(removeFireWaveSp)
            local fireWaveAnimate = CCAnimate:create(fireWaveAnimation)
            local fseq = CCSequence:createWithTwoActions(fireWaveAnimate, ffunc)
            fireWave:runAction(fseq)
        end
        
        local function delayFire()
            if self.num ~= -1 and self.fireNum > 0 then
                self:fire(0.04, 0, true)
                self.fireNum = self.fireNum - 1
                if self.monsterFireTime > 0 and self.fireNum <= 0 then
                    self.monsterFireTime = 0
                end
            end
        end
        
        local delay = CCDelayTime:create(0.15 / self.parent.warSpeed)
        local delayFun = CCCallFunc:create(delayFire)
        local arr = CCArray:create()
        arr:addObject(delay)
        arr:addObject(delayFun)
        local seq = CCSequence:create(arr)
        self.container:runAction(seq)
    end
    
    --************ 以上代码是开火动画
    if tankCfg[self.tankId].type == "1" then
        self:showShock()
    end
end

function tank:showShellEffect()
    
    local effectSp = CCSprite:createWithSpriteFrameName("shells1__1.png")
    
    local animArr = CCArray:create()
    
    for kk = 1, 49 do
        local nameStr = "shells1__"..kk..".png"
        local frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(nameStr)
        animArr:addObject(frame)
    end
    local function spCallBack()
        effectSp:stopAllActions()
        effectSp:removeFromParentAndCleanup(true)
    end
    local funcHandler = CCCallFunc:create(spCallBack)
    
    local animation = CCAnimation:createWithSpriteFrames(animArr)
    animation:setDelayPerUnit(0.06 / self.parent.warSpeed)
    local animate = CCAnimate:create(animation)
    local seq = CCSequence:createWithTwoActions(animate, funcHandler)
    effectSp:runAction(seq)
    effectSp:setAnchorPoint(ccp(0.5, 0))
    local addX, addY = self.container:getPosition()
    if self.area == 1 then
        
    else
        addX = addX - 50
        addY = addY - 70
    end
end

function tank:fireForMissile(rate, fireNum, norecord)

    if self.initialData and self.initialData.piaoLeiFlag == true and self.area == 1 then
        do return end
    end

    if norecord == nil then
        self.fireNum = 6
    end
    
    if (self.tankId == 99998 or self.tankId == 99999) and self.fireNum < 1 then
        do
            return
        end
    end
    
    local bulletframeName
    if self.area == 2 then
        bulletframeName = "plane1_1.png"
    else
        bulletframeName = "plane2_1.png"
    end
    
    local m_shellSp = CCSprite:createWithSpriteFrameName(bulletframeName)
    m_shellSp:setAnchorPoint(ccp(0.5, 0.5))
    
    --以下设置子弹
    local shellMVto
    local shellMV
    if self.area == 1 then
        
        local stPosX, stPosY = self.rightTopPos[self.pos].x, self.rightTopPos[self.pos].y
        stPosX = stPosX
        stPosY = stPosY + 15
        
        if self.tankId == 99998 or self.tankId == 99999 then
            stPosX = stPosX + 110
            stPosY = stPosY + 15 -- 55
        end
        
        m_shellSp:setPosition(ccp(stPosX, stPosY))
        -- print("开始飞机: ", self.pos, stPosX,stPosY)
        local bulletAimPos = ccp(0, 0)
        local bulletAng = self.r_tankBulletRotate[self.tankId] --子弹旋转角度
        local midPos = ccp(0, 0)
        midPos.x = stPosX - 77
        midPos.y = stPosY + 45
        if self.tankId == 99998 or self.tankId == 99999 then
            midPos.x = stPosX - 217
            midPos.y = stPosY + 165
        end
        bulletAimPos.y = stPosY + 300
        bulletAimPos.x = stPosX - 500
        
        m_shellSp:setRotation(100)
        if self.parent and self.parent.shellLayer then
            self.parent.shellLayer:addChild(m_shellSp, 30)
            shellMVto = CCMoveTo:create(0.2 / self.parent.warSpeed, midPos)--从船头到船尾
            shellMV = CCMoveTo:create(0.2 / self.parent.warSpeed, bulletAimPos)
        end
    else
        local stPosX, stPosY = self.leftDownPos[self.pos].x, self.leftDownPos[self.pos].y
        stPosX = stPosX
        stPosY = stPosY + 15
        m_shellSp:setPosition(ccp(stPosX, stPosY))
        
        local bulletAimPos = ccp(0, 0)
        local bulletAng = self.l_tankBulletRotate[self.tankId] --子弹旋转角度
        local midPos = ccp(0, 0)
        midPos.x = stPosX + 77
        midPos.y = stPosY - 45
        
        bulletAimPos.y = stPosY - 250
        bulletAimPos.x = stPosX + 550
        m_shellSp:setRotation(80)
        
        if self.parent and self.parent.shellLayer then
            self.parent.shellLayer:addChild(m_shellSp, 30)
            shellMVto = CCMoveTo:create(0.2 / self.parent.warSpeed, midPos)
            shellMV = CCMoveTo:create(0.2 / self.parent.warSpeed, bulletAimPos)
        end
        
    end
    local function moveEnd()
        m_shellSp:removeFromParentAndCleanup(true)
        m_shellSp = nil
    end
    m_shellSp:setScale(0.5)
    local sArr = CCArray:create()
    local ffunc = CCCallFuncN:create(moveEnd)
    sArr:addObject(shellMVto)
    sArr:addObject(shellMV)
    sArr:addObject(ffunc)
    local fseq = CCSequence:create(sArr)
    m_shellSp:runAction(fseq)
end

function tank:showShock()
    local curTankPos = ccp(self.container:getPosition())
    local aimPos
    if self.area == 1 then --右方
        aimPos = ccp(curTankPos.x + 0.5, curTankPos.y + 0.5)
    else
        aimPos = ccp(curTankPos.x - 0.5, curTankPos.y - 0.5)
    end
    self.container:setPosition(aimPos)
end

function tank:setFire(flashInterval, num)
    
    self.fireNum = num
    if self.tankId == 99998 or self.tankId == 99999 then
        self.fireNum2 = num
    end
    self.firePosNum = 0
end
function tank:tick()
    if self.inBattle == false then
        return
    end
    self.tickIndex = self.tickIndex + 1
    if self.needShock == true then
        self.shockIndex = self.shockIndex + 1
        if tankCfg[self.tankId].type == "1" then
            self:showShock()
        end
        if self.shockIndex == 6 then
            self.needShock = false
        end
    end
    local warSpeed = 1
    if self.parent ~= nil and self.parent.warSpeed ~= nil then
        warSpeed = self.parent.warSpeed
    end
    local fireRate = math.floor(25 / warSpeed)
    if tankCfg[self.tankId].type == "8" then
        fireRate = math.floor(8 / warSpeed)
    end
    if self.tickIndex % fireRate == 0 then
        if self.fireNum > 0 then
            self:fire(0.04 / warSpeed, 0, true)
            self.fireNum = self.fireNum - 1
            if (self.tankId == 99998 or self.tankId == 99999) and self.fireNum2 > 0 then
                self.fireNum2 = self.fireNum2 - 1
            end
            if self.monsterFireTime > 0 and self.fireNum <= 0 then
                self.monsterFireTime = 0
            end
        end
    end
    if self.tankId == 99998 or self.tankId == 99999 then
        do
            return
        end
    end
    if self.randMove == false then
        if self.tickIndex % 60 == 0 then
            self.randMove = true
            self.container:stopAllActions()
            if (math.floor(self.tickIndex / 60)) % 3 == 0 then
                self.randMoveDirect = -1
            else
                self.randMoveDirect = 1
            end
            local mvTo
            if self.randPosition.x ~= self.tankPosition.x or self.randPosition.y ~= self.tankPosition.y then --返回原位置
                mvTo = CCMoveTo:create(1 / warSpeed, self.tankPosition)
            else
                local aimPoint = ccp(self.tankPosition.x, self.tankPosition.y + self.randMoveDirect * 5)
                self.randPosition = aimPoint
                mvTo = CCMoveTo:create(1 / warSpeed, aimPoint)
            end
            local function moveEnd()
                if self.container and tolua.cast(self.container, "CCNode") then
                    self.container:stopAllActions()
                    if self.randPosition.x ~= self.tankPosition.x or self.randPosition.y ~= self.tankPosition.y then --返回原位置
                        self.randPosition = self.tankPosition
                        local fmv = CCMoveTo:create(1 / warSpeed, self.tankPosition)
                        local ffunc = CCCallFuncN:create(moveEnd)
                        local fseq = CCSequence:createWithTwoActions(fmv, ffunc)
                        self.container:runAction(fseq)
                    else
                        self.randMove = false
                    end
                end
            end
            local func = CCCallFuncN:create(moveEnd);
            local seq = CCSequence:createWithTwoActions(mvTo, func)
            self.container:runAction(seq)
        end
    end
    
end

--坦克自己掉血
function tank:attackedSelf(data, params)
    local dataTb = Split(data, "-")
    local lifesub = tonumber(dataTb[1])
    local leftn = (dataTb[2] == nil and nil or tonumber(dataTb[2]))
    if leftn ~= nil and lifesub ~= 0 then
        self:changeHp(leftn)
    end

    local isAIHurt = false
    if params and params.isAI == true then
        isAIHurt = true
    end
    if isAIHurt == true and self.parent then
        self.parent:minShieldNum(self.area)
    end
    
    if lifesub > 0 then
        local subLifeLb = GetBMLabel(-lifesub, G_FontSrc, 30)
        subLifeLb:setAnchorPoint(ccp(0.5, 0.5))

        if self.parent then
            self.parent:addSubLife(self.area, ccp(self.container:getPosition()), subLifeLb, false)
        end
    end
    if leftn and leftn <= 0 then --被摧毁
        self.willDie = true
        self.isSpace = true
        PlayEffect(audioCfg.battle_death)
        self:playDieAnim()
    end
    
end

function tank:removeBeAtked10074()
    if (self.tankId == 10074 or self.tankId == 10075 or self.parent:hasSpcSkil(self.area, "h", "a"..self.tankId)) then
        self.isBeAtkLv = nil
        self:animationCtrlByType("h")
        do return end
    end
    if self.container:getChildByTag(100) then
        
        self.isBeAtkLv = nil
        self.container:getChildByTag(100):removeFromParentAndCleanup(true)
    end
    
end

function tank:addBeAtked10074(lv)
    self:animationCtrlByType("H", lv)
    do return end
if self.container:getChildByTag(100) == nil then
        local numHeight = 25
        local newsNumLabel = GetTTFLabel(lv, numHeight)
        newsNumLabel:setTag(10)
        newsNumLabel:setColor(G_ColorBlack)
        local newsIcon = CCSprite:createWithSpriteFrameName("skillIcon10074.png")--t10074Effect.png
        newsIcon:setTag(100)
        newsIcon:setPosition(ccp(110, 60))
        newsIcon:addChild(newsNumLabel, 1)
        newsNumLabel:setPosition(ccp(newsIcon:getContentSize().width / 2 - 2, newsIcon:getContentSize().height / 2 - 15))
        self.container:addChild(newsIcon)
    else
        local sp = self.container:getChildByTag(100)
        local lb = sp:getChildByTag(10)
        lb = tolua.cast(lb, "CCLabelTTF")
        lb:setString(lv)
    end
    
end

function tank:removeBeAtked10094()
    if (self.tankId == 10094 or self.tankId == 10095 or self.parent:hasSpcSkil(self.area, "j", "a"..self.tankId)) then
        self.is10094BeAtkLv = nil
        self:animationCtrlByType("j")
        do return end
    end
end

function tank:addBeAtked10094(lv)
    self:animationCtrlByType("J", lv)
    do return end
end

-- 返回可用的坐标，（按照正常位置拍好的坐标和所有可用坐标的集合）
function tank:getCanUsePosForBoss(aimPos)
    local stPosX, stPosY = aimPos.x, aimPos.y
    local stpos = {nil, nil, nil, nil, nil, nil}
    local stposD = {ccp(stPosX + 125, stPosY - 30), ccp(stPosX + 45, stPosY - 45), ccp(stPosX - 23, stPosY - 5), ccp(stPosX - 80, stPosY + 20), ccp(stPosX - 155, stPosY + 53), ccp(stPosX - 175, stPosY + 133)}
    
    local paotou = {}
    if BossBattleVoApi then
        paotou = BossBattleVoApi:getBossPaotou()
    end
    if self.tankId == 99998 then
        paotou = acNewYearsEveVoApi:getBossPaotou()
    end
    if self.num == -3 then
        paotou = allianceFubenVoApi:getBossPaotou()
    elseif self.num == -100 then
        paotou = greatRouteVoApi:getBossPaotou(self.greatRouteLandId)
    elseif self.isYlbd == true then
        paotou = {1, 1, 1, 1, 1, 1}
    end
    local stPosClone = {}
    local posChangeId = {5, 4, 3, 2, 1, 6}
    for i = 1, 6 do
        if paotou[i] and paotou[i] == 1 then
            local index = posChangeId[i]
            local pos = ccp(stposD[index].x, stposD[index].y)
            table.insert(stPosClone, pos)
            
            local pos2 = ccp(stposD[index].x, stposD[index].y)
            stpos[index] = pos2
        end
    end
    return stpos, stPosClone
end

function tank:findPosForBoss(type, fireShellPos, stpos1, stpos2)
    if stpos1 == nil or stpos2 == nil then
        return nil
    end
    local function toFindRandom(index, tb)
        local index1 -- 最后计算出的位置
        local over = false
        local maxLen = SizeOfTable(tb)
        while over == false do
            local len = SizeOfTable(tb)
            if len > 0 then
                local r = math.random(1, len)-- 护卫舰有2个开炮位置
                local index2 = (index - 1) * maxLen + tb[r]
                -- print("战列舰寻找位置: ", index2)
                table.remove(tb, r)
                if stpos1[index2] ~= nil then
                    index1 = index2
                    -- print("寻找位置成功！")
                    over = true
                end
            else
                over = true
            end
        end
        return index1
    end
    
    local posIndexForBoss
    if fireShellPos ~= nil then
        local function toFindFirst(findIndex)
            local theIndex = toFindRandom(findIndex, {1, 2}) -- 寻找的位置
            if theIndex == nil then
                if findIndex == 1 then
                    theIndex = toFindRandom(2, {1, 2})
                    if theIndex == nil then
                        theIndex = toFindRandom(3, {1, 2})
                    end
                elseif findIndex == 2 then
                    theIndex = toFindRandom(3, {1, 2})
                    if theIndex == nil then
                        theIndex = toFindRandom(1, {1, 2})
                    end
                elseif findIndex == 3 then
                    theIndex = toFindRandom(2, {1, 2})
                    if theIndex == nil then
                        theIndex = toFindRandom(1, {1, 2})
                    end
                end
            end
            return theIndex
        end
        
        if tankCfg[type].type == "1" then
            
            local theIndex = toFindFirst(fireShellPos)-- 从开火位置开始寻找
            
            if theIndex ~= nil then
                posIndexForBoss = theIndex
            else
                local r = math.random(1, SizeOfTable(stpos2))
                local pos = stpos2[r]
                for k, v in pairs(stpos1) do
                    if v and v.x == pos.x and v.y == pos.y then
                        posIndexForBoss = k
                    end
                end
            end
        elseif tankCfg[type].type == "4" then
            local findIndex = fireShellPos -- 从开火位置开始寻找
            local theIndex -- 寻找的位置
            -- 先寻找自己区域内的
            
            theIndex = toFindRandom(fireShellPos, {1, 2, 3})
            if theIndex == nil then
                if fireShellPos == 1 then
                    theIndex = toFindRandom(2, {1, 2, 3})
                elseif fireShellPos == 2 then
                    theIndex = toFindRandom(1, {1, 2, 3})
                end
            end
            
            if theIndex ~= nil then
                posIndexForBoss = theIndex
            else
                local r = math.random(1, SizeOfTable(stpos2))
                local pos = stpos2[r]
                for k, v in pairs(stpos1) do
                    if v and v.x == pos.x and v.y == pos.y then
                        posIndexForBoss = k
                    end
                end
            end
        else
            local r = math.random(1, SizeOfTable(stpos2))
            local pos = stpos2[r]
            for k, v in pairs(stpos1) do
                if v and v.x == pos.x and v.y == pos.y then
                    posIndexForBoss = k
                end
            end
        end
    else
        local r = math.random(1, SizeOfTable(stpos2))
        local pos = stpos2[r]
        for k, v in pairs(stpos1) do
            if v and v.x == pos.x and v.y == pos.y then
                posIndexForBoss = k
            end
        end
    end
    return posIndexForBoss
end

function tank:checkAi()
    local parent = self.parent
    local thisTank = self.area == 1 and parent.allT1 or parent.allT2
    local thatTank = self.area == 1 and parent.allT2 or parent.allT1
    
    local isAllDie1 = true
    for k, v in pairs(thisTank) do
        if v and (v.willDie == false and v.isSpace == false) then
            isAllDie1 = false
        end
    end
    
    local isAllDie2 = true
    for k, v in pairs(thatTank) do
        if v and (v.willDie == false and v.isSpace == false) then
            isAllDie2 = false
        end
    end
    
    local isAllDie = isAllDie1 or isAllDie2
    local aiTank = nil
    if parent and parent.aiTb and parent.aiTb[self.area] then
        local thisAiTb = self.area == 1 and parent.allAI1 or parent.allAI2
        if thisAiTb[self.pos] then
            aiTank = thisAiTb[self.pos]
        end
    end
    
    G_log("全灭了么", isAllDie)
    
    if isAllDie == false and aiTank and aiTank.isShow == false then
        G_log("播放AI出现动画，并释放技能效果", self.pos, aiTank.pos, self.leftNum, self.willDie)
        self.container:setVisible(false)
        aiTank:showAiTankAnimation()
        -- print(self.parent.waitForAiTime, "waitForAiTime")
        self.parent.waitForAiTime = self.parent.waitForAiTime < 3 and self.parent.waitForAiTime + 3 or 0
        return true
    end
    return false
end

function tank:getLeftNum()
    return tonumber(self.tankNumLb:getString()) or 0
end

--坦克被攻击 delay:延时时长 type:坦克编号 life:扣除血量 data:被攻击的数据 data数据格式 23-4 或 23  kzhz:空中轰炸  beAttackerData:被攻击者的技能效果

--forBossFlag打世界boss打在空地上  isFushe:"@1"技能标识  isPaoTa:"@2"海域争夺战炮塔攻击 isPiaoLei:"@3"海域争霸漂雷爆炸
function tank:beAttacked(delay, type, life, data, kzhz, beAttackerData, isG, posIndex, firetankPos, fireShellPos, forBossFlag, beAttackedPos, isFushe, isPaoTa, isHideBullet, params)
    G_log("被攻击了")
    G_log("self.num, self.isSpace, self.area, self.pos", self.num, self.isSpace, self.area, self.pos)
    -- print("被攻击了...", data, beAttackerData, type, posIndex, firetankPos)
    -- G_dayin(beAttackerData)
    
    if data==nil then
        do return end
    end

    local esSkill_s5 = params and params.esSkill_s5
    local isZzft = false -- 是不是来自战争飞艇的攻击
    local effectEndCallback
    local isFanshang
    local isPiaoLei
    local isMecha -- 机甲攻击
    local isYlbdAtk -- 银龙部队攻击
    local is4thBossAtk
    local fireTank
    if params then
        if params.isZzft then
            isZzft = params.isZzft
        end
        if params.effectEndCallback then
            effectEndCallback = params.effectEndCallback
        end
        if params.isFanshang then
            isFanshang = params.isFanshang
        end
        if params.isPiaoLei then
            isPiaoLei = params.isPiaoLei
        end
        if params.isMecha then
            isMecha = params.isMecha
        end
        if params.isYlbdAtk then
            isYlbdAtk = params.isYlbdAtk
        end
        if params.is4thBossAtk then
            is4thBossAtk = params.is4thBossAtk
        end
        if params.fireTank then
            fireTank = params.fireTank
        end
    end

    -- print("beAttacked 111 esSkill_s5",esSkill_s5)
    G_log("被攻击了")
    G_log("self.num, self.isSpace, self.area, self.pos", self.num, self.isSpace, self.area, self.pos)
    local posIndexForBoss = nil
    --G_dayin(data)
    local tType = type
    type = GetTidByTankOrder(tType)
    local tankType = tankCfg[type] and tonumber(tankCfg[type].type) or 8
    local t_bulletCfg = self.tankBulletCfg[tankType]--self.tankBulletCfg[tType]
    if isG then
        
    end
    
    local parent = self.parent
    local isHasAi = false
    local isShowAi = false
    local curAi = nil
    if parent and parent.aiTb and parent.aiTb[self.area] then
        aiTankShowSpTb = self.area == 1 and parent.allAI1 or parent.allAI2
        if aiTankShowSpTb[self.pos] then
            isHasAi = true
            curAi = aiTankShowSpTb[self.pos]
            if aiTankShowSpTb[self.pos].isShow then
                isShowAi = true
            end
        end
    end
    G_log("这个位置有AI部队么", isHasAi)
    G_log("这个位置显示了AI部队么", isShowAi)
    
    local bulletframeName
    if self.area == 2 then
        if kzhz ~= nil then
            bulletframeName = "plane2_1.png"
        else
            bulletframeName = t_bulletCfg[1]
        end
    else
        if kzhz ~= nil then
            bulletframeName = "plane1_1.png"
        else
            if t_bulletCfg[2] == nil then
                bulletframeName = t_bulletCfg[1]
            else
                bulletframeName = t_bulletCfg[2]
            end
        end
    end

    if isZzft == true then
        bulletframeName = "airShip_paodan.png"
    end
    local dataTb = Split(data, "-")

    local leftn
    local missFlag
    if dataTb[2] and string.find(dataTb[2], "&") ~= nil then -- 判断闪避的一个数据格式 "-1&剩余船数量"
        local strArr = Split(dataTb[2], "&")
        if strArr[1] == "1" then
            missFlag = true
            leftn = tonumber(strArr[2])
        end
    else
        leftn = (dataTb[2] == nil and nil or tonumber(dataTb[2]))
    end

    local lifesub = tonumber(dataTb[1])
    G_log("战斗数据", data)
    local isCrit = false
    if dataTb[3] and tonumber(dataTb[3]) == 1 then
        isCrit = true
    end
    
    local ismiss = false
    if lifesub == 0 then
        if leftn == nil or leftn == 0 or missFlag == true then
            ismiss = true
            if missFlag == true then
            else
                leftn = nil
            end
        end
    end
    if ismiss == false and leftn == 0 then
        self.willDie = true
    end
    local shellNum = 1
    if kzhz == nil and tankCfg[type].type == "1" then
        shellNum = 3
    end

    if isFanshang == true then
        shellNum = 1
    end

    if ismiss==false and self.asSkillInfo and self.asSkillInfo["s9"] and self.asSkillInfo["s9"].imprintNum then
        self.asSkillInfo["s9"].imprintNum = self.asSkillInfo["s9"].imprintNum - 1
    end
    
    -- print(".....leftn,willDie", leftn, self.willDie)
    for i = 1, shellNum do
        local beShellSp = CCSprite:createWithSpriteFrameName(bulletframeName)
        if isFushe and isFushe == true then
            delay = 0
            beShellSp:setOpacity(0)
        end
        if isPaoTa and isPaoTa == true then
            delay = 0
            beShellSp:setOpacity(0)
        end
        if isPiaoLei and isPiaoLei == true then
            delay = 0
            beShellSp:setOpacity(0)
        end
        if isMecha and isMecha == true then
            delay = 0
            beShellSp:setOpacity(0)
        end
        if isHideBullet == true then
            beShellSp:setOpacity(0)
        end
        if isFanshang == true then
            delay = 1
            beShellSp:setOpacity(0)
        end
        if isYlbdAtk == true or is4thBossAtk == true then
            delay = 0
            beShellSp:setOpacity(0)
        end
        beShellSp:setAnchorPoint(ccp(0.5, 0.5))
        local particleS
        
        if tankCfg[type] and tankCfg[type].type == "2" then
            beShellSp:setScale(0.5)
            particleS = CCParticleSystemQuad:create("boatImage/Wave.plist")
            particleS:setScale(1)
            particleS:setPositionType(kCCPositionTypeFree)
            particleS:setAnchorPoint(ccp(0, 0.5))
        end
        
        local aimPos
        local planAimPos = ccp(0, 0)
        local bulletStartPos = ccp(0, 0)
        local posMoveTb = {{27, -60}, {-57, -48}, {-104, 4}, {104, 11}, {22, 29}, {-48, 57}, {40, -60}}
        local selectIndex = math.random(1, SizeOfTable(posMoveTb))
        local xPL, yPL = posMoveTb[selectIndex][1], posMoveTb[selectIndex][2]
        if self.area == 1 then --右上角的坦克ss
            aimPos = self.rightTopPos[self.pos]
            if self.tankId == 99997 or self.tankId == 99998 or self.tankId == 99999 then
                if ismiss == true or forBossFlag == true then
                    local stPosX, stPosY = aimPos.x, aimPos.y
                    local stpos = {ccp(stPosX + 90, stPosY - 180), ccp(stPosX + 100, stPosY + 75), ccp(stPosX - 80, stPosY - 85), ccp(stPosX, stPosY + 123), ccp(stPosX - 230, stPosY - 13), ccp(stPosX - 100, stPosY + 163)}
                    if beAttackedPos ~= nil then
                        local posChangeId = {5, 4, 3, 2, 1, 6}
                        posIndexForBoss = posChangeId[beAttackedPos]
                        -- print("posIndexForBoss for 战列舰：", posIndexForBoss)
                        aimPos = stpos[posIndexForBoss]
                    else
                        if posIndexForBoss == nil then
                            if fireShellPos ~= nil then
                                local pos = nil
                                if tankCfg[type].type == "8" then
                                    pos = fireShellPos
                                else
                                    local r = math.random(1, SizeOfTable(stpos))
                                    pos = r
                                end
                                aimPos = stpos[pos]
                            else
                                local r = math.random(1, SizeOfTable(stpos))
                                aimPos = stpos[r]
                            end
                        else
                            aimPos = stpos[posIndexForBoss]
                        end
                    end
                else
                    local stpos, stPosClone = self:getCanUsePosForBoss(aimPos)
                    if tankCfg[type].type == "8" then
                        local stPosX, stPosY = aimPos.x, aimPos.y
                        local stposfor8 = {ccp(stPosX + 125, stPosY - 30), ccp(stPosX + 45, stPosY - 45), ccp(stPosX - 23, stPosY - 5), ccp(stPosX - 80, stPosY + 20), ccp(stPosX - 155, stPosY + 53), ccp(stPosX - 175, stPosY + 133)}
                        local posChangeId = {5, 4, 3, 2, 1, 6}
                        aimPos = stposfor8[posChangeId[fireShellPos]]
                    else
                        if posIndexForBoss == nil then
                            if beAttackedPos ~= nil then
                                local posChangeId = {5, 4, 3, 2, 1, 6}
                                posIndexForBoss = posChangeId[beAttackedPos]
                                -- print("posIndexForBoss for 战列舰：", posIndexForBoss)
                            else
                                posIndexForBoss = self:findPosForBoss(type, fireShellPos, stpos, stPosClone)
                            end
                        end
                        aimPos = stpos[posIndexForBoss]
                    end
                    if self.isYlbd == true then
                        aimPos=ccp(self.rightTopPos[self.pos].x-160, self.rightTopPos[self.pos].y-80)
                    end
                end
                if aimPos == nil then
                    -- print("~~~~~~~~~~~~~没有计算出坐标，报错了啦~~~~~~~~~~~~~~")
                    aimPos = self.rightTopPos[2]
                end
                if tankCfg[type].type == "8" then
                    local xr = math.floor(40 * math.random())
                    local yr = math.floor(40 * math.random())
                    
                    local r = math.random(1, 2)
                    if r > 1 then
                        aimPos = ccp(aimPos.x + xr, aimPos.y - yr)
                    else
                        aimPos = ccp(aimPos.x - xr, aimPos.y + yr)
                    end
                end
            elseif ismiss == true then --需要打偏
                aimPos = ccp(aimPos.x + xPL, aimPos.y + yPL)
            end
            
            if kzhz ~= nil then
                bulletStartPos.y = aimPos.y - 1000
                bulletStartPos.x = aimPos.x - 600
                
                planAimPos.y = aimPos.y + 500
                planAimPos.x = aimPos.x + 300
            elseif isZzft == true then
                bulletStartPos = self.airShipAttackStartPos[1]
                local rotation = self:getShellRotation(bulletStartPos, aimPos)
                beShellSp:setRotation(rotation)
            elseif isFanshang == true then
                local stPosX, stPosY = self.leftDownPos[firetankPos].x, self.leftDownPos[firetankPos].y
                local rotation
                rotation = self:getShellRotation(self.leftDownPos[firetankPos], aimPos)
                beShellSp:setRotation(rotation)
                
                bulletStartPos.x = stPosX
                bulletStartPos.y = stPosY
            else
                local stPosX, stPosY = self.leftDownPos[firetankPos].x, self.leftDownPos[firetankPos].y
                if tankCfg[type].type ~= "4" then
                    local rotation
                    rotation = self:getShellRotation(self.leftDownPos[firetankPos], aimPos)
                    beShellSp:setRotation(rotation)
                end
                if tankCfg[type].type ~= "2" and isHideBullet == nil then
                    if tankCfg[type].type == "1" or tankCfg[type].type == "4" then
                        stPosX = stPosX + self.leftDownShellStartPos[type][fireShellPos].x
                        stPosY = stPosY + self.leftDownShellStartPos[type][fireShellPos].y
                    else
                        stPosX = stPosX + self.leftDownShellStartPos[type].x
                        stPosY = stPosY + self.leftDownShellStartPos[type].y
                    end
                    
                end
                
                bulletStartPos.x = stPosX
                bulletStartPos.y = stPosY
                
            end
            beShellSp:setPosition(bulletStartPos)
            if particleS then
                particleS:setPosition(bulletStartPos.x, bulletStartPos.y)
            end
        else
            aimPos = self.leftDownPos[self.pos]
            if ismiss == true then --需要打偏
                aimPos = ccp(aimPos.x + xPL, aimPos.y + yPL)
            end
            
            if kzhz ~= nil then
                bulletStartPos.y = aimPos.y + 1000
                bulletStartPos.x = aimPos.x + 600
                
                planAimPos.y = aimPos.y - 500
                planAimPos.x = aimPos.x - 300
            elseif isZzft == true then
                bulletStartPos = self.airShipAttackStartPos[2]
                local rotation = self:getShellRotation(bulletStartPos, aimPos)
                beShellSp:setRotation(rotation)
            elseif isFanshang == true then
                local stPosX, stPosY = self.rightTopPos[firetankPos].x, self.rightTopPos[firetankPos].y
                local rotation
                rotation = self:getShellRotation(self.rightTopPos[firetankPos], aimPos)
                beShellSp:setRotation(rotation)
                
                bulletStartPos.x = stPosX
                bulletStartPos.y = stPosY
            else
                local stPosX, stPosY = self.rightTopPos[firetankPos].x, self.rightTopPos[firetankPos].y
                if tankCfg[type].type ~= "4" then
                    local rotation
                    rotation = self:getShellRotation(self.rightTopPos[firetankPos], aimPos)
                    beShellSp:setRotation(rotation)
                end
                if tankCfg[type].type ~= "2" and isHideBullet == nil then
                    if tankCfg[type].type == "1" or tankCfg[type].type == "4" or tankCfg[type].sid == "99998" or tankCfg[type].sid == "99999" or tankCfg[type].sid == "99997" then
                        stPosX = stPosX + self.rightTopShellStartPos[type][fireShellPos].x
                        stPosY = stPosY + self.rightTopShellStartPos[type][fireShellPos].y
                    else
                        stPosX = stPosX + self.rightTopShellStartPos[type].x
                        stPosY = stPosY + self.rightTopShellStartPos[type].y
                    end
                end   
                if self.initialData.data.islandType == G_landType_YbtzMonster then
                    stPosX = stPosX - 40
                    stPosY = stPosY - 10
                end             
                bulletStartPos.x = stPosX
                bulletStartPos.y = stPosY
            end
            beShellSp:setPosition(bulletStartPos)
            if particleS then
                particleS:setPosition(bulletStartPos.x, bulletStartPos.y)
            end
        end

        -- 掉血动画
        local function playLoseBloodAction()
            -- print("aaaaaaaaaa......", self.asSkillInfo and self.asSkillInfo["s9"] and self.asSkillInfo["s9"].imprintNum)

-- print("掉血完成....", string.find(data, "FB"), data, fireTank)
            if fireTank and string.find(data, "FB") ~= nil then
                if fireTank:getLeftNum()>0 then
                    local attDataStr = Split(data, "FB_")[2]
                    local attDataTb = Split(attDataStr, "_")
                    -- print("反弹拉拉..", fireTank:getLeftNum(), attDataStr)
                    -- G_dayin(attDataTb)
                    fireTank:beAttacked(0.1, fireTank.tid, attDataTb[1], attDataTb[1].."-"..attDataTb[2], true, nil, nil, nil, nil, fireTank.pos, nil, nil, nil, nil, nil, {})
                end
            end
            if string.find(data, "FZ") ~= nil then
                local dataStr = Split(data, "FZ_")[2]
                local dataTb = Split(dataStr, "_")

                local allTb = self.parent["allT"..self.area]
                if allTb then
                    local tank = allTb[tonumber(dataTb[1])]
                    if tank then
                        tank:animationCtrlByType("MK"..dataTb[2])
                    end
                end
            end

            if self.asSkillInfo and self.asSkillInfo["s9"] and self.asSkillInfo["s9"].imprintNum~=nil then
                if self.asSkillInfo["s9"].imprintNum < 1 and self.asSkillSpTagCfg and self.asSkillSpTagCfg["s9"] then
                    local tagValue = self.asSkillSpTagCfg["s9"]
                    local effChild = self.container:getChildByTag(tagValue)
                    if effChild and tolua.cast(effChild, "CCSprite") then
                        effChild:removeFromParentAndCleanup(true)
                        effChild = nil
                    end
                end
            end
            
            if ismiss == true then
                self.subLifeLb = CCSprite:createWithSpriteFrameName("MISS.png")
                local scaleTo1 = CCScaleTo:create(0.3 / self.parent.warSpeed, 1)
                local scaleTo2 = CCScaleTo:create(1 / self.parent.warSpeed, 0.8)
                local acArr = CCArray:create()
                acArr:addObject(scaleTo1)
                acArr:addObject(scaleTo2)
                local seq = CCSequence:create(acArr)
                self.subLifeLb:runAction(seq)
            else
                
                if isCrit == true then
                    self.subLifeLb = GetBMLabel(-lifesub, G_FontSrcDouble, 30)
                else
                    self.subLifeLb = GetBMLabel(-lifesub, G_FontSrc, 30)
                end
                if self.subLifeLb and lifesub == 0 then
                    self.subLifeLb:setVisible(false)
                end
                if self.tankId == 99999 then
                    if self.num == -3 and allianceFubenVoApi then
                        allianceFubenVoApi:setBossOldHp(lifesub)
                        self:addDestoryBossTank()
                    elseif self.num == -100 and greatRouteVoApi then
                        greatRouteVoApi:setBossOldHp(self.greatRouteLandId, lifesub)
                    elseif self.isYlbd == true then
                        paotou = {1, 1, 1, 1, 1, 1}
                    elseif BossBattleVoApi then
                        BossBattleVoApi:setBossOldHp(lifesub)
                        self:addDestoryBossTank()
                    end
                end
                self.sprite:setColor(G_ColorRed)
                if self.tankId == 99998 or self.tankId == 99999 then
                    self:setDestroyColor(true)
                end
                local function colorBack(...)
                    self.sprite:setColor(G_ColorWhite)
                    if self.tankId == 99998 or self.tankId == 99999 then
                        self:setDestroyColor(false)
                    end
                end
                local delay = CCDelayTime:create(0.4 / self.parent.warSpeed)
                local func = CCCallFunc:create(colorBack)
                local aArr = CCArray:create()
                aArr:addObject(delay)
                aArr:addObject(func)
                local cfseq = CCSequence:create(aArr)
                self.sprite:runAction(cfseq)
                
                local p = 5
                if self.tankId == 99998 or self.tankId == 99999 then
                    p = 2
                end
                local posx, posy = self.container:getPosition()
                local moveto1 = CCMoveTo:create(0.03 / self.parent.warSpeed, ccp(posx - p, posy))
                local moveto2 = CCMoveTo:create(0.05 / self.parent.warSpeed, ccp(posx + p, posy))
                local moveback = CCMoveTo:create(0.03 / self.parent.warSpeed, ccp(posx, posy))
                local moveArr = CCArray:create()
                moveArr:addObject(moveto1)
                moveArr:addObject(moveto2)
                moveArr:addObject(moveback)
                local moveSeq = CCSequence:create(moveArr)
                self.container:runAction(moveSeq)
            end
            
            self.subLifeLb:setAnchorPoint(ccp(0.5, 0.5))
            local bj = (tonumber(dataTb[3]) == 1)
            if beAttackerData ~= nil then
                for eindex = 1, #beAttackerData do
                    if beAttackerData[eindex]=="EW" and i<shellNum then
                        -- 飞机攻击一次飞3次掉血？？？
                    else
                        self:animationCtrlByType(beAttackerData[eindex])
                    end
                end
            end
            
            if self.parent then
                if self.tankId == 99998 or self.tankId == 99999 then
                    self.parent:addSubLife(self.area, aimPos, self.subLifeLb, bj)
                else
                    self.parent:addSubLife(self.area, ccp(self.container:getPosition()), self.subLifeLb, bj)
                end
            end
        end
        
        local function moveEnd()
            if ismiss == false and (self.tankId == 10074 or self.tankId == 10075 or self.parent:hasSpcSkil(self.area, "h", "a"..self.tankId)) then
                if self.isBeAtkLv == nil then
                    self.isBeAtkLv = 0
                end
                if isCrit == true then
                    self.isBeAtkLv = self.isBeAtkLv + 2
                else
                    self.isBeAtkLv = self.isBeAtkLv + 1
                end
                self:addBeAtked10074(self.isBeAtkLv)
            end
            if ismiss == false and (self.tankId == 10094 or self.tankId == 10095 or self.parent:hasSpcSkil(self.area, "j", "a"..self.tankId)) then
                if self.is10094BeAtkLv == nil then
                    self.is10094BeAtkLv = 0
                end
                if isCrit == true then--暴击+1层
                    self.is10094BeAtkLv = self.is10094BeAtkLv + 2
                else
                    self.is10094BeAtkLv = self.is10094BeAtkLv + 1
                end
                self:addBeAtked10094(self.is10094BeAtkLv)
            end
            
            if G_isNull(beShellSp) == false then
                beShellSp:stopAllActions()
                beShellSp:removeFromParentAndCleanup(true)
                beShellSp = nil
            end
            
            if self.isSpace == false then
                if leftn ~= nil then
                    self:changeHp(leftn)
                end
            end
            if self.isSpace == false then
                if leftn and leftn <= 0 then --被摧毁
                    PlayEffect(audioCfg.battle_death)
                    self:playDieAnim()
                else
                    
                    local effectPath
                    if ismiss == true then
                        effectPath = audioCfg.miss
                    else
                        effectPath = audioCfg.tankHit
                    end
                    PlayEffect(effectPath)
                    
                end
            else
                local effectPath
                if ismiss == true then
                    effectPath = audioCfg.miss
                else
                    effectPath = audioCfg.tankHit
                end
                
                PlayEffect(effectPath)
            end
            
            if self.isSpace == false and forBossFlag ~= true then
                --播放扣除血量动画
                playLoseBloodAction()

                --播放克制动画
                local atkTid = GetTidByTankOrder(tType)
                local atkType = nil
                if tankCfg[atkTid] then
                    atkType = tonumber(tankCfg[atkTid].type)
                elseif atkTid == 99997 then
                    atkType = 8
                end
                local defTid = GetTidByTankOrder(self.tid)
                local defType = tonumber(tankCfg[defTid].type)
                if tankCfg[atkTid] and tankCfg[atkTid].buffType ~= nil then
                    atkType = tonumber(tankCfg[atkTid].buffType)
                end
                if tankCfg[defTid].buffType ~= nil then
                    defType = tonumber(tankCfg[defTid].buffType)
                end
                local relativeNum = relativeCfg.attack[atkType][defType]
                if relativeNum > 0 then
                    if self.parent then
                        if self.tankId == 99998 or self.tankId == 99999 then
                            self.parent:addRestraintAni(2, aimPos, relativeNum)
                        else
                            self.parent:addRestraintAni(2, ccp(self.container:getPosition()), relativeNum)
                        end
                    end
                elseif relativeNum < 0 then
                    if self.parent then
                        if self.tankId == 99998 or self.tankId == 99999 then
                            self.parent:addRestraintAni(1, aimPos, relativeNum)
                        else
                            self.parent:addRestraintAni(1, ccp(self.container:getPosition()), relativeNum)
                        end
                    end
                end
                
            else
                --飞机打在空地上也要有水花
                if tankCfg[type] and tankCfg[type].type == "8" and isShowAi == false then
                    PlayEffect(audioCfg.miss)
                    
                    local spcSp = CCSprite:createWithSpriteFrameName("newMiss_1.png")
                    local spcArr = CCArray:create()
                    
                    for kk = 1, 23 do
                        local nameStr = "newMiss_"..kk..".png"
                        local frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(nameStr)
                        spcArr:addObject(frame)
                    end
                    local animation = CCAnimation:createWithSpriteFrames(spcArr)
                    animation:setDelayPerUnit(0.08 / self.parent.warSpeed)
                    local animate = CCAnimate:create(animation)
                    spcSp:setAnchorPoint(ccp(0.5, 0.5))
                    spcSp:setScale(0.8)
                    spcSp:runAction(animate)
                    
                    if self.parent then
                        if self.tankId == 99998 or self.tankId == 99999 then
                            self.parent:addDig(self.area, aimPos, spcSp)
                        else
                            self.parent:addDig(self.area, ccp(self.container:getPositionX() + xPL, self.container:getPositionY() + yPL), spcSp)
                        end
                    end
                    
                    local function subMvEnd()
                        spcSp:removeFromParentAndCleanup(true)
                        spcSp = nil
                    end
                    local subfunc = CCCallFuncN:create(subMvEnd);
                    local subseq = CCSequence:createWithTwoActions(CCDelayTime:create(2 / self.parent.warSpeed), subfunc)
                    spcSp:runAction(subseq)
                end
            end
            if leftn == 0 then
                self.isSpace = true
            end
            --播放命中动画
            if leftn == 0 or self.isSpace == true or forBossFlag == true or isMecha == true then
            else
                local beAtEffect = tankCfg[type] and tonumber(tankCfg[type].type) or 8 --self.beAttackedEffect[type]
                local mzFrameName
                if ismiss == true then
                    mzFrameName = "newMiss_1.png"
                elseif isZzft == true then
                    mzFrameName = "airShipAttack_baozha_1.png"
                else
                    if beAtEffect == 2 then
                        mzFrameName = "newHitShip2_"..self.area.."_1.png" --命中动画
                    elseif beAtEffect == 4 and (self.tankId == 99998 or self.tankId == 99999) then
                        mzFrameName = "newHitShip1_1.png" --命中动画
                    else
                        mzFrameName = "newHitShip"..beAtEffect.."_1.png" --命中动画
                    end
                end
                local mzSp = CCSprite:createWithSpriteFrameName(mzFrameName)
                if ismiss == false then
                    mzSp:setScale(self.beAttackedEffectScale[beAtEffect])
                elseif beAtEffect == 1 or beAtEffect == 4 then
                    mzSp:setScale(0.8)
                end
                local mzArr = CCArray:create()
                
                if ismiss == true then
                    for kk = 1, 23 do
                        local nameStr = "newMiss_"..kk..".png"
                        local frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(nameStr)
                        mzArr:addObject(frame)
                    end
                elseif isZzft == true then
                    for kk = 1, 25 do
                        local nameStr = "airShipAttack_baozha_"..kk..".png"
                        local frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(nameStr)
                        mzArr:addObject(frame)
                    end
                else
                    for kk = 1, self.beAttackedEffectFrameCount[beAtEffect] do
                        local nameStr
                        if beAtEffect == 2 then
                            nameStr = "newHitShip2_"..self.area.."_"..kk..".png"
                        elseif beAtEffect == 4 and (self.tankId == 99998 or self.tankId == 99999) then
                            nameStr = "newHitShip1_"..kk..".png"
                        else
                            nameStr = "newHitShip"..beAtEffect.."_"..kk..".png"
                        end
                        local frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(nameStr)
                        mzArr:addObject(frame)
                    end
                end

                local mzEffSpeed = 0.08
                if isZzft == true then
                    mzEffSpeed = 0.04
                end

                local animation = CCAnimation:createWithSpriteFrames(mzArr)
                animation:setDelayPerUnit(mzEffSpeed / self.parent.warSpeed)
                local animate = CCAnimate:create(animation)
                if self.tankId == 99998 or self.tankId == 99999 then
                    if self.parent then
                        mzSp:setPosition(aimPos)
                        self.parent.bombLayer:addChild(mzSp, 5)
                    end
                else
                    if ismiss == true then
                        mzSp:setPosition(aimPos.x, aimPos.y)
                        self.parent.bombLayer:addChild(mzSp, 5)
                    else
                        if beAtEffect == 2 then
                            if self.area == 1 then
                                mzSp:setPosition(aimPos.x - 10, aimPos.y - 10)
                            else
                                mzSp:setPosition(aimPos.x + 20, aimPos.y + 20)
                            end
                        elseif beAtEffect == 8 then
                            mzSp:setPosition(aimPos.x - 5, aimPos.y)
                        else
                            mzSp:setPosition(aimPos.x - 5, aimPos.y + 5)
                        end
                        self.parent.bombLayer:addChild(mzSp, 5)
                    end
                end
                local function mzEnd()
                    mzSp:stopAllActions()
                    mzSp:removeFromParentAndCleanup(true)
                    mzSp = nil
                end
                local mzfunc = CCCallFuncN:create(mzEnd);
                local seq = CCSequence:createWithTwoActions(animate, mzfunc)
                mzSp:runAction(seq)
                
                if beAtEffect == 8 and ismiss == false then
                    local waterTraceSp = CCSprite:createWithSpriteFrameName("newHitWater_1.png")
                    
                    local waterArr = CCArray:create()
                    
                    for i = 1, 21 do
                        local nameStr = "newHitWater_"..i..".png"
                        local frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(nameStr)
                        waterArr:addObject(frame)
                    end
                    local animation = CCAnimation:createWithSpriteFrames(waterArr)
                    animation:setDelayPerUnit(0.08 / self.parent.warSpeed)
                    local animate = CCAnimate:create(animation)
                    if self.parent and self.parent.traceLayer then
                        waterTraceSp:setPosition(aimPos)
                        self.parent.traceLayer:addChild(waterTraceSp)
                    end
                    local function mzEnd()
                        waterTraceSp:stopAllActions()
                        waterTraceSp:removeFromParentAndCleanup(true)
                        waterTraceSp = nil
                    end
                    local mzfunc = CCCallFuncN:create(mzEnd);
                    local seq = CCSequence:createWithTwoActions(animate, mzfunc)
                    waterTraceSp:runAction(seq)
                elseif beAtEffect == 2 and ismiss == false then
                    local waterTraceSp = CCSprite:createWithSpriteFrameName("newhitWave2_"..self.area.."_1.png")
                    local waterArr = CCArray:create()
                    for i = 1, 17 do
                        local nameStr = "newhitWave2_"..self.area.."_"..i..".png"
                        local frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(nameStr)
                        waterArr:addObject(frame)
                    end
                    local animation = CCAnimation:createWithSpriteFrames(waterArr)
                    animation:setDelayPerUnit(0.08 / self.parent.warSpeed)
                    local animate = CCAnimate:create(animation)
                    
                    local waterSpX, waterSpY
                    if self.area == 1 then
                        waterSpX = aimPos.x - 10
                        waterSpY = aimPos.y - 10
                    else
                        waterSpX = aimPos.x + 20
                        waterSpY = aimPos.y + 20
                    end
                    
                    if self.parent and self.parent.traceLayer then
                        waterTraceSp:setPosition(waterSpX, waterSpY)
                        self.parent.traceLayer:addChild(waterTraceSp)
                    end
                    local function mzEnd()
                        waterTraceSp:stopAllActions()
                        waterTraceSp:removeFromParentAndCleanup(true)
                        waterTraceSp = nil
                    end
                    local mzfunc = CCCallFuncN:create(mzEnd);
                    local seq = CCSequence:createWithTwoActions(animate, mzfunc)
                    waterTraceSp:runAction(seq)
                end
            end

            if effectEndCallback then
                effectEndCallback()
            end
            if self.parent and esSkill_s5 ~= true and (isZzft == true) and self.parent.airShipS7 then
                -- local isLeft = true
                -- local shieldNumTb
                -- if self.area == 1 then
                --     isLeft = false
                --     shieldNumTb = {self.parent.airShipS7[1], self.parent.airShipS7[2]-1}
                -- else
                --     shieldNumTb = {self.parent.airShipS7[1]-1, self.parent.airShipS7[2]}
                -- end
                -- for k, v in pairs(shieldNumTb) do
                --     self.parent.airShipS7[k] = v
                -- end
                -- self.parent:addWholeSkillEff(isLeft, {sid="s7",shieldNum=shieldNumTb})

                self.parent:minShieldNum(self.area)
            end
        end
        
        local function shellEnd(...)
            G_log("射击结束")
            if tankCfg[type] and tankCfg[type].type == "4" then
            else
                beShellSp:stopAllActions()
                beShellSp:removeFromParentAndCleanup(true)
                beShellSp = nil
            end
            if effectEndCallback then
                effectEndCallback()
            end
        end
        
        local parentLayer
        if kzhz == true then
            if self.parent and self.parent.bombLayer then
                parentLayer = self.parent.bombLayer
            end
        else
            if tankCfg[type] and tankCfg[type].type == "2" then
                if self.parent and self.parent.bulletLayer then
                    parentLayer = self.parent.bulletLayer
                end
            else
                if self.parent and self.parent.shellLayer then
                    parentLayer = self.parent.shellLayer
                end
            end
        end
        
        parentLayer:addChild(beShellSp, 10)
        beShellSp:setVisible(false)
        if particleS then
            parentLayer:addChild(particleS, 5)
            particleS:setVisible(false)
        end
        
        if esSkill_s5==true then 
            if self.isSpace == false and forBossFlag ~= true then
                if leftn == 0 then -- 如果船剩余数为0，说明不是分担伤害，而是军装的技能，可以致死，不显示弹道动画，直接掉血死亡
                    moveEnd()
                else
                    if self.isSpace == false then
                        if ismiss == false and leftn then
                            self:changeHp(leftn)
                        end
                    end
                    --播放扣除血量动画
                    playLoseBloodAction()
                end
            end
        elseif isFanshang == true then -- 飞艇的荆棘甲板天赋技能的反伤效果
            local function loseBlood()
                self:changeHp(leftn)
                --播放扣除血量动画
                playLoseBloodAction()

                if effectEndCallback then
                    effectEndCallback()
                end
            end
            local fanshangDelay = CCDelayTime:create(2/self.parent.warSpeed)
            local func = CCCallFuncN:create(loseBlood)
            local aArr = CCArray:create()
            aArr:addObject(fanshangDelay)
            aArr:addObject(func)
            local fanshangSeq = CCSequence:create(aArr)
            beShellSp:runAction(fanshangSeq)
        elseif isHideBullet == true then
            moveEnd()
        else
            local function addbeShellSp()
                beShellSp:setVisible(true)
                if particleS then
                    particleS:setVisible(true)
                end
                local shellMV
                local ffunc
                local long = ((math.abs(aimPos.y - bulletStartPos.y)) ^ 2 + (math.abs(aimPos.x - bulletStartPos.x)) ^ 2) ^ (1 / 2)
                local movetime = 0.3
                if tankCfg[type].type == "2" then
                    movetime = 1--0.4*(long/250)
                end
                if i == shellNum then
                    ffunc = CCCallFuncN:create(moveEnd)
                    if kzhz == true then
                        local arr = CCArray:create()
                        for kk = 1, 12 do
                            local nameStr = "plane"..self.area.."_"..kk..".png"
                            local frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(nameStr)
                            arr:addObject(frame)
                        end
                        
                        local animation = CCAnimation:createWithSpriteFrames(arr)
                        animation:setDelayPerUnit(0.16 / self.parent.warSpeed)
                        local animate = CCAnimate:create(animation)
                        beShellSp:setRotation(-7)
                        
                        local moveTo = CCMoveTo:create((kzhz == nil and movetime or 1.8) / self.parent.warSpeed, kzhz == nil and aimPos or planAimPos)
                        local spawn = CCSpawn:createWithTwoActions(moveTo, animate)
                        beShellSp:runAction(spawn)

                        local shellMVTime = (1.2 + 0.1 * fireShellPos) / self.parent.warSpeed
                        if isMecha == true then
                            shellMVTime = (0.2 + 0.05 * fireShellPos) / self.parent.warSpeed
                        end
                        shellMV = CCDelayTime:create(shellMVTime)
                    elseif tankCfg[type].type == "2" then
                        local function particleSEnd(...)
                            particleS:stopAllActions()
                            particleS:removeFromParentAndCleanup(true)
                            particleS = nil
                        end
                        local particleSMoveto = CCMoveTo:create(movetime / self.parent.warSpeed, aimPos)
                        local particleSFunc = CCCallFunc:create(particleSEnd)
                        local particleSDelay = CCDelayTime:create(1 / self.parent.warSpeed)
                        local parr = CCArray:create()
                        parr:addObject(particleSMoveto)
                        parr:addObject(particleSDelay)
                        parr:addObject(particleSFunc)
                        local seq = CCSequence:create(parr)
                        particleS:runAction(seq)
                        
                        shellMV = CCMoveTo:create((kzhz == nil and movetime or 0.8) / self.parent.warSpeed, kzhz == nil and aimPos or planAimPos)
                    elseif tankCfg[type].type == "4" then
                        beShellSp:setScaleX(long / 232)
                        
                        local rotation = self:getShellRotation(bulletStartPos, aimPos)
                        beShellSp:setRotation(rotation)
                        -- beShellSp:setAnchorPoint(ccp(1,0.5))
                        beShellSp:setAnchorPoint(ccp(0.9, 0.5))--0.89,0.36
                        
                        local daodanArr = CCArray:create()
                        for kk = 1, 21 do
                            local nameStr = "newDaoDan_"..kk..".png"
                            local frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(nameStr)
                            daodanArr:addObject(frame)
                        end
                        local animation = CCAnimation:createWithSpriteFrames(daodanArr)
                        animation:setDelayPerUnit(0.06 / self.parent.warSpeed)
                        local animate = CCAnimate:create(animation)
                        beShellSp:runAction(animate)
                        if self.area == 1 then
                            beShellSp:setFlipY(true)
                        end
                        shellMV = CCDelayTime:create(0.63 / self.parent.warSpeed)
                    else
                        shellMV = CCMoveTo:create((kzhz == nil and movetime or 1.8) / self.parent.warSpeed, kzhz == nil and aimPos or planAimPos)
                    end
                else
                    ffunc = CCCallFuncN:create(shellEnd)
                    if tankCfg[type].type == "4" then
                    else
                        shellMV = CCMoveTo:create((kzhz == nil and movetime or 1.8) / self.parent.warSpeed, kzhz == nil and ccp(aimPos.x + 15 * (i - shellNum / 2), aimPos.y - 20 * (i - shellNum / 2)) or planAimPos)
                    end
                end
                local actionArr = CCArray:create()
                actionArr:addObject(shellMV)
                actionArr:addObject(ffunc)
                local fseq = CCSequence:create(actionArr)
                beShellSp:runAction(fseq)
                
            end
            
            local bedelay = CCDelayTime:create((delay + (i - 1) * 0.02) / self.parent.warSpeed)
            local func = CCCallFuncN:create(addbeShellSp)
            local aArr = CCArray:create()
            aArr:addObject(bedelay)
            aArr:addObject(func)
            local cfseq = CCSequence:create(aArr)
            beShellSp:runAction(cfseq)
        end

        
    end
    
    return leftn
end

function tank:getShellRotation(startPos, endPos)
    local rotation
    if self.area == 1 then
        local radians = math.atan2(math.abs(endPos.y - startPos.y), (math.abs(endPos.x - startPos.x)))
        local angle = radians * (180 / 3.1415)
        if startPos.x < endPos.x then
            rotation = (180 - angle)
        else
            rotation = (angle)
        end
    else
        local radians = math.atan2(math.abs(endPos.y - startPos.y), (math.abs(endPos.x - startPos.x)))
        local angle = radians * (180 / 3.1415)
        if startPos.x > endPos.x then
            rotation = ((-angle))
        else
            rotation = (-(180 - angle))
        end
    end
    return rotation
end

function tank:playDieAnim(callBack) --播放死亡烟雾动画
    local bombPosTb = {
        {{1, ccp(0, 0), 1}, {2, ccp(-1, -11), 1.1}},
        {{2, ccp(44, -26), 0.85}},
        {{2, ccp(-58, -4), 0.85}},
        {{2, ccp(30, -54), 0.6}},
        {{2, ccp(-72, 28), 0.6}},
    {{1, ccp(72, -44), 0.45}}}
    local num = SizeOfTable(bombPosTb)
    local destoryAc = CCNode:create()--若干爆炸动画
    for k, v in pairs(bombPosTb) do
        for i, j in pairs(v) do
            local frameType = j[1]
            local totalFrames = 22
            if frameType == 2 then
                totalFrames = 27
            end
            local dieSp = CCSprite:createWithSpriteFrameName("newDestory"..frameType.."_1.png")
            local animArr = CCArray:create()
            
            for kk = 1, totalFrames do
                local nameStr = "newDestory"..frameType.."_"..kk..".png"
                local frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(nameStr)
                animArr:addObject(frame)
            end
            
            local function spCallBack()
                dieSp:stopAllActions()
                dieSp:removeFromParentAndCleanup(true)
            end
            local funcHandler = CCCallFunc:create(spCallBack)
            
            local animation = CCAnimation:createWithSpriteFrames(animArr)
            animation:setDelayPerUnit(0.08 / self.parent.warSpeed)
            local animate = CCAnimate:create(animation)
            local delay = CCDelayTime:create((0.2 * (k - 1)) / self.parent.warSpeed)
            local arr = CCArray:create()
            arr:addObject(delay)
            arr:addObject(animate)
            arr:addObject(funcHandler)
            local seq = CCSequence:create(arr)
            dieSp:runAction(seq)
            dieSp:setAnchorPoint(ccp(0.5, 0.5))
            dieSp:setScale(j[3])
            dieSp:setPosition(j[2])
            destoryAc:addChild(dieSp)
        end
    end
    local posX, posY = self.container:getPosition()
    if self.parent then
        self.parent:mapShake(self.area)
        destoryAc:setPosition(ccp(posX, posY + 40))
        self.parent.bombLayer:addChild(destoryAc, 10)
    end
    
    if self:checkAi() == true then
    elseif self.tankId == 99998 or self.tankId == 99999 then
        self:addDestoryBossTank()
    elseif self.parent then
        self.parent:mapShake(self.area)
        local destoryLayer = CCNode:create()
        destoryLayer:setPosition(posX, posY)
        self.parent.traceLayer:addChild(destoryLayer)
        self.container:setVisible(false)
        
        local waveCfg = {
            {ccp(71 - 65, 35 - 41), 1.5, 255, 0},
            {ccp(47 - 65, 35 - 45), 0.8, 200, 0},
            {ccp(69 - 65, 35 - 61), 0.5, 255, -16},
            {ccp(102 - 65, 35 - 33), 0.7, 255, 0},
            {ccp(25 - 65, 35 - 13), 1.1, 200, 0},
            {ccp(107 - 65, 35 - 58), 1.1, 200, 0},
        }
        
        local diePic = "newBoatDie.png"
        if tankCfg[self.tankId].type == 2 or tankCfg[self.tankId].type == 4 then
            diePic = "newBoatDie2.png"
        end
        local dieSp = CCSprite:createWithSpriteFrameName(diePic)
        destoryLayer:addChild(dieSp, 7)
        
        --水波
        for k, v in pairs(waveCfg) do
            local mzArr = CCArray:create()
            local wave1 = CCSprite:createWithSpriteFrameName("newBoatDie_wave_1.png")
            for kk = 1, 10 do
                local nameStr = "newBoatDie_wave_"..kk..".png"
                local frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(nameStr)
                mzArr:addObject(frame)
            end
            local animation = CCAnimation:createWithSpriteFrames(mzArr)
            animation:setDelayPerUnit(0.08 / self.parent.warSpeed)
            local animate = CCAnimate:create(animation)
            wave1:runAction(CCRepeatForever:create(animate))
            wave1:setPosition(v[1])
            wave1:setScale(v[2])
            wave1:setOpacity(v[3])
            wave1:setRotation(v[4])
            destoryLayer:addChild(wave1)
        end
        
        local mzArr = CCArray:create()
        local mzSp = CCSprite:createWithSpriteFrameName("newDie_1.png")--命中动画
        for kk = 1, 14 do
            local nameStr = "newDie_"..kk..".png"
            local frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(nameStr)
            mzArr:addObject(frame)
        end
        
        local animation = CCAnimation:createWithSpriteFrames(mzArr)
        animation:setDelayPerUnit(0.08 / self.parent.warSpeed)
        local animate = CCAnimate:create(animation)
        
        local repeatForever = CCRepeatForever:create(animate)
        mzSp:runAction(repeatForever)
        
        mzSp:setPosition(5, 51)
        destoryLayer:addChild(mzSp, 8)
        
        local moveTo1 = CCMoveTo:create(1, ccp(posX, posY + 5))
        local moveTo2 = CCMoveTo:create(1, ccp(posX, posY))
        local seq = CCSequence:createWithTwoActions(moveTo1, moveTo2)
        destoryLayer:runAction(CCRepeatForever:create(seq))
        self.destoryLayer = destoryLayer
    end
    if self.parent and self.parent.tenderBuffCheck then
        self.parent:tenderBuffCheck(self.area, self.pos)
    end
end

function tank:getNullAbilityPos()
    if self.abilityPos == nil then
        self.abilityPos = {0, 0, 0, 0, 0, 0, 0, 0}
        return 1
    end
    
    for i, v in ipairs(self.abilityPos) do
        if v == 0 then
            return i
        end
    end
    return nil
end

function tank:freedAbilityPos(tag)
    if self.abilityPos == nil then
        do
            return
        end
    end
    for i, v in ipairs(self.abilityPos) do
        if v and v == tag then
            self.abilityPos[i] = 0
        end
    end
end

function tank:animationCtrlByType(type, index, isPlaneShow, curDelayT, noDockRefit, fightCallBack)
    local oldType = type --下面会把原始的type修改掉，这里留个备份
    if self.parent.isBattleing == false or self.container == nil or type == nil then
        do return end
    end
    
    -- 定义buff精灵的tag，用于添加和移除
    local cleanTb = {be = 119, bf = 120, cp = 121, ua=124, uc=125, fa=126, fc=127, di=128}
    
    -- bufPicDataTb={},--显示坦克buf debuf 图片的 数据信息（存放sp,buf的key,排列位置）
    -- bufAllTb={},--保存当前坦克所拥有的所有buf,debuf的key 对应value 为最高层数
    -- bufShowMask,--显示buf图片的容器
    if isPlaneShow == nil then
        local typeTB1 = Split(type, "0")
        local typeTB2 = Split(type, "1")
        if typeTB1 then
            type = typeTB1[1] --or typeTB1[2]
        elseif typeTB2 then
            type = typeTB2[1] --or typeTB2[2]
        end
        local skillNameTb = abilityCfg[string.lower(type)]
        if skillNameTb == nil then--防BUG使用，调试开发新技能的时候 可以注释掉这段代码
            -- print("error~~~~~")
            -- do return end
        else
            local skillLastIdx = SizeOfTable(skillNameTb)
            local skillName = skillNameTb[skillLastIdx]
            if skillName and skillName.buffIcon then--string.lower() 对KEY进行小写转换
                
                local iconName = skillName.buffIcon
                local buffIconName = skillName.icon
                local abilBufType = skillName.buffType
                if self.bufShowMask == nil then
                    local layerNum = 7
                    local capInSet = CCRect(5, 5, 1, 1);
                    local function showAllSkill()
                        if self.bufAllTb and SizeOfTable(self.bufAllTb) > 0 then
                            require "luascript/script/game/scene/tank/tankBufSmallDialog"
                            self.bufSmallDialog = tankBufSmallDialog:new(layerNum, self.tankId, self.curTankNums)
                            local bufSmallDialog = self.bufSmallDialog:init(self.bufAllTb)
                        end
                    end
                    local touchMask = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png", capInSet, showAllSkill)
                    touchMask:setAnchorPoint(ccp(0.5, 0.5))
                    touchMask:setTouchPriority(-(layerNum - 1) * 20 - 1)
                    touchMask:setOpacity(0)
                    touchMask:setContentSize(CCSizeMake(100, 100))
                    touchMask:setPosition(getCenterPoint(self.container))
                    self.container:addChild(touchMask, 11)
                    
                    -- local function noData( ) end
                    
                    self.bufShowMask = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png", capInSet, showAllSkill)
                    self.bufShowMask:setAnchorPoint(ccp(0, 0))
                    self.bufShowMask:setTouchPriority(-(layerNum - 1) * 20 - 1)
                    self.bufShowMask:setOpacity(0)
                    self.bufShowMask:setContentSize(CCSizeMake(120, 30))
                    local point = getCenterPoint(self.container)
                    self.bufShowMask:setPosition(ccp(point.x - 20, point.y + 47))
                    self.container:addChild(self.bufShowMask, 11)
                end
                if string.find(type, "[A-Z]") then
                    if self.bufAllTb[type] == nil then
                        self.bufAllTb[type] = {iconName = iconName, buffIcon = buffIconName, key = type, idx = SizeOfTable(self.bufAllTb) + 1, abilBufType = abilBufType, nameStr=skillName.name, descStr=skillName.desc}
                        if skillName.SpTop then
                            local num = 1
                            if (type == "J" or type == "H") and index then
                                num = tonumber(index)
                            end
                            if num > skillName.SpTop then
                                num = skillName.SpTop
                            end
                            self.bufAllTb[type].num = num
                        elseif type == "AG" then
                            self.bufAllTb[type].num = 3
                        end
                    elseif skillName.SpTop and self.bufAllTb[type].num < skillName.SpTop then
                        self.bufAllTb[type].num = self.bufAllTb[type].num + 1
                        if (type == "J" or type == "H") and index then
                            self.bufAllTb[type].num = tonumber(index)
                        end
                        if self.bufAllTb[type].num > skillName.SpTop then
                            self.bufAllTb[type].num = skillName.SpTop
                        end
                    elseif type == "AG" then
                        self.bufAllTb[type].num = 3
                    end
                    for k, v in pairs(self.bufAllTb) do
                        if v.abilBufType == 1 and self.bufAllTb[type].abilBufType == 0 and v.idx < self.bufAllTb[type].idx then
                            local takeIdx = self.bufAllTb[type].idx
                            self.bufAllTb[type].idx = v.idx
                            v.idx = takeIdx
                            if self.bufAllTb[type].idx < 3 and v.iconSp then
                                v.iconSp:setPosition(ccp(self.bufShowMask:getContentSize().height * (v.idx - 1), 0))
                                v.iconSp:setVisible(true)
                            end
                        end
                        if v.idx > 3 and v.iconSp then
                            v.iconSp:setVisible(false)
                        end
                    end
                    if self.bufAllTb[type].idx < 4 then
                        
                        if self.bufAllTb[type].iconSp == nil then
                            local idx = self.bufAllTb[type].idx
                            local iconSp = CCSprite:createWithSpriteFrameName(self.bufAllTb[type].iconName)
                            iconSp:setAnchorPoint(ccp(0, 0))
                            iconSp:setPosition(ccp(self.bufShowMask:getContentSize().height * (idx - 1), 0))
                            --iconSp:setScale(self.bufShowMask:getContentSize().height/iconSp:getContentSize().height)
                            -- iconSp:setScale(0.3)
                            self.bufShowMask:addChild(iconSp, 10)
                            self.bufAllTb[type].iconSp = iconSp
                            
                            if self.bufAllTb[type].num then
                                local numBg = CCSprite:createWithSpriteFrameName("buffNumBg.png")
                                numBg:setAnchorPoint(ccp(1, 0))
                                numBg:setPosition(ccp(iconSp:getContentSize().width - 2, 2))
                                iconSp:addChild(numBg)
                                -- numBg:setScale(15/numBg:getContentSize().height)
                                
                                local num = self.bufAllTb[type].num
                                local numStr = GetTTFLabel(num, 25)
                                numStr:setAnchorPoint(ccp(0.5, 0.5))
                                numStr:setPosition(getCenterPoint(numBg))
                                numBg:addChild(numStr)
                                numStr:setScale(numBg:getContentSize().height / numStr:getContentSize().height)
                                self.bufAllTb[type].numStr = numStr
                            end
                        else
                            if self.bufAllTb[type].numStr and self.bufAllTb[type].num then
                                tolua.cast(self.bufAllTb[type].numStr, "CCLabelTTF"):setString(self.bufAllTb[type].num)
                            end
                        end
                        -- elseif
                    end
                    if SizeOfTable(self.bufAllTb) > 3 and SizeOfTable(self.moreBufShow) == 0 then
                        --创建省略号 告知玩家还有更多的BUF没有显示
                        for i = 1, 3 do
                            CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/dimensionalWar/dimensionalWar.plist")
                            local pointPic = CCSprite:createWithSpriteFrameName("pointPic.png")
                            pointPic:setAnchorPoint(ccp(0, 0.5))
                            pointPic:setPosition(ccp(85 + (i * 8), self.bufShowMask:getContentSize().height / 2))
                            pointPic:setVisible(false)
                            self.bufShowMask:addChild(pointPic, 10)
                            table.insert(self.moreBufShow, pointPic)
                            
                            local function runShow()
                                self.moreBufShow[i]:setVisible(true)
                            end
                            local function runHide()
                                self.moreBufShow[i]:setVisible(false)
                            end
                            local callFunc1 = CCCallFuncN:create(runShow)
                            local callFunc2 = CCCallFuncN:create(runHide)
                            local acArr = CCArray:create()
                            local delaTime1 = CCDelayTime:create(i * 0.8)
                            local delaTime2 = CCDelayTime:create((4 - i) * 0.8)
                            acArr:addObject(delaTime1)
                            acArr:addObject(callFunc1)
                            acArr:addObject(delaTime2)
                            acArr:addObject(callFunc2)
                            local seq = CCSequence:create(acArr)
                            local repeatForever = CCRepeatForever:create(seq)
                            self.moreBufShow[i]:runAction(repeatForever)
                        end
                    end
                elseif string.find(type, "[a-z]") then
                    if type == "g" then
                        if self.container:getChildByTag(107) then
                            self.container:getChildByTag(107):removeFromParentAndCleanup(true)
                        end
                        if self.container:getChildByTag(108) then
                            self.container:getChildByTag(108):removeFromParentAndCleanup(true)
                        end
                    end

                    if type == "b" then
                        if self.container:getChildByTag(127) then
                            self.container:getChildByTag(127):removeFromParentAndCleanup(true)
                        end
                    end
                    
                    local Type = string.upper(type)
                    if self.bufAllTb[Type] == nil then
                        do return end
                    end
                    
                    local idx = self.bufAllTb[Type].idx
                    if idx < 5 and SizeOfTable(self.moreBufShow) > 0 then --清除 省略号
                        for i = 1, SizeOfTable(self.moreBufShow) do
                            self.moreBufShow[i]:removeFromParentAndCleanup(true)
                            self.moreBufShow[i] = nil
                        end
                        self.moreBufShow = {}
                    end
                    if type == "ag" and self.bufAllTb[Type].num > 1 then--特殊处理 ag 减层数显示
                        self.bufAllTb[Type].num = self.bufAllTb[Type].num - 1
                        tolua.cast(self.bufAllTb[Type].numStr, "CCLabelTTF"):setString(self.bufAllTb[Type].num)
                    else
                        local oldIdx = idx
                        if oldIdx < 4 then
                            self.bufAllTb[Type].iconSp:removeFromParentAndCleanup(true)
                            self.bufAllTb[Type].iconSp = nil
                            self.is10094BeAtkLv = nil
                            self.isBeAtkLv = nil
                        end
                        self.bufAllTb[Type] = nil
                        local newTb = {}
                        for k, v in pairs(self.bufAllTb) do
                            if v then
                                newTb[k] = v
                            end
                        end
                        self.bufAllTb = newTb
                        
                        for k, v in pairs(self.bufAllTb) do
                            if v.idx > oldIdx and v.idx > 1 then
                                v.idx = v.idx - 1
                                -- newIdx =newIdx+1
                                if v.idx < 4 then
                                    if v.iconSp == nil then
                                        local idx = v.idx
                                        local iconSp = CCSprite:createWithSpriteFrameName(v.iconName)
                                        iconSp:setAnchorPoint(ccp(0, 0))
                                        iconSp:setPosition(ccp(self.bufShowMask:getContentSize().height * (v.idx - 1), 0))
                                        -- iconSp:setScale(0.3)
                                        self.bufShowMask:addChild(iconSp, 10)
                                        v.iconSp = iconSp
                                        if v.num then
                                            local num = v.num
                                            local numStr = GetTTFLabel(num, 23)
                                            numStr:setAnchorPoint(ccp(1, 0))
                                            numStr:setPosition(ccp(iconSp:getContentSize().width, 0))
                                            iconSp:addChild(numStr)
                                            v.numStr = numStr
                                        end
                                    else
                                        v.iconSp:setPosition(ccp(self.bufShowMask:getContentSize().height * (v.idx - 1), 0))
                                        v.iconSp:setVisible(true)
                                    end
                                elseif v.iconSp then
                                    v.iconSp:setVisible(false)
                                end
                            end
                        end
                        
                    end
                end
                -- do return end
            end
        end
    end
    local cw = G_getW(self.container)
    local ch = G_getH(self.container)
    if type == "G" then
        local cha = 60
        local time = 0.6 / self.parent.warSpeed
        local scale = 0.5
        local eSp1 = CCSprite:createWithSpriteFrameName("buffG_efect.png")
        eSp1:setPosition(ccp(getCenterPoint(self.container).x + cha, getCenterPoint(self.container).y + cha))
        self.container:addChild(eSp1, 10)
        eSp1:setTag(107)
        eSp1:setScale(scale)
        local eSp2 = CCSprite:createWithSpriteFrameName("buffG_efect.png")
        eSp2:setPosition(ccp(getCenterPoint(self.container).x - cha, getCenterPoint(self.container).y - cha))
        self.container:addChild(eSp2, 10)
        eSp2:setScale(scale)
        eSp2:setTag(108)
        local moveTo1 = CCMoveTo:create(time, getCenterPoint(self.container))
        local moveTo2 = CCMoveTo:create(time, getCenterPoint(self.container))
        if index then
            
            local containerX = getCenterPoint(self.container).x
            local containerY = getCenterPoint(self.container).y
            local skillPos = {ccp(containerX - 153, containerY + 48), ccp(containerX - 75, containerY + 31), ccp(containerX - 23, containerY - 21), ccp(containerX - 55, containerY + 131), ccp(containerX + 70, containerY + 148), ccp(containerX + 88, containerY + 60)}
            eSp1:setPosition(skillPos[index].x + cha, skillPos[index].y + cha)
            eSp2:setPosition(skillPos[index].x - cha, skillPos[index].y - cha)
            moveTo1 = CCMoveTo:create(time, skillPos[index])
            moveTo2 = CCMoveTo:create(time, skillPos[index])
        end
        
        local function callBack1()
            --eSp1:removeFromParentAndCleanup(true)
        end
        local callFunc1 = CCCallFunc:create(callBack1)
        local acArr1 = CCArray:create()
        local delay1 = CCDelayTime:create(time)
        acArr1:addObject(moveTo1)
        acArr1:addObject(delay1)
        acArr1:addObject(callFunc1)
        local seq1 = CCSequence:create(acArr1)
        local function callBack2()
            if eSp1 and eSp2 then
                -- print("esp1.....eSp2")
                eSp1:removeFromParentAndCleanup(true)
                esp1 = nil
                eSp2:removeFromParentAndCleanup(true)
                eSp2 = nil
            end
        end
        local callFunc2 = CCCallFunc:create(callBack2)
        local acArr2 = CCArray:create()
        local delay2 = CCDelayTime:create(time)
        acArr2:addObject(moveTo2)
        acArr2:addObject(delay2)
        acArr2:addObject(callFunc2)
        
        local seq2 = CCSequence:create(acArr2)
        
        eSp1:runAction(seq1)
        eSp2:runAction(seq2)
    elseif type == "BA" or type == "BB" then--清除坦克BUF（目前仅用于敌方）
        if self.container:getChildByTag(116) then
            do return end
        end
        local addSp = CCSprite:createWithSpriteFrameName("cleanBuff_1.png")
        addSp:setTag(116)
        addSp:setPosition(ccp(getCenterPoint(self.container).x, getCenterPoint(self.container).y))
        addSp:setOpacity(0)
        self.container:addChild(addSp, 9)
        local pzArr = CCArray:create()
        for kk = 1, 12 do
            local nameStr = "cleanBuff_"..kk..".png"
            local frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(nameStr)
            pzArr:addObject(frame)
        end
        local animation = CCAnimation:createWithSpriteFrames(pzArr)
        animation:setDelayPerUnit(0.1 / self.parent.warSpeed)
        local animate = CCAnimate:create(animation)
        
        local function callBack()
            local removeEffectSp = CCSprite:createWithSpriteFrameName("buff_icon_remove_1.png")
            local point = getCenterPoint(self.container)
            removeEffectSp:setPosition(point.x - 20, point.y + 47)
            self.container:addChild(removeEffectSp, 20)
            local pzArr1 = CCArray:create()
            for kk = 1, 6 do
                local nameStr = "buff_icon_remove_"..kk..".png"
                local frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(nameStr)
                pzArr1:addObject(frame)
            end
            local animation1 = CCAnimation:createWithSpriteFrames(pzArr1)
            animation1:setDelayPerUnit(0.07 / self.parent.warSpeed)
            local animate1 = CCAnimate:create(animation1)
            local function removeEndCallBack()
                addSp:removeFromParentAndCleanup(true)
                removeEffectSp:removeFromParentAndCleanup(true)
                for k, v in pairs(abilityCfg_buff) do
                    if self.bufAllTb[string.upper(v)] then--强制干掉自身buf层数，让清除变彻底
                        self.bufAllTb[string.upper(v)].num = 1
                    end
                    self:animationCtrlByType(v)
                end
            end
            local removeAcEndFunc = CCCallFuncN:create(removeEndCallBack)
            local removeSeq = CCSequence:createWithTwoActions(animate1, removeAcEndFunc)
            removeEffectSp:runAction(removeSeq)
        end
        local callFunc = CCCallFuncN:create(callBack)
        curDelayT = curDelayT or 2.2
        local fadeInTime = 0.5
        curDelayT = curDelayT - fadeInTime
        local delayT = CCDelayTime:create(curDelayT / self.parent.warSpeed)
        local fadeIn = CCFadeIn:create(fadeInTime)
        local acArr = CCArray:create()
        acArr:addObject(delayT)
        acArr:addObject(fadeIn)
        acArr:addObject(animate)
        acArr:addObject(callFunc)
        local seq = CCSequence:create(acArr)
        addSp:runAction(seq)
    elseif type == "BC" or type == "BD" then--清除坦克DEBUF（目前仅用于自己）
        if self.container:getChildByTag(117) then
            do return end
        end
        local addSp = CCSprite:createWithSpriteFrameName("cleanDebuff_1.png")
        addSp:setTag(117)
        addSp:setPosition(ccp(getCenterPoint(self.container).x, getCenterPoint(self.container).y))
        addSp:setOpacity(0)
        self.container:addChild(addSp, 9)
        local pzArr = CCArray:create()
        for kk = 1, 12 do
            local nameStr = "cleanDebuff_"..kk..".png"
            local frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(nameStr)
            pzArr:addObject(frame)
        end
        local animation = CCAnimation:createWithSpriteFrames(pzArr)
        animation:setDelayPerUnit(0.1 / self.parent.warSpeed)
        local animate = CCAnimate:create(animation)
        
        local function callBack()
            local removeEffectSp = CCSprite:createWithSpriteFrameName("buff_icon_remove_1.png")
            local point = getCenterPoint(self.container)
            removeEffectSp:setPosition(point.x - 20, point.y + 47)
            self.container:addChild(removeEffectSp, 20)
            local pzArr1 = CCArray:create()
            for kk = 1, 6 do
                local nameStr = "buff_icon_remove_"..kk..".png"
                local frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(nameStr)
                pzArr1:addObject(frame)
            end
            local animation1 = CCAnimation:createWithSpriteFrames(pzArr1)
            animation1:setDelayPerUnit(0.07 / self.parent.warSpeed)
            local animate1 = CCAnimate:create(animation1)
            local function removeEndCallBack()
                addSp:removeFromParentAndCleanup(true)
                removeEffectSp:removeFromParentAndCleanup(true)
                for k, v in pairs(abilityCfg_debuff) do
                    if self.bufAllTb[string.upper(v)] then--强制干掉自身buf层数，让清除变彻底
                        self.bufAllTb[string.upper(v)].num = 1
                    end
                    self:animationCtrlByType(v)
                end
            end
            local removeAcEndFunc = CCCallFuncN:create(removeEndCallBack)
            local removeSeq = CCSequence:createWithTwoActions(animate1, removeAcEndFunc)
            removeEffectSp:runAction(removeSeq)
        end
        local callFunc = CCCallFuncN:create(callBack)
        curDelayT = curDelayT or 2.2
        local fadeInTime = 0.5
        curDelayT = curDelayT - fadeInTime
        local delayT = CCDelayTime:create(curDelayT / self.parent.warSpeed)
        local fadeIn = CCFadeIn:create(fadeInTime)
        local acArr = CCArray:create()
        acArr:addObject(delayT)
        acArr:addObject(fadeIn)
        acArr:addObject(animate)
        acArr:addObject(callFunc)
        local seq = CCSequence:create(acArr)
        addSp:runAction(seq)
    elseif type == "BG" or type == "BH" or type == "BI" or type == "BJ" then--几个针对自身技能的效果为一种显示方案
        if self.container:getChildByTag(118) then
            do return end
        end
        local addSp = CCSprite:createWithSpriteFrameName("addHurt_1.png")
        addSp:setTag(118)
        addSp:setPosition(ccp(getCenterPoint(self.container).x - 5, getCenterPoint(self.container).y + 30))
        addSp:setOpacity(0)
        self.container:addChild(addSp, 9)
        local pzArr = CCArray:create()
        for kk = 1, 12 do
            local nameStr = "addHurt_"..kk..".png"
            local frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(nameStr)
            pzArr:addObject(frame)
        end
        local animation = CCAnimation:createWithSpriteFrames(pzArr)
        animation:setDelayPerUnit(0.12 / self.parent.warSpeed)
        local animate = CCAnimate:create(animation)
        
        local function callBack()
            addSp:removeFromParentAndCleanup(true)
        end
        local callFunc = CCCallFuncN:create(callBack)
        curDelayT = curDelayT or 2.2
        local fadeInTime = 0.5
        curDelayT = curDelayT - fadeInTime
        local delayT = CCDelayTime:create(curDelayT / self.parent.warSpeed)
        local fadeIn = CCFadeIn:create(fadeInTime)
        local acArr = CCArray:create()
        acArr:addObject(delayT)
        acArr:addObject(fadeIn)
        acArr:addObject(animate)
        acArr:addObject(callFunc)
        local seq = CCSequence:create(acArr)
        addSp:runAction(seq)
    elseif type == "BE" then
        if self.container:getChildByTag(119) then
            do return end
        end
        local addSp = CCSprite:createWithSpriteFrameName("fireRing.png")
        addSp:setTag(119)
        addSp:setPosition(ccp(getCenterPoint(self.container).x, getCenterPoint(self.container).y))
        self.container:addChild(addSp, 9)
        
        local addScaleBig1 = CCScaleTo:create(0.3, 1.2, 1.2)
        local addScaleSmall1 = CCScaleTo:create(0.3, 0.8, 0.8)
        local addScaleBig2 = CCScaleTo:create(0.3, 1.2, 1.2)
        local addScaleSmall2 = CCScaleTo:create(0.3, 0.8, 0.8)
        local addRotate = CCRotateTo:create(0.1, 90)
        local acArr = CCArray:create()
        acArr:addObject(addScaleBig1)
        acArr:addObject(addScaleSmall1)
        acArr:addObject(addScaleBig2)
        acArr:addObject(addScaleSmall2)
        acArr:addObject(addRotate)
        local addSeq = CCSequence:create(acArr)
        local addRepeatForever = CCRepeatForever:create(addSeq)
        addSp:runAction(addRepeatForever)
    elseif type == "BF" then
        if self.container:getChildByTag(120) then
            do return end
        end
        local addSp = CCSprite:createWithSpriteFrameName("dizz_1.png")
        addSp:setTag(120)
        addSp:setPosition(ccp(getCenterPoint(self.container).x, getCenterPoint(self.container).y))
        self.container:addChild(addSp, 9)
        
        local function callBack()
            local pzArr = CCArray:create()
            for kk = 1, 12 do
                local nameStr = "dizz_"..kk..".png"
                local frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(nameStr)
                pzArr:addObject(frame)
            end
            local animation = CCAnimation:createWithSpriteFrames(pzArr)
            animation:setDelayPerUnit(0.05)
            local animate = CCAnimate:create(animation)
            local repeatForever1 = CCRepeatForever:create(animate)
            addSp:runAction(repeatForever1)
        end
        local callFunc = CCCallFuncN:create(callBack)
        curDelayT = 0--curDelayT or 2.2
        local delayT = CCDelayTime:create(curDelayT / self.parent.warSpeed)
        local acArr = CCArray:create()
        acArr:addObject(delayT)
        acArr:addObject(callFunc)
        local seq = CCSequence:create(acArr)
        addSp:runAction(seq)
    -- elseif type == "FA" then -- 飞艇技能（致死免疫护盾产生）
    --     if self.container:getChildByTag(126) then
    --         do return end
    --     end
    --     local actionSp = G_addOneEff(self.container, getCenterPoint(self.container), 25, "airShipAttack_hudun_", {delay = 0.067, scale = 1, childNum=9, tag=126, blendInfo={GL_SRC_ALPHA,GL_ONE}, anchorCcp=ccp(0.5, 0.5)})
    elseif type == "FC" then -- 飞艇技能（牺牲守卫）
        if self.container:getChildByTag(127) then
            do return end
        end
        -- 转圈的蓝色法阵
        local actionSp = CCSprite:createWithSpriteFrameName("airShipAttack_fazhenC.png")
        actionSp:setAnchorPoint(ccp(0.5,0.5))
        actionSp:setPosition(getCenterPoint(self.container))
        actionSp:setTag(127)
        self.container:addChild(actionSp, 9)
            
        local rotateAc=CCRotateBy:create(2, 360)
        actionSp:runAction(CCRepeatForever:create(rotateAc))
    elseif type == "CX" then -- 超级装备191技能
        if self.container:getChildByTag(128) then
            do return end
        end

        G_addOneEff(self.container, ccp(cw * 0.5 + 20, ch * 0.5 + 70), 9, "superEquip_skillShow_",{startIdx=0, delay=0.1, isOne = true, isblend=false, isRemove=false, tag=128, childNum=9})
    elseif type == "cx" then -- 超级装备技能生效和移除技能效果动画
        -- 移除掉现在挂着的效果
        local oldSkillSp = self.container:getChildByTag(128)
        if oldSkillSp and tolua.cast(oldSkillSp, "CCSprite") then
            oldSkillSp:removeAllChildrenWithCleanup(true)
            oldSkillSp = nil
        end

        -- 生效的动画
        local pzArr = CCArray:create()
        local picName = "superEquip_skillActive_"
        local picNum = 9
        local effSp = CCSprite:createWithSpriteFrameName(picName.."0.png")
        effSp:setPosition(ccp(cw * 0.5 + 20, ch * 0.5 + 70))
        self.container:addChild(effSp, 9)

        for kk = 0, picNum do
            local nameStr = picName..kk..".png"
            local frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(nameStr)
            pzArr:addObject(frame)
        end
        local animation = CCAnimation:createWithSpriteFrames(pzArr)
        animation:setDelayPerUnit(0.1/self.parent.warSpeed)
        local animate = CCAnimate:create(animation)
        local function removeEndCallBack()
            if effSp and tolua.cast(effSp, "CCSprite") then
                effSp:removeFromParentAndCleanup(true)
            end
        end
        local callFunc = CCCallFuncN:create(removeEndCallBack)
        local fadeOut = CCFadeOut:create(0.5)
        local seq = G_getActionSequence({animate,fadeOut,callFunc})
        effSp:runAction(seq)
    elseif type=="EA" then -- 精英战舰技能 分担伤害
        local actionSp = G_addSp(self.container, ccp(cw * 0.5, ch * 0.5), "esBattle_skill_EA.png", {anchorCcp = ccp(0.5, 0.5), childNum = 12})
        actionSp:setScale(0.5)

        local acScale1 = CCScaleTo:create(0.2,1.2)
        local acScale2 = CCScaleTo:create(0.27,0.9)
        local acScale3 = CCScaleTo:create(0.13,1)
        local scaleSeq = G_getActionSequence({acScale1,acScale2,acScale3})
        local acRotation = CCRotateTo:create(2,160)
        local acDelay = CCDelayTime:create(1.27)
        local acFade = CCFadeTo:create(0.33,0)
        local function removeSelf()
            if actionSp then
                actionSp:stopAllActions()
                actionSp:removeFromParentAndCleanup(true)
                actionSp=nil
            end
        end
        local removefunc = CCCallFunc:create(removeSelf)
        local fadeSeq = G_getActionSequence({acDelay,acFade,removefunc})
        local acSpawn = G_getActionSpawn({scaleSeq,acRotation,fadeSeq})
        actionSp:runAction(acSpawn)
    elseif type=="DA" or type=="DB" or type=="DC" or type=="DD" or type=="DE" or type=="DF" or type=="DG" or type=="DH" then -- 海域科技 核心装备的技能
        if self.container:getChildByTag(122) then
            do return end
        end
        -- 刷新装备能量点
        self.dtEquipPoint = domainTechVoApi:battleSceneSetEquipPoint(type,self.dtEquipPoint)
        domainTechVoApi:battleSceneRefreshEquipPoint(self.container, self.dtEquipPoint)

        -- 从DC开始为施放技能
        if type~="DA" and type~="DB" then
            local picName = "domainTech_point_"
            local picNum = 13
            if type=="DC" then
                picName = "domainTech_DC_"

                picNum = 12
            end
            -- 添加动画
            local addSp = CCSprite:createWithSpriteFrameName(picName.."1.png")
            addSp:setTag(122)
            addSp:setPosition(ccp(getCenterPoint(self.container).x, getCenterPoint(self.container).y))
            addSp:setOpacity(0)
            self.container:addChild(addSp, 9)
            G_setBlendFunc(addSp,GL_SRC_ALPHA,GL_ONE)
            
            local pzArr = CCArray:create()
            for kk = 1, picNum do
                local nameStr = picName..kk..".png"
                local frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(nameStr)
                pzArr:addObject(frame)
            end
            local animation = CCAnimation:createWithSpriteFrames(pzArr)
            animation:setDelayPerUnit(0.067 / self.parent.warSpeed)
            local animate = CCAnimate:create(animation)
            local function removeEndCallBack()
                addSp:removeFromParentAndCleanup(true)
            end
            local callFunc = CCCallFuncN:create(removeEndCallBack)
            local fadeIn = CCFadeIn:create(0.1)
            local seq = G_getActionSequence({fadeIn,animate,callFunc})
            addSp:runAction(seq)
        end
    elseif type=="EB" or type=="EC" or type=="ED" then -- 精英战舰技能 EB工程部队 EC敢死队 ED战争迷雾
        local picNum = { EB=19, EC=22, ED=21,}
        local actionSp = G_addSp(self.container, ccp(cw * 0.5, ch * 0.5), "esBattle_skill_"..type..".png", {anchorCcp = ccp(0.5, 0.5), childNum = 12})
        local function removeHandler()
            local fadeOut = CCFadeOut:create(0.2/self.parent.warSpeed)
            local function removeSelf( ... )
                if actionSp then
                    actionSp:removeFromParentAndCleanup(true)
                    actionSp=nil
                end
            end
            local removefunc = CCCallFunc:create(removeSelf)
            local seq = G_getActionSequence({fadeOut,removefunc})
            actionSp:runAction(seq)
        end
        G_addOneEff(self.container, ccp(cw * 0.5, ch * 0.5), picNum[type], "esBattle_skill_"..type.."_", {startIdx=0, callBack=removeHandler, anchorCcp = ccp(0.5, 0.5), delay = 0.07/self.parent.warSpeed, isblend = true, childNum = 13, isOne = true, blendInfo={GL_SRC_ALPHA, GL_ONE}})
    elseif type == "UB" then -- 军装套装技能展示 连锁效应

        local actionSp = G_addSp(self.container, ccp(0, 50), "aum_battle_ub_1.png", {anchorCcp = ccp(0.5, 0.5), childNum = 12})
        G_setBlendFunc(actionSp, GL_SRC_ALPHA, GL_ONE)

        local showAction = G_getImageSequenceAnimate("aum_battle_ub_",1,10,0.1)
        local fadeOut = CCFadeOut:create(0.1)
        local function removeSelf()
            if actionSp then
                actionSp:stopAllActions()
                actionSp:removeFromParentAndCleanup(true)
                actionSp=nil
            end
        end
        local removefunc = CCCallFunc:create(removeSelf)
        local fadeSeq = G_getActionSequence({showAction,fadeOut,removefunc})
        actionSp:runAction(fadeSeq)
    elseif type == "UD" then -- 军装套装技能展示 潜艇穿透（无特效）
    elseif type == "UA" or type == "UC" then -- 军装套装技能展示

        if type=="UA" and self.parent:getArmyUniformSkillShowPos(self.area, type) ~= self.pos then
            self.parent:showArmyUniformSkill(self.area, type)
            do return end
        end

        local addPosY = ch * 0.5
        if type=="UA" then
            addPosY = ch * 0.65
        elseif type=="UC" then
            addPosY = ch * 0.7
        end

        local actionSp = CCSprite:createWithSpriteFrameName("aum_battle_"..string.lower(type)..".png")
        actionSp:setTag(cleanTb[string.lower(type)])
        actionSp:setOpacity(0)
        self.container:addChild(actionSp, 12)

        if type=="UA" then
            actionSp:setAnchorPoint(ccp(0.5,0.5))
            actionSp:setPosition(cw * 0.5, ch * 0.65)
            actionSp:runAction(CCFadeIn:create(0.3 / self.parent.warSpeed))
        elseif type=="UC" then
            actionSp:setAnchorPoint(ccp(0.5,0))
            actionSp:setPosition(cw * 0.5, ch * 0.75)

            local posx, posy = actionSp:getPosition()
            local moveto = CCMoveTo:create(0.5 / self.parent.warSpeed, ccp(posx, posy + 8))
            local moveback = CCMoveTo:create(0.5 / self.parent.warSpeed, ccp(posx, posy))
            local moveSeq = CCRepeatForever:create(CCSequence:createWithTwoActions(moveto, moveback))
            actionSp:runAction(CCFadeIn:create(0.3 / self.parent.warSpeed))
            actionSp:runAction(moveSeq)
        end

    elseif type == "CP" then -- 异星武器技能 强力装甲（无敌1回合）
        
        if self.container:getChildByTag(121) then
            do return end
        end
        
        local parentSp = CCSprite:createWithSpriteFrameName("blueBg.png")
        parentSp:setTag(121)
        parentSp:setPosition(self.container:getContentSize().width / 2 + 12, self.container:getContentSize().height / 2 + 35)
        parentSp:setOpacity(0)
        parentSp:setScale(0.75)
        parentSp:setRotation(17)
        self.container:addChild(parentSp, 9)
        
        local bgWidth = parentSp:getContentSize().width
        local bgHeight = parentSp:getContentSize().height
        
        local showSp = CCSprite:createWithSpriteFrameName("aw_skill_cp_show1.png")
        showSp:setPosition(bgWidth / 2, bgWidth / 2)
        parentSp:addChild(showSp, 2)
        
        local repeatSp = CCSprite:createWithSpriteFrameName("aw_skill_cp_repeat1.png")
        repeatSp:setPosition(bgWidth / 2, bgWidth / 2)
        repeatSp:setOpacity(0)
        parentSp:addChild(repeatSp, 2)
        
        -- local bottomSp = CCSprite:createWithSpriteFrameName("aw_skill_cp_bottom.png")
        -- bottomSp:setPosition(bgWidth/2,0)
        -- bottomSp:setOpacity(0)
        -- parentSp:addChild(bottomSp,1)
        
        local pzArr = CCArray:create()
        for kk = 1, 5 do
            local nameStr = "aw_skill_cp_show"..kk..".png"
            local frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(nameStr)
            pzArr:addObject(frame)
        end
        local animation = CCAnimation:createWithSpriteFrames(pzArr)
        animation:setDelayPerUnit(0.07)
        local animate = CCAnimate:create(animation)
        local function endHandler()
            
            local fadeOut = CCFadeOut:create(0.05)
            showSp:runAction(fadeOut)
            
            -- local fadeIn = CCFadeIn:create(0.35)
            -- bottomSp:runAction(fadeIn)
            
            local pzArr = CCArray:create()
            for kk = 1, 10 do
                local nameStr = "aw_skill_cp_repeat"..kk..".png"
                local frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(nameStr)
                pzArr:addObject(frame)
            end
            local animation = CCAnimation:createWithSpriteFrames(pzArr)
            animation:setDelayPerUnit(0.07)
            local animate = CCAnimate:create(animation)
            local repeatForever1 = CCRepeatForever:create(animate)
            local fadeIn1 = CCFadeIn:create(0.01)
            repeatSp:runAction(fadeIn1)
            -- local seq = CCSequence:createWithTwoActions(fadeIn1,repeatForever1)
            repeatSp:runAction(repeatForever1)
        end
        local endFunc = CCCallFunc:create(endHandler)
        local seq = CCSequence:createWithTwoActions(animate, endFunc)
        showSp:runAction(seq)
    -- SC->s6
    -- CT->s8
    -- CU->s11
    -- CV->s14
    -- CW->s17
    elseif type == "CS" or type == "CT" or type == "CU" or type == "CV" or type == "CW" then -- 协同指挥技能
        if type == "CT" or type == "CV" then
            local scene = self.parent
            local sameTank = self.area == 1 and scene.allT1 or scene.allT2 -- 同侧的坦克
            
            for k, v in pairs(sameTank) do
                if v and (v.willDie == false and v.isSpace == false) then
                    coordinationCommandVoApi:addSkillEff(v.container, "coordination_skillEff_"..type.."_", 12, ccp(cw * 0.5, ch * 0.5+60))
                end
            end            
        else
            coordinationCommandVoApi:addSkillEff(self.container, "coordination_skillEff_"..type.."_", 12, ccp(cw * 0.5, ch * 0.5+60))
        end
    elseif type == "AI1" or type == "AI3" or type == "AI4" or type == "AI5" or type == "AI6" then --ai技能，数字代表技能类型
        local aid = string.sub(type, -1)
        if tonumber(aid) ~= 3 then
            G_addSp(self.container, ccp(cw * 0.5, ch * 0.5), "ai_fs"..aid..".png", {anchorCcp = ccp(0.5, 0), childNum = 12})
            G_addOneEff(self.container, ccp(cw * 0.5, ch * 0.5), 10, "ai_fsx"..aid.."_", {childNum = 9, tag = 123, anchorCcp = ccp(0.5, 0.5), delay = 0.1, isblend = true, childNum = 13})
        end
        G_addOneEff(self.container, ccp(cw * 0.5, ch * 0.5), 10, "ai_fsc"..aid.."_", {childNum = 9, tag = 122, anchorCcp = ccp(0.5, 0.5), delay = 0.1, isblend = true, isOne = true, childNum = 11})
    elseif type == "fd" then
        -- 飞艇s3技能层数抵消处理
        if self.asSkillInfo["s3"].imprintNum then
            self.asSkillInfo["s3"].imprintNum = math.max(self.asSkillInfo["s3"].imprintNum - 1, 0)
            self:animationCtrlByAsSkill({skillId = "s3"})
        end

    elseif type == "fa" then
        local childTagNum
        local effTotalTime
        local effLeftTime
        local skillId
        local skillIdTb = {"s106", "s107", "s108", "s109", "s110"}
        
        for k, v in pairs(skillIdTb) do
            if self.asSkillInfo[v].leftSkillEffTime ~= nil and self.asSkillInfo[v].leftSkillEffTime ~= 0 then
                effTotalTime = self.asSkillInfo[v].totalSkillTime
                effLeftTime = self.asSkillInfo[v].leftSkillEffTime
                childTagNum = self.asSkillSpTagCfg[v]
                skillId = v
                do break end
            end
        end
        if skillId ~= nil and effLeftTime and childTagNum and effTotalTime then

            local effChild = self.container:getChildByTag(childTagNum)
            if true then
                self.asSkillInfo[skillId].leftSkillEffTime = effLeftTime - 1

                if self.asSkillInfo[skillId].leftSkillEffTime <= 0 then
                    if effChild and tolua.cast(effChild, "CCSprite") then
                        self.container:getChildByTag(childTagNum):removeFromParentAndCleanup(true)
                    end
    
                else                    
                    if effChild and tolua.cast(effChild, "CCSprite") then
                        local opacityValue = 255 * (1-(effTotalTime - self.asSkillInfo[skillId].leftSkillEffTime)/effTotalTime)
                        effChild:setOpacity(opacityValue)
                    end
                end
            end
            G_addOneEff(self.container, getCenterPoint(self.container), 13, "airShipAttack_hudunbaozha_", {delay = 0.067, scale = 1, childNum=9, blendInfo={GL_SRC_ALPHA,GL_ONE}, anchorCcp=ccp(0.5, 0.5), isOne=true})
        end
    -- elseif type == "DI" or type == "DJ" or type == "DK" then--军旅宿舍系统相关技能
        
    elseif type == "DI" then
        -- print("添加技能特效DI")
        G_addOneEff(self.container,ccp(cw * 0.5, ch * 0.5),10,"dormitory_sk1_",{anchorCcp=ccp(0.5,0.5),blendInfo={GL_SRC_ALPHA, GL_ONE},childNum=9,tag=128,delay=0.1/self.parent.warSpeed})
    elseif type == "DJ" then
        local scene = self.parent
        local sameTank = self.area == 1 and scene.allT1 or scene.allT2 -- 同侧的坦克

        local pos = self.pos
        local type1 = tankCfg[GetTidByTankOrder(self.tid)].type
        for k, v in pairs(sameTank) do
            if v and (v.willDie == false and v.isSpace == false) then
                local pos1 = v.pos
                local type2 = tankCfg[GetTidByTankOrder(v.tid)].type
                if ((pos<=3 and pos1<=3) or (pos>3 and pos1>3)) and type1 == type2 then
                    -- print("添加技能特效DJ,位置"..pos1)
                    G_addOneEff(v.container,ccp(cw * 0.5, ch * 0.5+100),10,"dormitory_sk2_",{anchorCcp=ccp(0.5,0.5),isOne=true,blendInfo={GL_SRC_ALPHA, GL_ONE},childNum=9,delay=0.1/self.parent.warSpeed})
                end
                -- coordinationCommandVoApi:addSkillEff(v.container, "coordination_skillEff_"..type.."_", 12, ccp(cw * 0.5, ch * 0.5+60))
            end
        end 
        
    elseif type == "DK" then
        -- print("添加技能特效DK")
        G_addOneEff(self.container,ccp(cw * 0.5, ch * 0.5+100),10,"dormitory_sk3_",{anchorCcp=ccp(0.5,0.5),isOne=true,blendInfo={GL_SRC_ALPHA, GL_ONE},childNum=9,delay=0.1/self.parent.warSpeed})
    elseif type == "CS" or type == "CT" or type == "CU" or type == "CV" or type == "CW" then -- 协同指挥技能
        if type == "CT" or type == "CV" then
            local scene = self.parent
            local sameTank = self.area == 1 and scene.allT1 or scene.allT2 -- 同侧的坦克

            for k, v in pairs(sameTank) do
                if v and (v.willDie == false and v.isSpace == false) then
                    coordinationCommandVoApi:addSkillEff(v.container, "coordination_skillEff_"..type.."_", 12, ccp(cw * 0.5, ch * 0.5+60))
                end
            end            
        else
            coordinationCommandVoApi:addSkillEff(self.container, "coordination_skillEff_"..type.."_", 12, ccp(cw * 0.5, ch * 0.5+60))
        end
    elseif type == "DL" or type == "DM" or type == "DN" or type == "DP" then -- 军装7件套战斗技能效果 （skillType=13,14,15,16 --> DL 增伤、DM 护盾、DN 额外攻击、DP 伤害提升）
        local effSpPic = "aumTech_skill_"..type.."_Eff_"
        G_addOneEff(self.container,ccp(cw * 0.5, ch * 0.5+100),9,effSpPic,{startIdx=0,anchorCcp=ccp(0.5,0.5),isOne=true,isblend=false,childNum=9,delay=0.1/self.parent.warSpeed})
    elseif type == "DQ" or type == "DR" or type == "DS" or type == "DT" then
        if type == "DR" then
            local scene = self.parent
            local sameTank = self.area == 1 and scene.allT1 or scene.allT2 -- 同侧的坦克

            for k, v in pairs(sameTank) do
                if v and (v.willDie == false and v.isSpace == false) then
                    G_addOneEff(v.container, ccp(cw * 0.5, ch * 0.5+60), 9, "warTale_skillEff_"..type,{startIdx=0, delay=0.1, isOne = true, isblend=false, childNum=9})
                end
            end            
        else
            G_addOneEff(self.container, ccp(cw * 0.5, ch * 0.5+60), 9, "warTale_skillEff_"..type,{startIdx=0, delay=0.1, isOne = true, isblend=false, childNum=9})
        end
    elseif type == "MA" or type == "MB" or type == "MC" or type == "ME" or type == "MH" then
        G_addOneEff(self.container, ccp(cw * 0.5, ch * 0.5), 10, "mecha_skillEffect_"..type.."_",{delayTime3=0.2/self.parent.warSpeed, startIdx=1, delay=0.1/self.parent.warSpeed, isOne = true, blendInfo={GL_SRC_ALPHA, GL_ONE}, childNum=9})

        if type == "MH" then
            self.TAG_mechaSkillMH = true
            local tmp = tolua.cast(self.container:getChildByTag(71353), "CCSprite")
            if tmp == nil then
                G_addOneEff(self.container, ccp(cw * 0.5, ch * 0.5), 10, "mecha_battle_MH_",{delayTime3=0.4/self.parent.warSpeed, startIdx=1, delay=0.1/self.parent.warSpeed, blendInfo={GL_SRC_ALPHA, GL_ONE}, childNum=8, tag=71353})
            end
        end
    elseif type == "mh" then
        self.TAG_mechaSkillMH = false
        local tmp = tolua.cast(self.container:getChildByTag(71353), "CCSprite")
        tmp:stopAllActions()
        tmp:removeFromParentAndCleanup(true)
        tmp=nil
    elseif type == "dx" then
        G_addOneEff(self.container, ccp(cw * 0.5, ch * 0.5), 10, "mecha_battle_DX",{delayTime3=0.2/self.parent.warSpeed, startIdx=1, delay=0.1/self.parent.warSpeed, isOne = true, blendInfo={GL_SRC_ALPHA, GL_ONE}, childNum=9})
    elseif string.sub(type, 1,2) == "MK" then
        local tmp = tolua.cast(self.container:getChildByTag(81668), "CCSprite")
        if tmp then
            tmp:removeFromParentAndCleanup(true)
            tmp=nil
        end
        local numTb = G_getNumTb(string.sub(oldType, 3))
        if numTb and numTb[1] and numTb[1]>0 then
            local buffSp = G_addSp(self.container, ccp(cw * 0.5+10, ch * 0.5+10), "mech_battle_m5_buff.png", {anchorCcp=ccp(0.5,0.5), childNum=8, tag=81668})
            for k,v in pairs(numTb) do
                G_addSp(buffSp, ccp(22*k, 0), "mech_battle_m5_buff"..v..".png", {anchorCcp=ccp(0,0)})
            end
        end
    elseif type == "MJ" then
        G_addOneEff(self.container, ccp(cw * 0.5, ch * 0.5), 15, "mecha_battle_YJ",{delayTime3=0.2/self.parent.warSpeed, startIdx=1, delay=0.1/self.parent.warSpeed, isOne = true, isblend=false, childNum=9})
    elseif type == "EE" or type == "EF" then -- 船坞改造厂技能
        G_addOneEff(self.container, ccp(cw * 0.5, ch * 0.5), 10, "dockRefit_battleEff_EE",{startIdx=1, delay=0.1, isOne = true, isblend=false, isRemove=true, childNum=9})
    elseif type == "EM" or type == "EN" or type == "EO" then -- 船坞改造厂技能
        G_addOneEff(self.container, ccp(cw * 0.5, ch * 0.5), 10, "dockRefit_battleEff_EM",{startIdx=1, delay=0.1, isOne = true, isblend=false, isRemove=true, childNum=9})
    elseif type == "EG" or type == "EI" or type == "EJ" or type == "EH"then -- 船坞改造厂技能 
        G_addOneEff(self.container, ccp(cw * 0.5, ch * 0.5), 10, "dockRefit_battleEff_"..type,{startIdx=1, delay=0.1, isOne = true, isblend=false, isRemove=true, childNum=9})
    elseif type == "EK" or type == "EL" or type == "EP" then -- 船坞改造厂技能
        G_addOneEff(self.container, ccp(cw * 0.5, ch * 0.5), 10, "dockRefit_battleEff_"..type,{startIdx=1, delay=0.1, isOne = true, isblend=false, isRemove=true, childNum=9})

        if self.parent and noDockRefit ~= true then
            self.parent:showDockRefitSkill(self,type)
        end
    elseif self.shipFormationSkillName[type] then -- 舰队编制技能
        self:showShipFormationEff(type)
    elseif type == "es" then
        if self.container:getChildByTag(221) then
            do return end
        end
        
        local parentSp = CCSprite:createWithSpriteFrameName("warAirShip_skill_icon_fight_s8.png")
        parentSp:setTag(221)
        parentSp:setPosition(self.container:getContentSize().width / 2 + 12, self.container:getContentSize().height / 2 + 35)
        parentSp:setScale(0.6)
        self.container:addChild(parentSp, 99)

        local function callBack()
            if fightCallBack then
                fightCallBack()
            end
            local iconSp = self.container:getChildByTag(221)
            if iconSp then
                tolua.cast(iconSp,"CCSprite"):removeFromParentAndCleanup(true)
                iconSp=nil
            end
        end
        
        G_addOneEff(parentSp, ccp(G_getW(parentSp) * 0.5, G_getH(parentSp) * 0.5), 8, "warAirShip_s8_ShieldEff_",{startIdx=1, delay=0.1, isOne = true, isblend=false, isRemove=true, childNum=2, callBack=callBack})
    elseif type == "EW" then
        if self.sprite then
            E_dealyFun(self.sprite, 1/self.parent.warSpeed, function()
                local hhNum = self.asSkillInfo and self.asSkillInfo["s11_hd"] and self.asSkillInfo["s11_hd"].imprintNum or 0
                print("s11___cancel....", hhNum)
                if hhNum>1 then
                    self.asSkillInfo["s11_hd"].imprintNum = hhNum - 1

                    local tagValue = self.asSkillSpTagCfg["s11"]
                    local lbChild = self.container:getChildByTag(tagValue + 3)
                    if lbChild and tolua.cast(lbChild, "CCLabelTTF") then
                        lbChild:setString(hhNum-1)
                    end
                else
                    self.asSkillInfo["s11_hd"].imprintNum = 0 
                    local tagValue = self.asSkillSpTagCfg["s11"]
                    local effChild = self.container:getChildByTag(tagValue + 2)
                    local lbChild = self.container:getChildByTag(tagValue + 3)
                    local effSp = self.container:getChildByTag(tagValue + 4)

                    if effChild and tolua.cast(effChild, "CCSprite") then
                        effChild:removeFromParentAndCleanup(true)
                    end
                    if effSp and tolua.cast(effSp, "CCSprite") then
                        effSp:removeFromParentAndCleanup(true)
                    end
                    if lbChild and tolua.cast(lbChild, "CCLabelTTF") then
                        lbChild:removeFromParentAndCleanup(true)
                    end
                end
                
            end)
        end
    elseif string.sub(type, 1, 4) == "M6HD" then
        local effSp = tolua.cast(self.container:getChildByTag(self.effectTag.EFFECT_BUFF_M6_hd), "CCSprite")
        if effSp then
            return
        end
        local effSp = G_addOneEff(self.container, ccp(cw * 0.5, ch * 0.5), 10, "mech_battle_m6_hdGlow",{delayTime3=0.1/self.parent.warSpeed,startIdx=1, delay=0.1/self.parent.warSpeed, blendInfo={GL_SRC_ALPHA, GL_ONE}, childNum=20, tag=self.effectTag.EFFECT_BUFF_M6_hd})
        effSp:setRotation(-60)
        -- print("添加护盾.....a", self.area, self.pos, self.container, self.container:getChildByTag(self.effectTag.EFFECT_BUFF_M6_hd))
        -- self.m6hdNum = tonumber(string.sub(extraKey, 6))
    -- elseif string.sub(type, 1, 4) == "m6hd" then
    --     self:removeMechaM6HD()
    elseif type == "MO" then
        local effSp = tolua.cast(self.container:getChildByTag(self.effectTag.EFFECT_BUFF_M6_mb), "CCSprite")
        if effSp then
            return
        end
        local effSp = G_addOneEff(self.container, ccp(cw * 0.5, ch * 0.5), 10, "mech_battle_m6_mbGlow",{delayTime3=0.1/self.parent.warSpeed,startIdx=1, delay=0.1/self.parent.warSpeed, blendInfo={GL_SRC_ALPHA, GL_ONE}, childNum=20, tag=self.effectTag.EFFECT_BUFF_M6_mb})
        local effSp = effSp:setRotation(-60)
    elseif type == "mo" then
        local effSp = tolua.cast(self.container:getChildByTag(self.effectTag.EFFECT_BUFF_M6_mb), "CCSprite")
        if effSp then
            effSp:stopAllActions()
            effSp:removeFromParentAndCleanup(true)
            effSp = nil
        end
    elseif type == "ms" then
        local effSp = tolua.cast(self.container:getChildByTag(self.effectTag.EFFECT_BUFF_M6_hd), "CCSprite")
        -- print("添加护盾.....b", self.area, self.pos, self.container, effSp, self.container:getChildByTag(self.effectTag.EFFECT_BUFF_M6_hd))
        if effSp then
            effSp:stopAllActions()
            effSp:removeFromParentAndCleanup(true)
            effSp=nil

            -- self.m6hdNum = nil
            local cw = G_getW(self.container)
            local ch = G_getH(self.container)
            G_addOneEff(self.container, ccp(cw * 0.5, ch * 0.5), 10, "mech_battle_m6_hdsl",{isOne=true, delayTime3=0.1/self.parent.warSpeed,startIdx=1, delay=0.1/self.parent.warSpeed, blendInfo={GL_SRC_ALPHA, GL_ONE}, childNum=20, tag=self.effectTag.EFFECT_BUFF_M6_hdsl})
        end
    else
        -- local tag=0
        local hasTagNum = cleanTb[type] or nil
        if hasTagNum then
            if self.container:getChildByTag(hasTagNum) then
                self.container:getChildByTag(hasTagNum):removeFromParentAndCleanup(true)
            end
        end
        -- if type=="be" then
        --    if self.container:getChildByTag(119) then
        --       self.container:getChildByTag(119):removeFromParentAndCleanup(true)
        --    end
        -- elseif type=="bf" then
        --    if self.container:getChildByTag(120) then
        --       self.container:getChildByTag(120):removeFromParentAndCleanup(true)
        --    end
        -- end
    end
end

function tank:hhOver()
    -- print("回合结束了。。。。。。。。。")
    self:animationCtrlByType("ms")
    self:animationCtrlByType("mo")

    for k,v in pairs(self.asSkillInfo) do
        if k=="s10" and v and v.imprintNum then
            if v.imprintNum>0 then
                v.imprintNum = v.imprintNum - 1
            end
            if v.imprintNum<1 then
                local effChild = self.container:getChildByTag(self.asSkillSpTagCfg.s10)
                if effChild and tolua.cast(effChild, "CCSprite") then
                    effChild:removeFromParentAndCleanup(true)
                end
            end
        end
    end
end

-- 飞艇技能效果展示
function tank:animationCtrlByAsSkill(asSkillData)
    if asSkillData then
        local cw = G_getW(self.container)
        local ch = G_getH(self.container)

        local skillId = asSkillData.skillId
        local skillData = self.asSkillInfo[skillId]
        if skillId == "s3" then
            local startX = -60
            local curBuffNum = skillData.imprintNum -- 当前层数
            local isLeft = skillData.isLeft
            local maxBuffNum = skillData.maxImprintNum -- 最大层数
            for i = 1, skillData.maxImprintNum, 1 do
                local tagValue = self.asSkillSpTagCfg[skillId] + i
                local child = self.container:getChildByTag(tagValue)
                local effPos = ccp(startX + (i-1) * 55, ch*0.5 - 45)
                if isLeft == false then
                    effPos = ccp(startX + (i-1) * 55, ch*0.5 - 45)
                end

                if child and tolua.cast(child, "CCSprite") then
                else
                    child = G_addOneEff(self.container, effPos, 35, "airShipAttack_lanfazhen_", {delay = 0.067, scale = 1, childNum=6, tag=tagValue, blendInfo={GL_SRC_ALPHA,GL_ONE}, anchorCcp=ccp(0.5, 0.5)})
                end
                child:setVisible(i <= curBuffNum)
            end
        elseif skillId == "s4" then
            -- 当前烈火印记的层数
            local startX = cw*0.5 - 50
            local curBuffNum = skillData.imprintNum -- 当前层数
            local maxBuffNum = skillData.maxImprintNum -- 最大层数

            local tagValue = self.asSkillSpTagCfg[skillId]
            local effChild = self.container:getChildByTag(tagValue)
            local effPos = ccp(startX, ch*0.5 - 45)

            if effChild and tolua.cast(effChild, "CCSprite") then
                effChild:removeFromParentAndCleanup(true)
            end

            effChild = G_addOneEff(self.container, effPos, 32, "airShipAttack_huomiao_", {delay = 0.067, scale = 1, childNum=6, tag=tagValue, blendInfo={GL_SRC_ALPHA,GL_ONE}, anchorCcp=ccp(0.5, 0.5)})

            -- 印记层数
            local lbChild = self.container:getChildByTag(tagValue + 1)
            if lbChild and tolua.cast(lbChild, "CCLabelTTF") then
                lbChild:setString("x"..curBuffNum)
            else
                lbChild = G_addLb(self.container, ccp(effPos.x + 30, effPos.y - 20), "x"..curBuffNum, 20, {anchorCcp=ccp(1, 0), tag=tagValue+1, childNum=7})
            end
        elseif skillId == "s5" then
            local tagValue = self.asSkillSpTagCfg[skillId]
            local effChild = self.container:getChildByTag(tagValue)
            if effChild and tolua.cast(effChild, "CCSprite") then
                effChild:setVisible(true)
                do return end
            else
                local effPos = ccp(ch * 0.5, ch*0.5)
                effChild = G_addOneEff(self.container, effPos, 14, "airShipAttack_jingji_", {delay = 0.067, scale = 1, childNum=6, tag=tagValue, blendInfo={GL_SRC_ALPHA,GL_ONE}, anchorCcp=ccp(0.5, 0.5)})

                -- 两个转圈的法阵
                local circleA = CCSprite:createWithSpriteFrameName("airShipAttack_fazhenA.png")
                circleA:setAnchorPoint(ccp(0.5,0.5))
                circleA:setPosition(getCenterPoint(effChild))
                effChild:addChild(circleA, 1)
            
                local rotateAc=CCRotateBy:create(2, 360)
                circleA:runAction(CCRepeatForever:create(rotateAc))

                local circleB = CCSprite:createWithSpriteFrameName("airShipAttack_fazhenB.png")
                circleB:setAnchorPoint(ccp(0.5,0.5))
                circleB:setPosition(getCenterPoint(effChild))
                effChild:addChild(circleB, 2)
            
                local rotateBc=CCRotateBy:create(2, -360)
                circleB:runAction(CCRepeatForever:create(rotateBc))

                effChild:setVisible(true)
            end
        elseif skillId == "s6" then
            local tagValue = self.asSkillSpTagCfg[skillId]
            local effChild = self.container:getChildByTag(tagValue)
            if effChild and tolua.cast(effChild, "CCSprite") then
                effChild:setVisible(true)
                do return end
            else
                local effPos = ccp(ch * 0.5 - 15, ch*0.5+80)
                if isLeft == false then
                    effPos = ccp(ch * 0.5 + 15, ch*0.5+80)
                end
                local function showFly()
                    G_addOneEff(self.container, effPos, 4, "warAirShip_s6AttFly_", {isblend=false, delay = 0.1, scale = 1, startIdx=0, childNum=7, anchorCcp=ccp(0.5, 0.5), isOne=true})
                end
                effChild = G_addOneEff(self.container, effPos, 9, "warAirShip_s6Att_", {isblend=false, delay = 0.1, scale = 1, startIdx=0, childNum=6, tag=tagValue, anchorCcp=ccp(0.5, 0.5), isOne=true, callBack=showFly})
            end
        elseif skillId == "s9" then
            -- 当前印记的层数
            local curBuffNum = skillData.imprintNum -- 当前层数

            local tagValue = self.asSkillSpTagCfg[skillId]
            local effChild = self.container:getChildByTag(tagValue)
            local effPos = ccp(cw*0.5, ch*0.5)
            if effChild and tolua.cast(effChild, "CCSprite") then
                effChild:removeFromParentAndCleanup(true)
            end

            G_addOneEff(self.container, effPos, 5, "warAirShip_s9_ShieldEff_a", {delay = 0.1, childNum=6, blendInfo={GL_SRC_ALPHA,GL_ONE}, anchorCcp=ccp(0.5, 0.5), isOne=true, callBack=function()
                    G_addOneEff(self.container, effPos, 10, "warAirShip_s9_ShieldEff_b", {isblend=false, delay = 0.1, startIdx=1, childNum=6, tag=tagValue, anchorCcp=ccp(0.5, 0.5), isOne=false})
            end})
        elseif skillId == "s10" then
            local curBuffNum = asSkillData.imprintNum -- 当前层数

            local tagValue = self.asSkillSpTagCfg[skillId]
            local effChild = self.container:getChildByTag(tagValue)
            if effChild and tolua.cast(effChild, "CCSprite") then
                effChild:removeFromParentAndCleanup(true)
            end

            local effChild2 = self.container:getChildByTag(tagValue+1)
            if effChild2 and tolua.cast(effChild2, "CCSprite") then
                -- effChild2:removeFromParentAndCleanup(true)
            end

            local effPos = self:getAirShipBuffPosTb(1)

            if asSkillData.isXuRuo then
                self.asSkillInfo[skillId] = {imprintNum=0}
                if effChild2 then
                else
                    effPos = self:getAirShipBuffPosTb(0)
                    G_addOneEff(self.container, ccp(cw*0.5,ch*0.5), 10, "warAirShip_s10_xr", {delay = 0.1, childNum=6, isblend=false, anchorCcp=ccp(0.5, 0.5), isOne=true, callBack=function()
                        effChild2 = G_addSp(self.container, effPos,"warAirShip_s10_xr.png",{childNum=6, anchorCcp=ccp(0.5,0.5),noTouch=true, tag=tagValue+1})
                    end})
                end
            else
                if curBuffNum and curBuffNum>0 then
                    self.asSkillInfo[skillId] = {imprintNum=curBuffNum}
                end
                if self.asSkillInfo[skillId] and self.asSkillInfo[skillId].imprintNum and self.asSkillInfo[skillId].imprintNum>0 then
                    G_addOneEff(self.container, ccp(cw*0.5,ch*0.5), 10, "warAirShip_s10_js", {delay = 0.1, childNum=6, isblend=false, anchorCcp=ccp(0.5, 0.5), isOne=true, callBack=function()
                        effChild = G_addSp(self.container, effPos,"warAirShip_s10_js.png",{childNum=6, anchorCcp=ccp(0.5,0.5), tag=tagValue})
                    end})
                end
            end
        elseif skillId == "s11" then
            local curBuffNum = asSkillData.imprintNum -- 当前层数

            local tagValue = self.asSkillSpTagCfg[skillId]
            local effChild = self.container:getChildByTag(tagValue)
            local lbChild = self.container:getChildByTag(tagValue + 1)

            if effChild and tolua.cast(effChild, "CCSprite") then
                effChild:removeFromParentAndCleanup(true)
            end
            if lbChild and tolua.cast(lbChild, "CCLabelTTF") then
                lbChild:removeFromParentAndCleanup(true)
            end

            local hdNum = asSkillData.hdNum
            local effChild = self.container:getChildByTag(tagValue + 2)
            local lbChild = self.container:getChildByTag(tagValue + 3)
            local effSp = self.container:getChildByTag(tagValue + 4)

            if effChild and tolua.cast(effChild, "CCSprite") then
                effChild:removeFromParentAndCleanup(true)
            end
            if effSp and tolua.cast(effSp, "CCSprite") then
                effSp:removeFromParentAndCleanup(true)
            end
            if lbChild and tolua.cast(lbChild, "CCLabelTTF") then
                lbChild:removeFromParentAndCleanup(true)
            end

            if curBuffNum>0 then
                local effPos = self:getAirShipBuffPosTb(2)
                G_addOneEff(self.container, ccp(cw*0.5,ch*0.5), 10, "warAirShip_s10_xp", {delay = 0.1, childNum=6, isblend=false, anchorCcp=ccp(0.5, 0.5), isOne=true, callBack=function()
                        effChild = G_addSp(self.container, effPos,"warAirShip_s10_xp.png",{childNum=6, anchorCcp=ccp(0.5,0.5),noTouch=true, tag=tagValue})
                        -- 印记层数
                        lbChild = G_addLb(self.container, ccp(effPos.x + 30, effPos.y - 20), curBuffNum, 20, {anchorCcp=ccp(1, 0), tag=tagValue+1, childNum=7})
                end})
            end

            
            if hdNum and hdNum>0 then
                local effPos = self:getAirShipBuffPosTb(3)
                G_addOneEff(self.container, ccp(cw*0.5,ch*0.5), 10, "warAirShip_s10_jh", {delay = 0.1, childNum=6, isblend=false, anchorCcp=ccp(0.5, 0.5), isOne=true, callBack=function()
                        effChild = G_addOneEff(self.container, ccp(cw*0.5, ch*0.5), 10, "warAirShip_s11_hd", {delay = 0.1, scale = 1, childNum=6, tag=tagValue+2, blendInfo={GL_SRC_ALPHA,GL_ONE}, anchorCcp=ccp(0.5, 0.5)})
                        self.asSkillInfo["s11_hd"] = {imprintNum=hdNum}
                        if hdNum>1 then
                            effSp = G_addSp(self.container, ccp(effPos.x, effPos.y),"warAirShip_s10_jh.png",{childNum=6, anchorCcp=ccp(0.5,0.5),noTouch=true, tag=tagValue+4})
                            -- 印记层数
                            lbChild = G_addLb(self.container, ccp(G_getPx(effSp) + 30, G_getPy(effSp) - 20), hdNum, 20, {anchorCcp=ccp(1, 0), tag=tagValue+3, childNum=7})
                        end
                end})
            end

        elseif skillId == "s106" or skillId == "s107" or skillId == "s108" or skillId == "s109" or skillId == "s110" then
            -- local removeFlag = asSkillData.removeFlag
            -- local addTagValue = self.asSkillSpTagCfg[skillId] + 1
            -- local removeTagValue = self.asSkillSpTagCfg[skillId] + 2
            -- local effChild1 = self.container:getChildByTag(addTagValue) -- 护盾存在
            -- local effChild2 = self.container:getChildByTag(removeTagValue) -- 护盾破碎

            -- if removeFlag == true then -- 加保护罩
            --     if effChild1 and tolua.cast(effChild, "CCSprite") then
            --         do return end
            --     else
            --         local effPos = ccp(ch * 0.5, ch*0.5)
            --         effChild1 = G_addOneEff(self.container, effPos, 25, "airShipAttack_hudun_", {delay = 0.067, scale = 1, childNum=6, tag=addTagValue, blendInfo={GL_SRC_ALPHA,GL_ONE}, anchorCcp=ccp(0.5, 0.5)})
            --     end
            -- elseif removeFlag == true then -- 保护罩破碎
            --     if effChild1 and tolua.cast(effChild, "CCSprite") then -- 移除当前生效状态的护盾
            --         effChild1:removeAllChildrenWithCleanup(true)
            --         do return end
            --     end
            --     if effChild2 and tolua.cast(effChild, "CCSprite") then
            --     else
            --         effChild2 = G_addOneEff(self.container, effPos, 13, "airShipAttack_hudunbaozha_", {delay = 0.067, scale = 1, childNum=6, tag=removeTagValue, blendInfo={GL_SRC_ALPHA,GL_ONE}, anchorCcp=ccp(0.5, 0.5), isOne=true})
            --     end
            -- end
            local effPos = ccp(ch * 0.5, ch*0.5)
            local tagValue = self.asSkillSpTagCfg[skillId]
            local effChild = self.container:getChildByTag(tagValue)
            if effChild and tolua.cast(effChild, "CCSprite") then
                effChild:setVisible(true)
                do return end
            else
                local effChild = G_addOneEff(self.container, effPos, 25, "airShipAttack_hudun_", {delay = 0.067, scale = 1, childNum=9, tag=tagValue, blendInfo={GL_SRC_ALPHA,GL_ONE}, anchorCcp=ccp(0.5, 0.5)})
            end
        elseif skillId == "s101" or skillId == "s102" or skillId == "s103" or skillId == "s104" or skillId == "s105" then
            local tagValue = self.asSkillSpTagCfg[skillId]
            local effChild = self.container:getChildByTag(tagValue)
            if effChild and tolua.cast(effChild, "CCSprite") then
                effChild:setVisible(true)
                do return end
            else
                local effPos = ccp(ch * 0.5, ch*0.5)
                effChild = CCSprite:createWithSpriteFrameName("airShipAttack_fazhenC.png")
                effChild:setAnchorPoint(ccp(0.5,0.5))
                -- circleA:setPosition(getCenterPoint(effChild))
                -- effChild:addChild(circleA, 1)
            
                local rotateAc=CCRotateBy:create(2, 360)
                effChild:runAction(CCRepeatForever:create(rotateAc))

                effChild:setVisible(true)
            end
        elseif skillId == "s111" or skillId == "s112" or skillId == "s113" or skillId == "s114" or skillId == "s115" then
            local tagValue = self.asSkillSpTagCfg[skillId]
            local effChild = self.container:getChildByTag(tagValue)
            if effChild and tolua.cast(effChild, "CCSprite") then
                effChild:setVisible(true)
                do return end
            else
                local effPos = ccp(ch * 0.5, ch*0.5)
                effChild = G_addOneEff(self.container, effPos, 15, "airShipAttack_zhanyi_", {delay = 0.067, scale = 1, childNum=6, tag=tagValue, blendInfo={GL_SRC_ALPHA,GL_ONE}, anchorCcp=ccp(0.5, 0.5)})
                effChild:setVisible(true)
            end
        end
    end
end

function tank:getAirShipBuffPosTb(buffNum)
    local cw = G_getW(self.container)
    local ch = G_getH(self.container)
    -- local buffNum = 1
    -- local buffIdTb = {"s10", "s11"}
    -- for k,v in pairs(buffIdTb) do
    --     local tagValue = self.asSkillSpTagCfg[v]
    --     local effChild = self.container:getChildByTag(tagValue)
    --     if effChild and tolua.cast(effChild, "CCSprite") then
    --         buffNum = buffNum + 1
    --     end
    --     if v=="s10" then
    --         local effChild = self.container:getChildByTag(tagValue+1)
    --         if effChild and tolua.cast(effChild, "CCSprite") then
    --             buffNum = buffNum + 1
    --         end
    --     elseif v=="s11" then
    --         local effChild = self.container:getChildByTag(tagValue+4)
    --         if effChild and tolua.cast(effChild, "CCSprite") then
    --             buffNum = buffNum + 1
    --         end
    --     end
    -- end
    return ccp(cw*0.5 - 50*buffNum, ch*0.5+60)
end

----shipType=战舰类型（1/2/4/8/0/10/20/40/80/99=战列舰/潜艇/护卫舰/航母/全体//非战列舰/非潜艇/非护卫舰/非航母/特殊条件，针对效果类型单独定义）--{x,y}，其中x=1表示常规，2表示特战；y表示战舰类型1/2/4/8/0
function tank:showShipFormationEff(type)
    local sArr = {
        --全体我方战舰
        ["LA"] = "0",
        ["LB"] = "0",
        ["LH"] = "0",
        ["LL"] = "0",

        --全体我方潜艇
        ["LF"] = "2",
        ["LG"] = "2",

        --全体我方护卫舰
        ["LI"] = "4",
        ["LJ"] = "4",

        --全体我方航母
        ["LM"] = "8",
        ["LN"] = "8",
        ["LP"] = "8",
    }

    local noDelay = {["LG"] = 1, ["LH"] = 1, ["LJ"] = 1,["LP"] = 1}
    local function showOpi(sp,value)
        local function cbFunc()
            if G_isNull(sp) then
                do return end
            end
            sp:setOpacity(value)
        end
        local cb = CCCallFunc:create(cbFunc)
        return cb
    end

    local function showAni(node,type)
        local sp = G_addSp(node,getCenterPoint(node),"shipformation_battleEff_"..type .."_1.png",{opacity = 0,childNum=9,anchorCcp=ccp(0.5,0.5),noTouch=true})
        local ac1 = CCDelayTime:create(1.5)
        local ac2 = showOpi(sp,255)
        local ac3 = G_getImageSequenceAnimate("shipformation_battleEff_"..type .."_",1,10,0.1)
        local ac4 = CCCallFunc:create(function()
            if G_isNull(sp) then
                do return end
            end
            sp:removeFromParentAndCleanup(true)
            sp = nil
        end)
        local seq
        if noDelay[type] then
            seq = G_getActionSequence({ac2,ac3,ac4})
        else
            seq = G_getActionSequence({ac1,ac2,ac3,ac4})
        end
        sp:runAction(seq)
    end

    --本战舰或者敌方战舰单体直接播放
    if type == "LD" or type == "LC" or type == "LO" or type == "LE" then
        showAni(self.container,type)
        -- G_addOneEff(self.container, getCenterPoint(self.container), 10, "shipformation_battleEff_"..type .."_",{delayTime1 = 1,startIdx=1, delay=0.1, isOne = true, isblend=false, isRemove=true, childNum=9})
    elseif sArr[type] then
        local data = self.parent["allT"..self.area]
        if data then
            for k, v in pairs(data) do
                if sArr[type] == "0" then --全体都播放
                    if v.container then
                        showAni(v.container,type)
                        -- G_addOneEff(v.container, getCenterPoint(v.container), 10, "shipformation_battleEff_"..type .."_",{delayTime1 = 1,startIdx=1, delay=0.1, isOne = true, isblend=false, isRemove=true, childNum=9})
                    end
                else                       --筛选指定类型战舰播放
                    local stype = tankCfg[v.tankId].type
                    if v.container and stype and stype == sArr[type] then
                        showAni(v.container,type)
                        -- G_addOneEff(v.container, getCenterPoint(v.container), 10, "shipformation_battleEff_"..type .."_",{delayTime1 = 1,startIdx=1, delay=0.1, isOne = true, isblend=false, isRemove=true, childNum=9})
                    end
                end
            end
        end
    --我方非护卫舰
    elseif type == "LK" then
        local data = self.parent["allT"..self.area]
        if data then
            for k, v in pairs(data) do
                local stype = tankCfg[v.tankId].type
                if v.container and stype and stype ~= "4" then
                    showAni(v.container,type)
                    -- G_addOneEff(v.container, getCenterPoint(v.container), 10, "shipformation_battleEff_"..type .."_",{delayTime1 = 1,startIdx=1, delay=0.1, isOne = true, isblend=false, isRemove=true, childNum=9})
                end
            end
        end
    end
end
-- 被飞机攻击效果
function tank:showPlaneAttEff(showNum, whiNum)
    local posSet = whiNum == 1 and {10, 20, 30, 40, 50} or {-10, -20, -30, -40, -50}
    local stPos = whiNum == 1 and ccp(-10, 20) or ccp(50, 60)
    for ii = 1, showNum do
        local beAttcEff = "planeShells_"..whiNum.."_1.png" --开火动画
        local m_beAttcEff = CCSprite:createWithSpriteFrameName(beAttcEff)
        self.container:addChild(m_beAttcEff, 20) --开火动画
        m_beAttcEff:setVisible(false)
        local beFireArr = CCArray:create()
        for i = 1, 14 do
            local nameStr = "planeShells_"..whiNum.."_"..i..".png"
            local frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(nameStr)
            beFireArr:addObject(frame)
        end
        local animation = CCAnimation:createWithSpriteFrames(beFireArr)
        animation:setDelayPerUnit(0.05 / self.parent.warSpeed)
        
        local animate = CCAnimate:create(animation)
        m_beAttcEff:setPosition(ccp(stPos.x + posSet[ii], stPos.y + posSet[ii]))
        
        local function removeFireSp()
            m_beAttcEff:removeFromParentAndCleanup(true)
            m_beAttcEff = nil
        end
        local ffunc = CCCallFuncN:create(removeFireSp)
        local acArr = CCArray:create()
        local delayT = CCDelayTime:create(0.7 + 0.1 * ii)
        acArr:addObject(delayT)
        acArr:addObject(animate)
        acArr:addObject(ffunc)
        local seq = CCSequence:create(acArr)
        m_beAttcEff:setVisible(true)
        m_beAttcEff:runAction(seq)
    end
end

function tank:getAimPos()
    if self.area == 1 then
        return self.rightTopPos[self.pos]
    else
        return self.leftDownPos[self.pos]
    end
end

function tank:changeHp(leftNum)
    if G_isNull(self.tankNumLb) == true then
        do return end
    end
    if leftNum == nil then
        do return end
    end
    local curNum = tonumber(self.tankNumLb:getString()) or 0
    -- 当前数量大于新数量，或者新数量等于初始数量（复活）
    if curNum > leftNum or leftNum == self.maxTankNums then
        self.tankNumLb:setString(leftNum)
        self.curTankNums = leftNum
    end
end

-- 船开火时，底部亮圈
function tank:showCircleLight()
    if self.compSp == nil or G_isNull(self.compSp) == true then
        self.compSp = CCSprite:createWithSpriteFrameName("Comp1_1.png")
        self.compSp:setScale(2)
        self.container:addChild(self.compSp, 1)
    end
    local compArr = CCArray:create()
    for kk = 1, 24 do
        local nameStr = "Comp1_"..kk..".png"
        local frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(nameStr)
        compArr:addObject(frame)
    end
    local function compCallback(...)
        self.compSp:stopAllActions()
        self.compSp:setVisible(false)
    end
    local animation = CCAnimation:createWithSpriteFrames(compArr)
    animation:setDelayPerUnit(0.05 / self.parent.warSpeed)
    local animate = CCAnimate:create(animation)
    local compfunc = CCCallFunc:create(compCallback)
    local seq = CCSequence:createWithTwoActions(animate,compfunc)
    self.compSp:setVisible(true)
    self.compSp:runAction(seq)
end

-- 是否被m4机甲技能燃烧，技能key为MH
function tank:checkIsFiredByMecha()
    return self.TAG_mechaSkillMH
end

function tank:dispose()
    self.container = nil
    self.sprite = nil --坦克图片
    self.shellSp = nil --子弹
    self.tankBarrelSP = nil --坦克炮管
    self.lightSp = nil --开火闪光
    self.tid = nil
    self.pos = nil
    self.area = nil
    self.tankPedrellFrameCount = nil --每种坦克履带帧动画数 20种坦克
    self.leftDownPos = nil
    self.rightTopPos = nil
    self.leftDownShellStartPos = nil
    
    self.leftDownShellEndPos = nil --左方每个坦克的子弹终点值,6个
    self.rightTopShellStartPos = nil --每个坦克子弹相对坦克本身的坐标偏移
    self.firePosNum = nil
    
    self.rightTopShellEndPos = nil --右方每个坦克的子弹终点值,6个
    self.tankPosition = nil
    self.randMoveDirect = nil
    self.randMove = nil
    self.tickIndex = nil
    self.randPosition = nil
    self.tankFireSp = nil
    self.rtankFirePos = nil
    self.ltankFirePos = nil
    self.needShock = nil
    self.shockIndex = nil
    self.inBattle = nil
    self.tankBulletCfg = nil
    self.abilityPos = nil
    self.bufPicDataTb = nil--显示坦克buf debuf 图片的 数据信息（存放sp,buf的key,排列位置）
    self.bufAllTb = nil--保存当前坦克所拥有的所有buf,debuf的key
    self.bufShowMask = nil--显示buf图片的容器
    self.moreBufShow = nil
    if self.bufSmallDialog then
        self.bufSmallDialog:close()
    end
    self.bufSmallDialog = nil
    self.beSkillCD = {}
    if self.plist then
        spriteController:removePlist(self.plist.plist)
        spriteController:removeTexture(self.plist.png)
        self.plist = nil
    end
    if self.effectPlist then
        spriteController:removePlist(self.effectPlist.plist)
        spriteController:removeTexture(self.effectPlist.png)
        self.effectPlist = nil
    end
    self.dtEquipPoint = nil
    self.airShipAttackStartPos = nil
    self.asSkillInfo = nil
    self.asSkillSpTagCfg = nil
    self.TAG_mechaSkillMH = false
    self = nil
end
