planegameCfg={
    --活动显示排序（值越小，排序越靠前，新活动或配置，需要更小的值）
    sortId=-8,
    --前端版本（1=活动版,2=日常版）
    version=1,
    --开启等级
    levelLimit=5,
    --每日免费次数
    playLimit=2,
    --购买挑战次数消耗钻石（越买越贵）
    cost={100,200,300,700},
    --每局获得随机道具奖励次数上限
    poolRewardLimit=10,
    --上榜积分需求
    rankScore=3000,
    --排行榜展示名次
    rankNums=20,
    --每个金币积分
    goldScore=25,
    --进入金币关卡,飞机速度倍数
    goldSpeedRate=27,
    pools={
        --奖励奖池
        rp1={{{p={p4202=1,index=1}},0.05},{{p={p4201=1,index=2}},0.35},{{p={p4919=1,index=3}},0.25},{{p={p4920=1,index=4}},0.2},{{u={gold=1000000,index=5}},0.15}},
        --奖励奖池
        rp2={{{p={p4202=1,index=1}},0.05},{{p={p4921=1,index=2}},0.02},{{p={p4920=1,index=3}},0.48},{{p={p5805=1,index=4}},0.3},{{p={p5804=1,index=5}},0.15}},
        --buff池
        bp1={{"b4",1}},
        --buff池
        bp2={{"b1",0.18},{"b2",0.25},{"b3",0.32},{"b4",0.2},{"b5",0.05}},
        --阵型随机池
        fp1={{"f1",0.5},{"f21",0.5}},
        --阵型随机池
        fp2={{"f2",0.5},{"f22",0.5}},
        --阵型随机池
        fp3={{"f3",0.5},{"f23",0.5}},
        --阵型随机池
        fp4={{"f4",0.5},{"f24",0.5}},
        --阵型随机池
        fp5={{"f5",0.5},{"f25",0.5}},
        --阵型随机池
        fp6={{"f6",0.5},{"f26",0.5}},
        --阵型随机池
        fp7={{"f7",0.5},{"f27",0.5}},
        --阵型随机池
        fp8={{"f8",0.5},{"f28",0.5}},
        --阵型随机池
        fp9={{"f11",1}},
        --阵型随机池
        fp10={{"f12",1}},
        --阵型随机池
        fp11={{"f13",1}},
        --阵型随机池
        fp12={{"f14",1}},
        --阵型随机池
        fp13={{"f15",1}},
        --阵型随机池
        fp14={{"f16",1}},
        --阵型随机池
        fp15={{"f17",1}},
        --阵型随机池
        fp16={{"f18",1}},
        --敌人随机池
        ep1={{"e9",0.3},{"e17",0.3},{"e25",0.4}},
        --敌人随机池
        ep2={{"e10",0.3},{"e18",0.3},{"e26",0.4}},
        --敌人随机池
        ep3={{"e11",0.3},{"e19",0.3},{"e27",0.4}},
        --敌人随机池
        ep4={{"e12",0.3},{"e20",0.3},{"e28",0.4}},
        --敌人随机池
        ep5={{"e13",0.3},{"e21",0.3},{"e29",0.4}},
        --敌人随机池
        ep6={{"e14",0.3},{"e22",0.3},{"e30",0.4}},
        --敌人随机池
        ep7={{"e15",0.3},{"e23",0.3},{"e31",0.4}},
        --敌人随机池
        ep8={{"e16",0.3},{"e24",0.3},{"e32",0.4}},
        --敌人随机池
        ep9={{"e1",1}},
        --敌人随机池
        ep10={{"e2",1}},
        --敌人随机池
        ep11={{"e3",1}},
        --敌人随机池
        ep12={{"e4",1}},
        --敌人随机池
        ep13={{"e5",1}},
        --敌人随机池
        ep14={{"e6",1}},
        --敌人随机池
        ep15={{"e7",1}},
        --敌人随机池
        ep16={{"e8",1}},
        --敌人随机池
        ep17={{"e9",0.38},{"e17",0.38},{"e25",0.24}},
        --敌人随机池
        ep18={{"e10",0.38},{"e18",0.38},{"e26",0.24}},
        --敌人随机池
        ep19={{"e11",0.38},{"e19",0.38},{"e27",0.24}},
        --敌人随机池
        ep20={{"e12",0.38},{"e20",0.38},{"e28",0.24}},
        --敌人随机池
        ep21={{"e13",0.38},{"e21",0.38},{"e29",0.24}},
        --敌人随机池
        ep22={{"e14",0.38},{"e22",0.38},{"e30",0.24}},
        --敌人随机池
        ep23={{"e15",0.38},{"e23",0.38},{"e31",0.24}},
        --敌人随机池
        ep24={{"e16",0.38},{"e24",0.38},{"e32",0.24}},
        --敌人boss随机池
        ebp1={{"e33",1}},
        --敌人boss随机池
        ebp2={{"e34",1}},
        --敌人boss随机池
        ebp3={{"e35",1}},
        --敌人boss随机池
        ebp4={{"e36",1}},
        --敌人boss随机池
        ebp5={{"e37",1}},
        --敌人boss随机池
        ebp6={{"e37",1}},
        --敌人boss随机池
        ebp7={{"e37",1}},
        --敌人boss随机池
        ebp8={{"e37",1}},
        --金币关卡随机池
        gp1={{"g1",0.2},{"g2",0.2},{"g3",0.2},{"g4",0.2},{"g5",0.2}},
    },
    --前端奖池预览
    rp={p={{p4201=5,index=1},{p4919=3,index=2},{p20=2,index=3}},u={{r4=500000,index=4},{gold=500000,index=5}}},
    --我方：moveSpeed=初始移动速度；bulletSpeed=初始我方炮弹速度（单位：像素/秒）；shootTime=初始我方炮弹发射炮弹时间间隔（单位：秒）；baseDmg=初始我方炮弹伤害；baseHp=初始我方战机血量；bulletId=子弹id；
    player={
        moveSpeed=30,bulletSpeed=600,shootTime=0.2,baseDmg=100,baseHp=200,bulletId=1
    },
    --子弹：picId=图片id；pos=坐标点；r=偏移角度；
    bulletPool={
        ---按分组输出
        ---=1
        {
            {picId=1,pos={0,10},r=90},
        },
        ---=2
        {
            {picId=1,pos={-15,10},r=90},
            {picId=1,pos={15,10},r=90},
        },
        ---=3
        {
            {picId=1,pos={-30,10},r=90},
            {picId=1,pos={0,10},r=90},
            {picId=1,pos={30,10},r=90},
        },
        ---=4
        {
            {picId=1,pos={-45,10},r=110},
            {picId=1,pos={-15,10},r=90},
            {picId=1,pos={15,10},r=90},
            {picId=1,pos={45,10},r=70},
        },
        ---=5
        {
            {picId=1,pos={-60,10},r=110},
            {picId=1,pos={-30,10},r=90},
            {picId=1,pos={0,10},r=90},
            {picId=1,pos={30,10},r=90},
            {picId=1,pos={60,10},r=70},
        },
        ---=6
        {
            {picId=2,pos={0,10},r=-90},
        },
        ---=7
        {
            {picId=2,pos={-15,10},r=-90},
            {picId=2,pos={15,10},r=-90},
        },
        ---=8
        {
            {picId=2,pos={-30,10},r=-90},
            {picId=2,pos={0,10},r=-90},
            {picId=2,pos={30,10},r=-90},
        },
        ---=9
        {
            {picId=2,pos={-45,10},r=-100},
            {picId=2,pos={-15,10},r=-90},
            {picId=2,pos={15,10},r=-90},
            {picId=2,pos={45,10},r=-80},
        },
        ---=10
        {
            {picId=2,pos={-60,10},r=-100},
            {picId=2,pos={-30,10},r=-90},
            {picId=2,pos={0,10},r=-90},
            {picId=2,pos={30,10},r=-90},
            {picId=2,pos={60,10},r=-80},
        },
    },
    --任务：index=排序；task=任务类型；value=任务参数；r=奖励内容；
    taskList={
        ---挑战{1}次游戏
        {index=1,task="yx1",value=1,r={p={{p4201=3,index=1},{p6355=1,index=2},{p6359=5,index=3}}}},
        ---单局获得{1}积分
        {index=2,task="yx2",value=5000,r={p={{p4919=2,index=1},{p6355=2,index=2},{p6359=5,index=3}}}},
        ---单局击杀{1}架敌军战机
        {index=3,task="yx3",value=200,r={p={{p4919=2,index=1},{p6355=2,index=2},{p6359=2,index=3}}}},
        ---累计获得{1}积分
        {index=4,task="yx4",value=1000,r={p={{p4919=2,index=1},{p6355=2,index=2},{p6359=2,index=3}}}},
        {index=5,task="yx4",value=4000,r={p={{p4919=3,index=1},{p6355=3,index=2},{p6359=3,index=3}}}},
        {index=6,task="yx4",value=10000,r={p={{p6362=1,index=1},{p6355=5,index=2},{p4201=3,index=3}}}},
        ---累计击杀{1}架敌军战机
        {index=7,task="yx5",value=150,r={p={{p5803=1,index=1},{p6355=2,index=2},{p4201=5,index=3}}}},
        {index=8,task="yx5",value=300,r={p={{p6361=2,index=1},{p6355=3,index=2},{p5803=1,index=3}}}},
    },
    --敌军：model=外形；size=外形大小（用模型大小×此字段值，为展示的实际大小）；baseHp=敌人基础血量；baseDmg=敌人基础伤害；bulletId=子弹id（对应字段分组下标）；shootTime=射击子弹的时间间隔，单位：秒；speed=子弹移动速度（像素/秒）；baseScore=被击杀获得积分基数；firstShootTime=敌人出现后，发出首个子弹的时间；hitDmg=撞到敌军机身，我方飞机扣血量（是否是恒定值，如果会随关卡变化，关卡里需要加对应系数）；hitDmgTime=撞击敌军机身扣血时间间隔（单位：秒）；eSpeed=每个敌人垂直移动速度（像素/秒）；
    enemyList={
        e1={model=2,size=0.8,baseHp=50,baseDmg=10,bulletId=6,shootTime=0,speed=0,baseScore=5,firstShootTime=999,hitDmg=45,hitDmgTime=1,eSpeed=319.998080192649},
        e2={model=7,size=0.8,baseHp=106,baseDmg=10,bulletId=6,shootTime=0,speed=0,baseScore=11,firstShootTime=999,hitDmg=45,hitDmgTime=1,eSpeed=343.296558861418},
        e3={model=12,size=0.8,baseHp=168,baseDmg=10,bulletId=6,shootTime=0,speed=0,baseScore=17,firstShootTime=999,hitDmg=45,hitDmgTime=1,eSpeed=372.309915441204},
        e4={model=17,size=0.8,baseHp=177,baseDmg=10,bulletId=6,shootTime=0,speed=0,baseScore=18,firstShootTime=999,hitDmg=45,hitDmgTime=1,eSpeed=409.806594454245},
        e5={model=2,size=0.8,baseHp=186,baseDmg=10,bulletId=6,shootTime=0,speed=0,baseScore=19,firstShootTime=999,hitDmg=45,hitDmgTime=1,eSpeed=509.983140070671},
        e6={model=7,size=0.8,baseHp=195,baseDmg=10,bulletId=6,shootTime=0,speed=0,baseScore=20,firstShootTime=999,hitDmg=45,hitDmgTime=1,eSpeed=590.222528723276},
        e7={model=12,size=0.8,baseHp=204,baseDmg=10,bulletId=6,shootTime=0,speed=0,baseScore=21,firstShootTime=999,hitDmg=45,hitDmgTime=1,eSpeed=956},
        e8={model=17,size=0.8,baseHp=213,baseDmg=10,bulletId=6,shootTime=0,speed=0,baseScore=22,firstShootTime=999,hitDmg=45,hitDmgTime=1,eSpeed=1376.87568988705},
        e9={model=1,size=1,baseHp=810,baseDmg=10,bulletId=6,shootTime=2,speed=250,baseScore=81,firstShootTime=2,hitDmg=45,hitDmgTime=1,eSpeed=100},
        e10={model=6,size=1,baseHp=1680,baseDmg=25,bulletId=6,shootTime=1.96,speed=250,baseScore=168,firstShootTime=1.96,hitDmg=45,hitDmgTime=1,eSpeed=100},
        e11={model=11,size=1,baseHp=2610,baseDmg=40,bulletId=6,shootTime=1.92,speed=250,baseScore=261,firstShootTime=1.92,hitDmg=45,hitDmgTime=1,eSpeed=100},
        e12={model=16,size=1,baseHp=2700,baseDmg=55,bulletId=6,shootTime=1.88,speed=250,baseScore=270,firstShootTime=1.88,hitDmg=45,hitDmgTime=1,eSpeed=100},
        e13={model=1,size=1,baseHp=2790,baseDmg=70,bulletId=6,shootTime=1.84,speed=250,baseScore=279,firstShootTime=1.84,hitDmg=45,hitDmgTime=1,eSpeed=100},
        e14={model=6,size=1,baseHp=2880,baseDmg=85,bulletId=6,shootTime=1.8,speed=250,baseScore=288,firstShootTime=1.8,hitDmg=45,hitDmgTime=1,eSpeed=100},
        e15={model=11,size=1,baseHp=2970,baseDmg=100,bulletId=6,shootTime=1.76,speed=250,baseScore=297,firstShootTime=1.76,hitDmg=45,hitDmgTime=1,eSpeed=100},
        e16={model=16,size=1,baseHp=3060,baseDmg=115,bulletId=6,shootTime=1.72,speed=250,baseScore=306,firstShootTime=1.72,hitDmg=45,hitDmgTime=1,eSpeed=100},
        e17={model=3,size=1,baseHp=1620,baseDmg=10,bulletId=6,shootTime=2.6,speed=250,baseScore=162,firstShootTime=2.6,hitDmg=45,hitDmgTime=1,eSpeed=80},
        e18={model=8,size=1,baseHp=2585,baseDmg=25,bulletId=6,shootTime=2.548,speed=250,baseScore=259,firstShootTime=2.548,hitDmg=45,hitDmgTime=1,eSpeed=80},
        e19={model=13,size=1,baseHp=4016,baseDmg=40,bulletId=6,shootTime=2.496,speed=250,baseScore=402,firstShootTime=2.496,hitDmg=45,hitDmgTime=1,eSpeed=80},
        e20={model=18,size=1,baseHp=4500,baseDmg=55,bulletId=7,shootTime=2.444,speed=250,baseScore=450,firstShootTime=2.444,hitDmg=45,hitDmgTime=1,eSpeed=80},
        e21={model=3,size=1,baseHp=4650,baseDmg=70,bulletId=7,shootTime=2.392,speed=250,baseScore=465,firstShootTime=2.392,hitDmg=45,hitDmgTime=1,eSpeed=80},
        e22={model=8,size=1,baseHp=4800,baseDmg=85,bulletId=7,shootTime=2.34,speed=250,baseScore=480,firstShootTime=2.34,hitDmg=45,hitDmgTime=1,eSpeed=80},
        e23={model=13,size=1,baseHp=4950,baseDmg=100,bulletId=8,shootTime=2.288,speed=250,baseScore=495,firstShootTime=2.288,hitDmg=45,hitDmgTime=1,eSpeed=80},
        e24={model=18,size=1,baseHp=5100,baseDmg=115,bulletId=8,shootTime=2.236,speed=250,baseScore=510,firstShootTime=2.236,hitDmg=45,hitDmgTime=1,eSpeed=80},
        e25={model=4,size=1,baseHp=810,baseDmg=5,bulletId=6,shootTime=1.3,speed=500,baseScore=81,firstShootTime=1.3,hitDmg=45,hitDmgTime=1,eSpeed=100},
        e26={model=9,size=1,baseHp=1680,baseDmg=13,bulletId=6,shootTime=1.22,speed=500,baseScore=168,firstShootTime=1.22,hitDmg=45,hitDmgTime=1,eSpeed=100},
        e27={model=14,size=1,baseHp=2610,baseDmg=20,bulletId=6,shootTime=1.14,speed=500,baseScore=261,firstShootTime=1.14,hitDmg=45,hitDmgTime=1,eSpeed=100},
        e28={model=19,size=1,baseHp=2700,baseDmg=28,bulletId=6,shootTime=1.06,speed=500,baseScore=270,firstShootTime=1.06,hitDmg=45,hitDmgTime=1,eSpeed=100},
        e29={model=4,size=1,baseHp=2790,baseDmg=35,bulletId=6,shootTime=0.98,speed=500,baseScore=279,firstShootTime=0.98,hitDmg=45,hitDmgTime=1,eSpeed=100},
        e30={model=9,size=1,baseHp=2880,baseDmg=43,bulletId=6,shootTime=0.9,speed=500,baseScore=288,firstShootTime=0.9,hitDmg=45,hitDmgTime=1,eSpeed=100},
        e31={model=14,size=1,baseHp=2970,baseDmg=50,bulletId=6,shootTime=0.82,speed=500,baseScore=297,firstShootTime=0.82,hitDmg=45,hitDmgTime=1,eSpeed=100},
        e32={model=19,size=1,baseHp=3060,baseDmg=58,bulletId=6,shootTime=0.74,speed=500,baseScore=306,firstShootTime=0.74,hitDmg=45,hitDmgTime=1,eSpeed=100},
        e33={model=21,size=1,baseHp=5670,baseDmg=50,bulletId=7,shootTime=1,speed=475,baseScore=567,firstShootTime=1,hitDmg=45,hitDmgTime=1,eSpeed=0},
        e34={model=21,size=1,baseHp=8400,baseDmg=50,bulletId=8,shootTime=0.94,speed=525,baseScore=840,firstShootTime=0.94,hitDmg=45,hitDmgTime=1,eSpeed=0},
        e35={model=21,size=1,baseHp=13050,baseDmg=50,bulletId=9,shootTime=0.88,speed=575,baseScore=1305,firstShootTime=0.88,hitDmg=45,hitDmgTime=1,eSpeed=0},
        e36={model=21,size=1,baseHp=13500,baseDmg=50,bulletId=10,shootTime=0.82,speed=625,baseScore=1350,firstShootTime=0.82,hitDmg=45,hitDmgTime=1,eSpeed=0},
        e37={model=21,size=1,baseHp=13950,baseDmg=50,bulletId=10,shootTime=0.76,speed=675,baseScore=1395,firstShootTime=0.76,hitDmg=45,hitDmgTime=1,eSpeed=0},
        e38={model=21,size=1,baseHp=14400,baseDmg=50,bulletId=10,shootTime=0.7,speed=725,baseScore=1440,firstShootTime=0.7,hitDmg=45,hitDmgTime=1,eSpeed=0},
        e39={model=21,size=1,baseHp=14850,baseDmg=50,bulletId=10,shootTime=0.64,speed=775,baseScore=1485,firstShootTime=0.64,hitDmg=45,hitDmgTime=1,eSpeed=0},
        e40={model=21,size=1,baseHp=15300,baseDmg=50,bulletId=10,shootTime=0.58,speed=825,baseScore=1530,firstShootTime=0.58,hitDmg=45,hitDmgTime=1,eSpeed=0},
    },
    --关卡：index=索引；lv=关卡范围；eHpRate=敌人血量系数（包括boss）----关卡敌人血量=敌人id.baseHp*eHpRate（或其他公式）；eDmgRate=敌人攻击系数（包括boss）----关卡敌人攻击=敌人id.baseDmg*eDmgRate（或其他公式）；shootTimeRate=射击子弹的时间间隔系数（包括boss）（需要设定公式，比如是除，还是减之类的）；speedRate=子弹移动速度系数（包括boss）（需要设定公式，比如是乘法还是加法）；killScore=每个敌军被击杀获得积分系数（包括boss）---击杀单个敌军获得积分=baseScore*scoreRate（或其他公式）；fPool=关卡敌人阵型池（看需求做成放回随机或者不放回随机）；rRate=小怪被击杀后掉落奖励概率（rRate+bRate+不掉落任何物品概率=1）；rPool=小怪被击杀后掉落奖励奖池。先按rRate概率判断是否掉落奖励，若掉落，先读第一个池，若第一次池达到上限，则读第二个池，以此类推，直到所有达到上限后不再继续掉落；bRate=小怪被击杀后掉落buff概率；bPool=被击杀后掉buff池（不填表示无掉落），以及掉落数量上限（达到此上限值后，不会再继续掉落buff）；先按bRate概率判断是否掉落buff，若掉落，先读第一个池，若第一次池达到上限，则读第二个池，以此类推，直到所有达到上限后不再继续掉落；brPool=boss被击杀掉落奖励奖池；eBossPool=boss池（boss的属性也需要通过前面几个系数进行计算）；gPool=金币关卡池；
    lvList={
        {index=1,lv={1,1},eHpRate=1,eDmgRate=1,shootTimeRate=1,speedRate=1,killScore=1,fPool={"fp1","fp9","fp1","fp9","fp1","fp1"},rRate=0.1,rPool={{"rp1",3}},bRate=0.15,bPool={{"bp1",1}},brPool="rp2",eBossPool="ebp1",gPool=2},
        {index=2,lv={2,2},eHpRate=1,eDmgRate=1,shootTimeRate=1,speedRate=1,killScore=1,fPool={"fp2","fp10","fp2","fp10","fp2","fp2"},rRate=0.1,rPool={{"rp1",3}},bRate=0.15,bPool={{"bp1",2},{"bp2",2}},brPool="rp2",eBossPool="ebp2",gPool=2},
        {index=3,lv={3,3},eHpRate=1,eDmgRate=1,shootTimeRate=1,speedRate=1,killScore=1,fPool={"fp3","fp11","fp3","fp11","fp3","fp3"},rRate=0.1,rPool={{"rp1",2}},bRate=0.15,bPool={{"bp1",2},{"bp2",2}},brPool="rp2",eBossPool="ebp3",gPool=3},
        {index=4,lv={4,4},eHpRate=1,eDmgRate=1,shootTimeRate=1,speedRate=1,killScore=1,fPool={"fp4","fp12","fp4","fp12","fp4","fp4"},rRate=0.1,rPool={{"rp1",2}},bRate=0.15,bPool={{"bp1",1},{"bp2",2}},brPool="rp2",eBossPool="ebp4",gPool=4},
        {index=5,lv={5,5},eHpRate=1,eDmgRate=1,shootTimeRate=1,speedRate=1,killScore=1,fPool={"fp5","fp13","fp5","fp13","fp5","fp5"},rRate=0.1,rPool={{"rp1",1}},bRate=0.15,bPool={{"bp1",1},{"bp2",2}},brPool="rp2",eBossPool="ebp5",gPool=5},
        {index=6,lv={6,6},eHpRate=1,eDmgRate=1,shootTimeRate=1,speedRate=1,killScore=1,fPool={"fp6","fp14","fp6","fp14","fp6","fp6"},rRate=0.1,rPool={{"rp1",0}},bRate=0.15,bPool={{"bp1",1},{"bp2",1}},brPool="rp2",eBossPool="ebp6",gPool=1},
        {index=7,lv={7,7},eHpRate=1,eDmgRate=1,shootTimeRate=1,speedRate=1,killScore=1,fPool={"fp7","fp15","fp7","fp15","fp7","fp7"},rRate=0.1,rPool={{"rp1",0}},bRate=0.15,bPool={{"bp2",2}},brPool="rp2",eBossPool="ebp7",gPool=2},
        {index=8,lv={8,99999},eHpRate=1,eDmgRate=1,shootTimeRate=1,speedRate=1,killScore=1,fPool={"fp8","fp16","fp8","fp16","fp8","fp8"},rRate=0.1,rPool={{"rp1",0}},bRate=0.15,bPool={{"bp2",1}},eBossPool="ebp8",gPool=3},
    },
    --金币关卡：
    goldLvList={
                {
                        "         ",
                        "         ",
                        "    8    ",
                        "   8 8   ",
                        "  8 8 8  ",
                        " 8 8 8 8 ",
                        "         ",
                        "         ",
                        "         ",
                },
                {
                        "         ",
                        "  88 88  ",
                        " 8888888 ",
                        "  88888  ",
                        "   888   ",
                        "    8    ",
                        "         ",
                        "         ",
                        "         ",
                },
                {
                        "  88     ",
                        "   88    ",
                        "    88   ",
                        " 8   88  ",
                        "     88  ",
                        "    88   ",
                        "   88    ",
                        "  88   8 ",
                        "   88    ",
                },
                {
                        "    8    ",
                        "    8    ",
                        " 8888888 ",
                        " 8888888 ",
                        "  88888  ",
                        "   888   ",
                        "    8    ",
                        "         ",
                        "         ",
                },
                {
                        "    8    ",
                        "   8 8   ",
                        "  8 8 8  ",
                        "   888   ",
                        " 8888888 ",
                        "   888   ",
                        "  8 8 8  ",
                        "   8 8   ",
                        "    8    ",
                },
    },
    --阵型：enemyNums=敌人数量；ePool=敌人随机池；interval=阵型总时间（所有出怪时间+间隔时间）；fType=阵型类型；appearTime=每个敌人出现时间间隔（单位：秒）；sx=起始点x轴坐标；ex=终点x轴坐标；sxTb=起始点x轴坐标点（一组）；exTb=终点x轴坐标点（一组）；rxTb=偏移坐标范围；rSpeed=横向移动速度；
    formationList={
        ---一列敌机从{x}点出发，朝{y}点前进
        f1={enemyNums=2,ePool="ep1",interval=4.5,fType=1,appearTime=1.5,sx=320,ex=320},
        f2={enemyNums=2,ePool="ep2",interval=4.7,fType=1,appearTime=1.7,sx=100,ex=100},
        f3={enemyNums=3,ePool="ep3",interval=6.8,fType=1,appearTime=1.9,sx=320,ex=320},
        f4={enemyNums=3,ePool="ep4",interval=7.2,fType=1,appearTime=2.1,sx=100,ex=100},
        f5={enemyNums=4,ePool="ep5",interval=9.9,fType=1,appearTime=2.3,sx=320,ex=320},
        f6={enemyNums=4,ePool="ep6",interval=10.5,fType=1,appearTime=2.5,sx=100,ex=100},
        f7={enemyNums=5,ePool="ep7",interval=13.8,fType=1,appearTime=2.7,sx=320,ex=320},
        f8={enemyNums=5,ePool="ep8",interval=15,fType=1,appearTime=3,sx=100,ex=100},
        ---每个敌军在对应坐标点{x}出现，向{y}坐标前进
        f11={enemyNums=6,ePool="ep9",interval=6.25,fType=2,appearTime=0.65,sx=10,ex=640,sxTb={10,10,10,10,10,10},exTb={640,640,640,640,640,640}},
        f12={enemyNums=6,ePool="ep10",interval=6.1,fType=2,appearTime=0.62,sx=960,ex=640,sxTb={640,640,640,640,640,640},exTb={0,0,0,0,0,0}},
        f13={enemyNums=7,ePool="ep11",interval=6.54,fType=2,appearTime=0.59,sx=10,ex=640,sxTb={10,10,10,10,10,10,10},exTb={640,640,640,640,640,640,640}},
        f14={enemyNums=7,ePool="ep12",interval=6.36,fType=2,appearTime=0.56,sx=960,ex=640,sxTb={640,640,640,640,640,640,640},exTb={0,0,0,0,0,0,0}},
        f15={enemyNums=8,ePool="ep13",interval=6.71,fType=2,appearTime=0.53,sx=10,ex=640,sxTb={10,10,10,10,10,10,10,10},exTb={640,640,640,640,640,640,640,640}},
        f16={enemyNums=8,ePool="ep14",interval=6.5,fType=2,appearTime=0.5,sx=960,ex=640,sxTb={640,640,640,640,640,640,640,640},exTb={0,0,0,0,0,0,0,0}},
        f17={enemyNums=9,ePool="ep15",interval=6.76,fType=2,appearTime=0.47,sx=10,ex=640,sxTb={10,10,10,10,10,10,10,10,10},exTb={640,640,640,640,640,640,640,640,640}},
        f18={enemyNums=9,ePool="ep16",interval=6.52,fType=1,appearTime=0.44,sx=960,ex=640,sxTb={640,640,640,640,640,640,640,640,640},exTb={0,0,0,0,0,0,0,0,0}},
        ---在给定的坐标点中随机一个{x}坐标点出现，且在横向左右{y}范围内随机偏移（第二个参数表示在对应x轴坐标区间进行偏移）
        f21={enemyNums=3,ePool="ep17",interval=5.4,fType=3,appearTime=1.2,sx=0,ex=640,sxTb={213,426,639},rxTb={{63,363},{276,576},{335,635}},rSpeed=100},
        f22={enemyNums=3,ePool="ep18",interval=5.4,fType=3,appearTime=1.2,sx=0,ex=640,sxTb={213,426,639},rxTb={{63,363},{276,576},{335,635}},rSpeed=125},
        f23={enemyNums=4,ePool="ep19",interval=6.6,fType=3,appearTime=1.2,sx=0,ex=640,sxTb={160,320,480,640},rxTb={{10,310},{170,470},{330,630},{335,635}},rSpeed=150},
        f24={enemyNums=4,ePool="ep20",interval=6.6,fType=3,appearTime=1.2,sx=0,ex=640,sxTb={160,320,480,640},rxTb={{10,310},{170,470},{330,630},{335,635}},rSpeed=175},
        f25={enemyNums=5,ePool="ep21",interval=7.8,fType=3,appearTime=1.2,sx=0,ex=640,sxTb={128,256,384,512,640},rxTb={{5,305},{106,406},{234,534},{335,635},{335,635}},rSpeed=200},
        f26={enemyNums=5,ePool="ep22",interval=7.8,fType=3,appearTime=1.2,sx=0,ex=640,sxTb={128,256,384,512,640},rxTb={{5,305},{106,406},{234,534},{335,635},{335,635}},rSpeed=225},
        f27={enemyNums=6,ePool="ep23",interval=9,fType=3,appearTime=1.2,sx=0,ex=640,sxTb={106,212,318,424,530,636},rxTb={{5,305},{62,362},{168,468},{274,574},{335,635},{335,635}},rSpeed=250},
        f28={enemyNums=6,ePool="ep24",interval=9,fType=3,appearTime=1.2,sx=0,ex=640,sxTb={91,182,273,364,455,546},rxTb={{5,305},{32,332},{123,423},{214,514},{305,605},{335,635}},rSpeed=275},
    },
    --buff：bType=buff类型；bValue=效果参数；isDrop=达到最大拥有上限后，是否还会继续掉落此buff（1表示会继续掉落；0表示当持有buff达到limit值后，随机池中不会再掉落此buff）；limit=是否有拥有最大上限，达到最大持有上限后，就算继续拾取buff，也不会增加拥有数量。若不填，表示没有限制；
    buffList={
        ---接下来无敌{1}秒（被炮弹击中、碰到敌军战机，均不会扣血）
        b1={bType=1,bValue={5},isDrop=1,limit=3},
        ---造成伤害提升{1}%，持续{2}秒
        b2={bType=2,bValue={0.5,10},isDrop=1,limit=3},
        ---恢复{1}%血量
        b3={bType=3,bValue={0.5},isDrop=1},
        ---我方炮弹轨道+{1}
        b4={bType=4,bValue={1},isDrop=0,limit=4},
        ---我方炮弹发射速度提升（发射炮弹时间间隔*{1}）
        b5={bType=5,bValue={0.97},isDrop=0,limit=4},
    },
    --排行榜：index=索引；rank=名次范围；r=奖励内容；
    rankList={
        {index=1,rank={1,1},r={p={{p4202=5,index=1},{p4920=7,index=2},{p5803=5,index=3}}}},
        {index=2,rank={2,2},r={p={{p4202=4,index=1},{p4920=6,index=2},{p5803=4,index=3}}}},
        {index=3,rank={3,3},r={p={{p4202=3,index=1},{p4920=6,index=2},{p5803=4,index=3}}}},
        {index=4,rank={4,6},r={p={{p4202=2,index=1},{p4920=6,index=2},{p5803=3,index=3}}}},
        {index=5,rank={7,10},r={p={{p4202=2,index=1},{p4920=5,index=2},{p5803=3,index=3}}}},
        {index=6,rank={11,20},r={p={{p4202=1,index=1},{p4920=5,index=2},{p5803=2,index=3}}}},
        {index=7,rank={21,50},r={p={{p4202=1,index=1},{p4920=4,index=2},{p5803=2,index=3}}}},
        {index=8,rank={51,999},r={p={{p4202=1,index=1},{p4920=3,index=2},{p5803=1,index=3}}}},
    },
}
