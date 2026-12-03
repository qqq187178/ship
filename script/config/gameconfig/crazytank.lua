crazytankCfg={
    --活动显示排序（值越小，排序越靠前，新活动或配置，需要更小的值）
    sortId=-8,
    --前端版本（1=初版）
    version=1,
    --活动开启等级
    levelLimit=30,
    --玩法内最大等级
    maxlv=110,
    --玩法内等级提升需要经验
    exp={10,25,40,50,60,75,100,130,135,135,135,140,140,145,145,150,155,155,160,165,170,175,180,190,195,205,215,225,235,245,260,275,290,305,325,345,370,395,425,455,490,525,565,610,660,715,775,845,915,805,810,815,825,830,835,845,850,860,870,875,885,895,905,915,930,940,955,965,980,995,1010,1025,1040,1060,1080,1100,1120,1140,1160,1185,1210,1235,1265,1290,1325,1355,1385,1420,1460,1495,1540,1580,1625,1670,1720,1770,1825,1885,1940,2005,2070,2140,2210,2290,2370,2450,2540,2635,2730,2830},
    --加速卡道具加速时间（单位：秒）
    timeup={"p3",300},
    --角色基础属性（spd : 速度，hp : 生命，atk : 攻击，def : 防御，bs : 吸血，ca : 反击，da : 连击，dg : 闪避，cr : 暴击，vt : 击晕，abs : 忽视吸血，aca : 忽视反击，ada : 忽视连击，adg : 忽视闪避，acr : 忽视暴击，avt : 忽视击晕，cra : 暴虐，crb : 仁爱，spb : 泥泞，hpb : 禁疗，hpa : 回复，ata : 欺凌，pd : 掠财，mu : 角斗士）
    roleproperties={spd=0,hp=100,atk=15,def=5,bs=0,ca=0,da=0,dg=0,cr=0,vt=0,abs=0,aca=0,ada=0,adg=0,acr=0,avt=0,cra=0,crb=0,spb=0,hpb=0,hpa=0,ata=0,pd=0,mu=0},
    --战斗特效（bs : a吸血特效；ca : b反击特效；da : c连击特效；dg : d闪避特效；cr : e暴击特效；vt : f击晕特效；hpa : g回复；rag : 攻击有{0}概率对随机{1}个目标同时造成伤害，但伤害降低{2}%；fre : 攻击时有{0}的概率点燃敌人，使其{1}回合内每回合损失当前生命的{2}%，单次伤害不能超过宠物攻击的{3}%；slp : 攻击时有{0}的概率点燃敌人，使其{1}回合内每回合损失当前生命的{2}%，单次伤害不能超过宠物攻击的{3}%；spu : 攻击时有{1}%概率对目标身后的单位造成{0}%伤害；rtk : 攻击时有{0}%概率使目标的攻击力降低{1}%，持续{2}回合；reb : 反弹敌人普通攻击的伤害{0}%；fir : 优先攻击{0}目标,0是前排，1是后排）
    battleeffect={bs="a",ca="b",da="c",dg="d",cr="e",vt="f",hpa="g",rag="h",fre="i",slp="j",spu="k",rtk="l",reb="m",fir="n"},
    --最终伤害随机区间
    finaldmg={0.85,1.15},
    --战斗失败跳转(pvp之外的失败展示跳转)；funtion : 跳转功能（14主界面，12坐骑骑，4飞艇）
    battledefeat={{funtion=14}, {funtion=12},{funtion=4}},
    --宝箱最大等级
    maxboxlv=20,
    --速度属性限制（等级小于11，速度=20）
    spdlimit={11,20},
    --基础属性随机区间
    eqjq={0.95,1.05},
    --2级属性随机池
    eqt2={"bs","ca","da","dg","cr","vt"},
    --3级属性随机池
    eqt3={"abs","aca","ada","adg","acr","avt","hpa","ata"},
    --装备出售金币系数（装备等级*系数+品质等级）
    esg=10,
    --装备出售经验参数（品质+参数）
    ese=5,
    --挑战券掉落（基础概率，数量(大于该数后递减)，递减系数，保底概率）
    ct4={0.04,15,0.8,0.001},
    --每个道具底色（1-6=白绿蓝紫橙红）
    propBg={3,3,3,3,3,3},
    --初始宝箱数量
    csb=30,
    --每次开启宝箱数的条件（宝箱等级）
    kbt={1,6,9,11,15},
    --pvp挑战券初始值
    newpvpmumax=5,
    --pvp积分系数
    newpvpjf=30,
    --pvp刷新时间间隔（单位：秒）
    newRefreshCD=10,
    --pvp保护时间（单位：秒）
    newprotect=300,
    --飞艇解锁对应角色等级
    wingunlock=10,
    --初始拥有飞艇
    winginitial=1,
    --显示返利百分比(直接显示在%前的数值)
    fsw=1500,
    --坦克战斗力加成=积分*系数
    hbzl=0.0004,
    --坦克初始
    tankit=1,
    --坦克外观重复获得
    tankrepeat={p1=10},
    --活动相关道具
    acProps={crazytank={{p1=1,index=1},{p2=1,index=2},{p3=1,index=3},{p4=1,index=4},{p5=1,index=5},{p6=1,index=6}}},
    --pvp胜利奖励
    dfpvpreward={crazytank={{p5=1,index=1},{p2=500,index=2}}},
    --pvp挑战花费
    dfpvpcost={crazytank={{p4=1,index=1}}},
    --pvp刷新花费金币
    dfRefreshcost={u={{gems=10,index=1}}},
    --坦克外观重复获得
    tankrepeat={crazytank={{p1=10,index=1}}},
    --怪物形象输出：id=怪物形象ID；view=形象名；
    monsterview={
        {id=1,view="mons1"},
        {id=2,view="mons2"},
        {id=3,view="mons3"},
    },
    --冒险关卡：level=关卡（章节,关卡数）；view=怪物形象（对应坦克外观的坦克id）；re=关卡奖励；pole=主角；spd=速度；hp=生命；atk=攻击；def=防御；bs=吸血；ca=反击；da=连击；dg=闪避；cr=暴击；vt=击晕；abs=忽视吸血；aca=忽视反击；ada=忽视连击；adg=忽视闪避；acr=忽视暴击；avt=忽视击晕；cra=暴虐；crb=仁爱；spb=泥泞；hpb=禁疗；hpa=回复；ata=欺凌；pd=掠财；mu=角斗士；zl=推荐战力；
    levelPve={
        {level="1,1",view={20115},re={warTech ={{p3 =2,index=1}},crazytank={{p1=3,index=2},{p3=2,index=3}}},attr={{pole=1,spd=100,hp=810,atk=150,def=24.7,bs=0,ca=0,da=0,dg=0,cr=0,vt=0,abs=0,aca=0,ada=0,adg=0,acr=0,avt=0,cra=0,crb=0,spb=0,hpb=0,hpa=0,ata=0,pd=0,mu=0},{}},zl=820},
        {level="1,2",view={20115},re={warTech ={{p3 =2,index=1}},crazytank={{p1=3,index=2},{p3=2,index=3}}},attr={{pole=1,spd=120,hp=1620,atk=300,def=37.05,bs=0,ca=0,da=0,dg=0,cr=0,vt=0,abs=0,aca=0,ada=0,adg=0,acr=0,avt=0,cra=0,crb=0,spb=0,hpb=0,hpa=0,ata=0,pd=0,mu=0},{}},zl=1630},
        {level="1,3",view={20115},re={warTech ={{p3 =2,index=1}},crazytank={{p1=3,index=2},{p3=2,index=3}}},attr={{pole=1,spd=140,hp=2430,atk=450,def=49.4,bs=0,ca=0,da=0,dg=0,cr=0,vt=0,abs=0,aca=0,ada=0,adg=0,acr=0,avt=0,cra=0,crb=0,spb=0,hpb=0,hpa=0,ata=0,pd=0,mu=0},{}},zl=2441},
        {level="1,4",view={20115},re={warTech ={{p3 =2,index=1}},crazytank={{p1=3,index=2},{p3=2,index=3}}},attr={{pole=1,spd=160,hp=3240,atk=600,def=61.75,bs=0,ca=0,da=0,dg=0,cr=0,vt=0,abs=0,aca=0,ada=0,adg=0,acr=0,avt=0,cra=0,crb=0,spb=0,hpb=0,hpa=0,ata=0,pd=0,mu=0},{}},zl=3251},
        {level="1,5",view={20115},re={warTech ={{p3 =2,index=1}},crazytank={{p1=3,index=2},{p3=2,index=3}}},attr={{pole=1,spd=180,hp=4050,atk=750,def=74.1,bs=0,ca=0,da=0,dg=0,cr=0,vt=0,abs=0,aca=0,ada=0,adg=0,acr=0,avt=0,cra=0,crb=0,spb=0,hpb=0,hpa=0,ata=0,pd=0,mu=0},{}},zl=4061},
        {level="1,6",view={20115},re={warTech ={{p3 =2,index=1}},crazytank={{p1=3,index=2},{p3=2,index=3}}},attr={{pole=1,spd=193,hp=4860,atk=900,def=67.45,bs=0,ca=0.03,da=0,dg=0,cr=0,vt=0,abs=0,aca=0,ada=0,adg=0,acr=0,avt=0,cra=0,crb=0,spb=0,hpb=0,hpa=0,ata=0,pd=0,mu=0},{}},zl=4856},
        {level="1,7",view={20115},re={warTech ={{p3 =2,index=1}},crazytank={{p1=3,index=2},{p3=2,index=3}}},attr={{pole=1,spd=206,hp=5670,atk=1050,def=72.2,bs=0,ca=0.035,da=0.029,dg=0,cr=0,vt=0,abs=0,aca=0,ada=0,adg=0,acr=0,avt=0,cra=0,crb=0,spb=0,hpb=0,hpa=0,ata=0,pd=0,mu=0},{}},zl=5660},
        {level="1,8",view={20115},re={warTech ={{p3 =2,index=1}},crazytank={{p1=3,index=2},{p3=2,index=3}}},attr={{pole=1,spd=219,hp=6480,atk=1200,def=89.3,bs=0,ca=0.04,da=0.033,dg=0.04,cr=0,vt=0,abs=0,aca=0,ada=0,adg=0,acr=0,avt=0,cra=0,crb=0,spb=0,hpb=0,hpa=0,ata=0,pd=0,mu=0},{}},zl=6474},
        {level="1,9",view={20115},re={warTech ={{p3 =2,index=1}},crazytank={{p1=3,index=2},{p3=2,index=3}}},attr={{pole=1,spd=232,hp=7290,atk=1350,def=104.5,bs=0,ca=0.045,da=0.038,dg=0.045,cr=0.045,vt=0,abs=0,aca=0,ada=0,adg=0,acr=0,avt=0,cra=0,crb=0,spb=0,hpb=0,hpa=0,ata=0,pd=0,mu=0},{}},zl=7287},
        {level="1,10",view={20115},re={warTech ={{p3 =2,index=1}},crazytank={{p1=3,index=2},{p3=2,index=3}}},attr={{pole=1,spd=245,hp=8100,atk=1500,def=119.7,bs=0,ca=0.05,da=0.042,dg=0.05,cr=0.05,vt=0.05,abs=0,aca=0,ada=0,adg=0,acr=0,avt=0,cra=0,crb=0,spb=0,hpb=0,hpa=0,ata=0,pd=0,mu=0},{}},zl=8099},
        {level="2,1",view={20115},re={warTech ={{p3 =2,index=1}},crazytank={{p1=3,index=2},{p3=2,index=3}}},attr={{pole=1,spd=258,hp=9072,atk=1710,def=131.1,bs=0,ca=0.014,da=0.011,dg=0.014,cr=0.014,vt=0.014,abs=0,aca=0,ada=0,adg=0,acr=0,avt=0,cra=0,crb=0,spb=0,hpb=0,hpa=0,ata=0,pd=0,mu=0},{}},zl=9094},
        {level="2,2",view={20115},re={warTech ={{p3 =2,index=1}},crazytank={{p1=3,index=2},{p3=2,index=3}}},attr={{pole=1,spd=271,hp=10044,atk=1920,def=155.8,bs=0,ca=0.16,da=0.013,dg=0.015,cr=0.015,vt=0.015,abs=0,aca=0,ada=0,adg=0,acr=0,avt=0,cra=0,crb=0,spb=0,hpb=0,hpa=0,ata=0,pd=0,mu=0},{}},zl=10099},
        {level="2,3",view={20115},re={warTech ={{p3 =2,index=1}},crazytank={{p1=3,index=2},{p3=2,index=3}}},attr={{pole=1,spd=284,hp=11016,atk=2130,def=191.9,bs=0,ca=0.016,da=0.154,dg=0.016,cr=0.016,vt=0.016,abs=0,aca=0,ada=0,adg=0,acr=0,avt=0,cra=0,crb=0,spb=0,hpb=0,hpa=0,ata=0,pd=0,mu=0},{}},zl=11114},
        {level="2,4",view={20115},re={warTech ={{p3 =2,index=1}},crazytank={{p1=3,index=2},{p3=2,index=3}}},attr={{pole=1,spd=297,hp=11988,atk=2340,def=239.4,bs=0,ca=0.018,da=0.015,dg=0.17,cr=0.018,vt=0.018,abs=0,aca=0,ada=0,adg=0,acr=0,avt=0,cra=0,crb=0,spb=0,hpb=0,hpa=0,ata=0,pd=0,mu=0},{}},zl=12139},
        {level="2,5",view={20115},re={warTech ={{p3 =2,index=1}},crazytank={{p1=3,index=2},{p3=2,index=3}}},attr={{pole=1,spd=310,hp=12960,atk=2550,def=359.1,bs=0,ca=0.019,da=0.016,dg=0.019,cr=0.175,vt=0.019,abs=0,aca=0,ada=0,adg=0,acr=0,avt=0,cra=0,crb=0,spb=0,hpb=0,hpa=0,ata=0,pd=0,mu=0},{}},zl=13224},
        {level="2,6",view={20115},re={warTech ={{p3 =2,index=1}},crazytank={{p1=3,index=2},{p3=2,index=3}}},attr={{pole=1,spd=323,hp=13932,atk=2760,def=395.2,bs=0,ca=0.02,da=0.017,dg=0.02,cr=0.02,vt=0.18,abs=0,aca=0,ada=0,adg=0,acr=0,avt=0,cra=0,crb=0,spb=0,hpb=0,hpa=0,ata=0,pd=0,mu=0},{}},zl=14239},
        {level="2,7",view={20115},re={warTech ={{p3 =2,index=1}},crazytank={{p1=3,index=2},{p3=2,index=3}}},attr={{pole=1,spd=336,hp=14904,atk=2970,def=467.4,bs=0,ca=0.021,da=0.018,dg=0.021,cr=0.021,vt=0.021,abs=0,aca=0,ada=0,adg=0,acr=0,avt=0,cra=0,crb=0,spb=0,hpb=0,hpa=0,ata=0,pd=0,mu=0},{}},zl=15284},
        {level="2,8",view={20115},re={warTech ={{p3 =2,index=1}},crazytank={{p1=3,index=2},{p3=2,index=3}}},attr={{pole=1,spd=349,hp=15876,atk=3180,def=575.7,bs=0,ca=0.191,da=0.019,dg=0.023,cr=0.023,vt=0.023,abs=0,aca=0,ada=0,adg=0,acr=0,avt=0,cra=0,crb=0,spb=0,hpb=0,hpa=0,ata=0,pd=0,mu=0},{}},zl=16359},
        {level="2,9",view={20115},re={warTech ={{p3 =2,index=1}},crazytank={{p1=3,index=2},{p3=2,index=3}}},attr={{pole=1,spd=362,hp=16848,atk=3390,def=719.15,bs=0,ca=0.024,da=0.179,dg=0.024,cr=0.024,vt=0.024,abs=0,aca=0,ada=0,adg=0,acr=0,avt=0,cra=0,crb=0,spb=0,hpb=0,hpa=0,ata=0,pd=0,mu=0},{}},zl=17464},
        {level="2,10",view={20115},re={warTech ={{p3 =2,index=1}},crazytank={{p1=3,index=2},{p3=2,index=3}}},attr={{pole=1,spd=375,hp=17820,atk=3600,def=1079.2,bs=0.021,ca=0.025,da=0.021,dg=0.201,cr=0.025,vt=0.025,abs=0,aca=0,ada=0,adg=0,acr=0,avt=0,cra=0,crb=0,spb=0,hpb=0,hpa=0,ata=0,pd=0,mu=0},{}},zl=18749},
        {level="3,1",view={20115},re={warTech ={{p3 =2,index=1}},crazytank={{p1=4,index=2},{p3=2,index=3}}},attr={{pole=1,spd=388,hp=18792,atk=3810,def=982.3,bs=0.022,ca=0.026,da=0.022,dg=0.026,cr=0.306,vt=0.026,abs=0,aca=0,ada=0,adg=0,acr=0,avt=0,cra=0,crb=0,spb=0,hpb=0,hpa=0,ata=0,pd=0,mu=0},{}},zl=19653},
        {level="3,2",view={20115},re={warTech ={{p3 =2,index=1}},crazytank={{p1=4,index=2},{p3=2,index=3}}},attr={{pole=1,spd=401,hp=19764,atk=4020,def=1046.9,bs=0.023,ca=0.028,da=0.023,dg=0.028,cr=0.028,vt=0.311,abs=0,aca=0,ada=0,adg=0,acr=0,avt=0,cra=0,crb=0,spb=0,hpb=0,hpa=0,ata=0,pd=0,mu=0},{}},zl=20692},
        {level="3,3",view={20115},re={warTech ={{p3 =2,index=1}},crazytank={{p1=4,index=2},{p3=2,index=3}}},attr={{pole=1,spd=414,hp=20736,atk=4230,def=1187.5,bs=0.296,ca=0.029,da=0.024,dg=0.029,cr=0.029,vt=0.029,abs=0,aca=0,ada=0,adg=0,acr=0,avt=0,cra=0,crb=0,spb=0,hpb=0,hpa=0,ata=0,pd=0,mu=0},{}},zl=21794},
        {level="3,4",view={20115},re={warTech ={{p3 =2,index=1}},crazytank={{p1=4,index=2},{p3=2,index=3}}},attr={{pole=1,spd=427,hp=21708,atk=4440,def=1295.8,bs=0.025,ca=0.321,da=0.025,dg=0.03,cr=0.03,vt=0.03,abs=0,aca=0,ada=0,adg=0,acr=0,avt=0,cra=0,crb=0,spb=0,hpb=0,hpa=0,ata=0,pd=0,mu=0},{}},zl=22869},
        {level="3,5",view={20115},re={warTech ={{p3 =2,index=1}},crazytank={{p1=4,index=2},{p3=2,index=3}}},attr={{pole=1,spd=440,hp=22680,atk=4650,def=1501,bs=0.026,ca=0.031,da=0.304,dg=0.031,cr=0.031,vt=0.031,abs=0,aca=0,ada=0,adg=0,acr=0,avt=0,cra=0,crb=0,spb=0,hpb=0,hpa=0,ata=0,pd=0,mu=0},{}},zl=24025},
        {level="3,6",view={20115},re={warTech ={{p3 =2,index=1}},crazytank={{p1=4,index=2},{p3=2,index=3}}},attr={{pole=1,spd=453,hp=23652,atk=4860,def=1365.15,bs=0.027,ca=0.033,da=0.027,dg=0.331,cr=0.033,vt=0.033,abs=0,aca=0,ada=0,adg=0,acr=0,avt=0,cra=0,crb=0,spb=0,hpb=0,hpa=0,ata=0,pd=0,mu=0},{}},zl=24897},
        {level="3,7",view={20115},re={warTech ={{p3 =2,index=1}},crazytank={{p1=4,index=2},{p3=2,index=3}}},attr={{pole=1,spd=466,hp=24624,atk=5070,def=1455.4,bs=0.028,ca=0.034,da=0.028,dg=0.034,cr=0.336,vt=0.034,abs=0,aca=0,ada=0,adg=0,acr=0,avt=0,cra=0,crb=0,spb=0,hpb=0,hpa=0,ata=0,pd=0,mu=0},{}},zl=25957},
        {level="3,8",view={20115},re={warTech ={{p3 =2,index=1}},crazytank={{p1=4,index=2},{p3=2,index=3}}},attr={{pole=1,spd=479,hp=25596,atk=5280,def=1651.1,bs=0.029,ca=0.035,da=0.029,dg=0.035,cr=0.035,vt=0.341,abs=0,aca=0,ada=0,adg=0,acr=0,avt=0,cra=0,crb=0,spb=0,hpb=0,hpa=0,ata=0,pd=0,mu=0},{}},zl=27105},
        {level="3,9",view={20115},re={warTech ={{p3 =2,index=1}},crazytank={{p1=4,index=2},{p3=2,index=3}}},attr={{pole=1,spd=492,hp=26568,atk=5490,def=1801.2,bs=0.321,ca=0.036,da=0.03,dg=0.036,cr=0.036,vt=0.036,abs=0,aca=0,ada=0,adg=0,acr=0,avt=0,cra=0,crb=0,spb=0,hpb=0,hpa=0,ata=0,pd=0,mu=0},{}},zl=28216},
        {level="3,10",view={20115},re={warTech ={{p3 =2,index=1}},crazytank={{p1=4,index=2},{p3=2,index=3}}},attr={{pole=1,spd=505,hp=27540,atk=6420,def=2086.2,bs=0.031,ca=0.351,da=0.031,dg=0.038,cr=0.038,vt=0.038,abs=0.001,aca=0.001,ada=0.001,adg=0.001,acr=0.001,avt=0.001,cra=0,crb=0,spb=0,hpb=0,hpa=0,ata=0,pd=0,mu=0},{}},zl=30038},
        {level="3,11",view={20115},re={warTech ={{p3 =2,index=1}},crazytank={{p1=4,index=2},{p3=2,index=3}}},attr={{pole=1,spd=518,hp=28512,atk=5842,def=1898.1,bs=0.032,ca=0.039,da=0.329,dg=0.039,cr=0.039,vt=0.039,abs=0.074,aca=0.074,ada=0.074,adg=0.074,acr=0.074,avt=0.074,cra=0,crb=0,spb=0,hpb=0,hpa=0,ata=0,pd=0,mu=0},{}},zl=30210},
        {level="3,12",view={20115},re={warTech ={{p3 =2,index=1}},crazytank={{p1=4,index=2},{p3=2,index=3}}},attr={{pole=1,spd=531,hp=29484,atk=6227,def=2023.5,bs=0.033,ca=0.04,da=0.033,dg=0.361,cr=0.04,vt=0.04,abs=0.076,aca=0.076,ada=0.076,adg=0.076,acr=0.076,avt=0.076,cra=0,crb=0,spb=0,hpb=0,hpa=0,ata=0,pd=0,mu=0},{}},zl=31445},
        {level="3,13",view={20115},re={warTech ={{p3 =2,index=1}},crazytank={{p1=4,index=2},{p3=2,index=3}}},attr={{pole=1,spd=544,hp=30456,atk=7062,def=2295.2,bs=0.034,ca=0.041,da=0.034,dg=0.041,cr=0.366,vt=0.041,abs=0.079,aca=0.079,ada=0.079,adg=0.079,acr=0.079,avt=0.079,cra=0,crb=0,spb=0,hpb=0,hpa=0,ata=0,pd=0,mu=0},{}},zl=33177},
        {level="3,14",view={20115},re={warTech ={{p3 =2,index=1}},crazytank={{p1=4,index=2},{p3=2,index=3}}},attr={{pole=1,spd=557,hp=31428,atk=7704,def=2503.25,bs=0.035,ca=0.043,da=0.035,dg=0.043,cr=0.043,vt=0.371,abs=0.081,aca=0.081,ada=0.081,adg=0.081,acr=0.081,avt=0.081,cra=0,crb=0,spb=0,hpb=0,hpa=0,ata=0,pd=0,mu=0},{}},zl=34696},
        {level="3,15",view={20115},re={warTech ={{p3 =2,index=1}},crazytank={{p1=4,index=2},{p3=2,index=3}}},attr={{pole=1,spd=570,hp=32400,atk=8924,def=2900.35,bs=0.346,ca=0.044,da=0.037,dg=0.044,cr=0.044,vt=0.044,abs=0.083,aca=0.083,ada=0.083,adg=0.083,acr=0.083,avt=0.083,cra=0,crb=0,spb=0,hpb=0,hpa=0,ata=0,pd=0,mu=0},{}},zl=36853},
        {level="3,16",view={20115},re={warTech ={{p3 =2,index=1}},crazytank={{p1=4,index=2},{p3=2,index=3}}},attr={{pole=1,spd=583,hp=33372,atk=8121,def=2639.1,bs=0.038,ca=0.381,da=0.038,dg=0.045,cr=0.045,vt=0.045,abs=0.086,aca=0.086,ada=0.086,adg=0.086,acr=0.086,avt=0.086,cra=0,crb=0,spb=0,hpb=0,hpa=0,ata=0,pd=0,mu=0},{}},zl=36776},
        {level="3,17",view={20115},re={warTech ={{p3 =2,index=1}},crazytank={{p1=4,index=2},{p3=2,index=3}}},attr={{pole=1,spd=596,hp=34344,atk=8656,def=2812.95,bs=0.039,ca=0.047,da=0.354,dg=0.047,cr=0.047,vt=0.047,abs=0.088,aca=0.088,ada=0.088,adg=0.088,acr=0.088,avt=0.088,cra=0,crb=0,spb=0,hpb=0,hpa=0,ata=0,pd=0,mu=0},{}},zl=38177},
        {level="3,18",view={20115},re={warTech ={{p3 =2,index=1}},crazytank={{p1=4,index=2},{p3=2,index=3}}},attr={{pole=1,spd=609,hp=35316,atk=9816,def=3190.1,bs=0.04,ca=0.048,da=0.04,dg=0.391,cr=0.048,vt=0.048,abs=0.09,aca=0.09,ada=0.09,adg=0.09,acr=0.09,avt=0.09,cra=0,crb=0,spb=0,hpb=0,hpa=0,ata=0,pd=0,mu=0},{}},zl=40268},
        {level="3,19",view={20115},re={warTech ={{p3 =2,index=1}},crazytank={{p1=4,index=2},{p3=2,index=3}}},attr={{pole=1,spd=622,hp=36288,atk=10709,def=3479.85,bs=0.041,ca=0.049,da=0.041,dg=0.049,cr=0.396,vt=0.049,abs=0.093,aca=0.093,ada=0.093,adg=0.093,acr=0.093,avt=0.093,cra=0,crb=0,spb=0,hpb=0,hpa=0,ata=0,pd=0,mu=0},{}},zl=42064},
        {level="3,20",view={20115},re={warTech ={{p3 =2,index=1}},crazytank={{p1=4,index=2},{p3=2,index=3}}},attr={{pole=1,spd=635,hp=39412,atk=13645,def=3818,bs=0.042,ca=0.05,da=0.042,dg=0.05,cr=0.05,vt=0.401,abs=0.095,aca=0.095,ada=0.095,adg=0.095,acr=0.095,avt=0.095,cra=0,crb=0,spb=0,hpb=0,hpa=0,ata=0,pd=0,mu=0},{}},zl=47395},
        {level="4,1",view={20115},re={warTech ={{p3 =2,index=1}},crazytank={{p1=4,index=2},{p3=2,index=3}}},attr={{pole=1,spd=648,hp=36034,atk=11288,def=3861,bs=0.371,ca=0.052,da=0.043,dg=0.052,cr=0.052,vt=0.052,abs=0.098,aca=0.098,ada=0.098,adg=0.098,acr=0.098,avt=0.098,cra=0,crb=0,spb=0,hpb=0,hpa=0,ata=0,pd=0,mu=0},{}},zl=42652},
        {level="4,2",view={20115},re={warTech ={{p3 =2,index=1}},crazytank={{p1=4,index=2},{p3=2,index=3}}},attr={{pole=1,spd=661,hp=40538,atk=12032,def=4116,bs=0.044,ca=0.411,da=0.044,dg=0.053,cr=0.053,vt=0.053,abs=0.1,aca=0.1,ada=0.1,adg=0.1,acr=0.1,avt=0.1,cra=0,crb=0,spb=0,hpb=0,hpa=0,ata=0,pd=0,mu=0},{}},zl=47238},
        {level="4,3",view={20115},re={warTech ={{p3 =2,index=1}},crazytank={{p1=4,index=2},{p3=2,index=3}}},attr={{pole=1,spd=674,hp=45944,atk=12653,def=4328,bs=0.045,ca=0.054,da=0.379,dg=0.054,cr=0.054,vt=0.054,abs=0.102,aca=0.102,ada=0.102,adg=0.102,acr=0.102,avt=0.102,cra=0,crb=0,spb=0,hpb=0,hpa=0,ata=0,pd=0,mu=0},{}},zl=52437},
        {level="4,4",view={20115},re={warTech ={{p3 =2,index=1}},crazytank={{p1=4,index=2},{p3=2,index=3}}},attr={{pole=1,spd=687,hp=46844,atk=12901,def=4413,bs=0.046,ca=0.055,da=0.046,dg=0.421,cr=0.055,vt=0.055,abs=0.105,aca=0.105,ada=0.105,adg=0.105,acr=0.105,avt=0.105,cra=0,crb=0,spb=0,hpb=0,hpa=0,ata=0,pd=0,mu=0},{}},zl=53465},
        {level="4,5",view={20115},re={warTech ={{p3 =2,index=1}},crazytank={{p1=4,index=2},{p3=2,index=3}}},attr={{pole=1,spd=700,hp=47745,atk=13149,def=4498,bs=0.047,ca=0.057,da=0.047,dg=0.057,cr=0.426,vt=0.057,abs=0.107,aca=0.107,ada=0.107,adg=0.107,acr=0.107,avt=0.107,cra=0,crb=0,spb=0,hpb=0,hpa=0,ata=0,pd=0,mu=0},{}},zl=54493},
        {level="4,6",view={20115},re={warTech ={{p3 =2,index=1}},crazytank={{p1=4,index=2},{p3=2,index=3}}},attr={{pole=1,spd=713,hp=38196,atk=11965,def=4093,bs=0.048,ca=0.058,da=0.048,dg=0.058,cr=0.058,vt=0.431,abs=0.11,aca=0.11,ada=0.11,adg=0.11,acr=0.11,avt=0.11,cra=0,crb=0,spb=0,hpb=0,hpa=0,ata=0,pd=0,mu=0},{}},zl=45211},
        {level="4,7",view={20115},re={warTech ={{p3 =2,index=1}},crazytank={{p1=4,index=2},{p3=2,index=3}}},attr={{pole=1,spd=726,hp=42970,atk=12754,def=4363,bs=0.396,ca=0.059,da=0.049,dg=0.059,cr=0.059,vt=0.059,abs=0.112,aca=0.112,ada=0.112,adg=0.112,acr=0.112,avt=0.112,cra=0,crb=0,spb=0,hpb=0,hpa=0,ata=0,pd=0,mu=0},{}},zl=50072},
        {level="4,8",view={20115},re={warTech ={{p3 =2,index=1}},crazytank={{p1=4,index=2},{p3=2,index=3}}},attr={{pole=1,spd=739,hp=48700,atk=13412,def=4588,bs=0.05,ca=0.441,da=0.05,dg=0.06,cr=0.06,vt=0.06,abs=0.114,aca=0.114,ada=0.114,adg=0.114,acr=0.114,avt=0.114,cra=0,crb=0,spb=0,hpb=0,hpa=0,ata=0,pd=0,mu=0},{}},zl=55583},
        {level="4,9",view={20115},re={warTech ={{p3 =2,index=1}},crazytank={{p1=4,index=2},{p3=2,index=3}}},attr={{pole=1,spd=752,hp=49655,atk=13675,def=4678,bs=0.051,ca=0.062,da=0.404,dg=0.062,cr=0.062,vt=0.062,abs=0.117,aca=0.117,ada=0.117,adg=0.117,acr=0.117,avt=0.117,cra=0,crb=0,spb=0,hpb=0,hpa=0,ata=0,pd=0,mu=0},{}},zl=56673},
        {level="4,10",view={20115},re={warTech ={{p3 =2,index=1}},crazytank={{p1=4,index=2},{p3=2,index=3}}},attr={{pole=1,spd=765,hp=50609,atk=15331,def=4291,bs=0.052,ca=0.063,da=0.052,dg=0.451,cr=0.063,vt=0.063,abs=0.119,aca=0.119,ada=0.119,adg=0.119,acr=0.119,avt=0.119,cra=0,crb=0,spb=0,hpb=0,hpa=0,ata=0,pd=0,mu=0},{}},zl=58525},
        {level="4,11",view={20115},re={warTech ={{p3 =2,index=1}},crazytank={{p1=4,index=2},{p3=2,index=3}}},attr={{pole=1,spd=778,hp=40487,atk=12683,def=4339,bs=0.053,ca=0.064,da=0.053,dg=0.064,cr=0.456,vt=0.064,abs=0.121,aca=0.121,ada=0.121,adg=0.121,acr=0.121,avt=0.121,cra=0,crb=0,spb=0,hpb=0,hpa=0,ata=0,pd=0,mu=0},{}},zl=47924},
        {level="4,12",view={20115},re={warTech ={{p3 =2,index=1}},crazytank={{p1=4,index=2},{p3=2,index=3}}},attr={{pole=1,spd=791,hp=45548,atk=13520,def=4625,bs=0.054,ca=0.065,da=0.054,dg=0.065,cr=0.065,vt=0.461,abs=0.124,aca=0.124,ada=0.124,adg=0.124,acr=0.124,avt=0.124,cra=0,crb=0,spb=0,hpb=0,hpa=0,ata=0,pd=0,mu=0},{}},zl=53077},
        {level="4,13",view={20115},re={warTech ={{p3 =2,index=1}},crazytank={{p1=4,index=2},{p3=2,index=3}}},attr={{pole=1,spd=804,hp=51621,atk=14217,def=4863,bs=0.421,ca=0.067,da=0.055,dg=0.067,cr=0.067,vt=0.067,abs=0.126,aca=0.126,ada=0.126,adg=0.126,acr=0.126,avt=0.126,cra=0,crb=0,spb=0,hpb=0,hpa=0,ata=0,pd=0,mu=0},{}},zl=58917},
        {level="4,14",view={20115},re={warTech ={{p3 =2,index=1}},crazytank={{p1=4,index=2},{p3=2,index=3}}},attr={{pole=1,spd=817,hp=52633,atk=14495,def=4959,bs=0.056,ca=0.472,da=0.056,dg=0.068,cr=0.068,vt=0.068,abs=0.129,aca=0.129,ada=0.129,adg=0.129,acr=0.129,avt=0.129,cra=0,crb=0,spb=0,hpb=0,hpa=0,ata=0,pd=0,mu=0},{}},zl=60072},
        {level="4,15",view={20115},re={warTech ={{p3 =2,index=1}},crazytank={{p1=4,index=2},{p3=2,index=3}}},attr={{pole=1,spd=830,hp=53645,atk=14774,def=5054,bs=0.057,ca=0.069,da=0.429,dg=0.069,cr=0.069,vt=0.069,abs=0.131,aca=0.131,ada=0.131,adg=0.131,acr=0.131,avt=0.131,cra=0,crb=0,spb=0,hpb=0,hpa=0,ata=0,pd=0,mu=0},{}},zl=61227},
        {level="4,16",view={20115},re={warTech ={{p3 =2,index=1}},crazytank={{p1=4,index=2},{p3=2,index=3}}},attr={{pole=1,spd=843,hp=42916,atk=13444,def=4599,bs=0.058,ca=0.07,da=0.058,dg=0.482,cr=0.07,vt=0.07,abs=0.133,aca=0.133,ada=0.133,adg=0.133,acr=0.133,avt=0.133,cra=0,crb=0,spb=0,hpb=0,hpa=0,ata=0,pd=0,mu=0},{}},zl=50799},
        {level="4,17",view={20115},re={warTech ={{p3 =2,index=1}},crazytank={{p1=4,index=2},{p3=2,index=3}}},attr={{pole=1,spd=856,hp=48280,atk=14331,def=4902,bs=0.059,ca=0.072,da=0.059,dg=0.072,cr=0.487,vt=0.072,abs=0.136,aca=0.136,ada=0.136,adg=0.136,acr=0.136,avt=0.136,cra=0,crb=0,spb=0,hpb=0,hpa=0,ata=0,pd=0,mu=0},{}},zl=56260},
        {level="4,18",view={20115},re={warTech ={{p3 =2,index=1}},crazytank={{p1=4,index=2},{p3=2,index=3}}},attr={{pole=1,spd=869,hp=54718,atk=15070,def=5155,bs=0.06,ca=0.073,da=0.06,dg=0.073,cr=0.073,vt=0.492,abs=0.138,aca=0.138,ada=0.138,adg=0.138,acr=0.138,avt=0.138,cra=0,crb=0,spb=0,hpb=0,hpa=0,ata=0,pd=0,mu=0},{}},zl=62452},
        {level="4,19",view={20115},re={warTech ={{p3 =2,index=1}},crazytank={{p1=4,index=2},{p3=2,index=3}}},attr={{pole=1,spd=882,hp=55791,atk=15365,def=5256,bs=0.446,ca=0.074,da=0.062,dg=0.074,cr=0.074,vt=0.074,abs=0.14,aca=0.14,ada=0.14,adg=0.14,acr=0.14,avt=0.14,cra=0,crb=0,spb=0,hpb=0,hpa=0,ata=0,pd=0,mu=0},{}},zl=63676},
        {level="4,20",view={20115},re={warTech ={{p3 =2,index=1}},crazytank={{p1=4,index=2},{p3=2,index=3}}},attr={{pole=1,spd=895,hp=60418,atk=17227,def=4821,bs=0.063,ca=0.502,da=0.063,dg=0.075,cr=0.075,vt=0.075,abs=0.143,aca=0.143,ada=0.143,adg=0.143,acr=0.143,avt=0.143,cra=0,crb=0,spb=0,hpb=0,hpa=0,ata=0,pd=0,mu=0},{}},zl=68721},
        {level="5,1",view={20115},re={warTech ={{p3 =2,index=1}},crazytank={{p1=5,index=2},{p3=2,index=3}}},attr={{pole=1,spd=908,hp=48334,atk=14251,def=4875,bs=0.064,ca=0.077,da=0.454,dg=0.077,cr=0.077,vt=0.077,abs=0.145,aca=0.145,ada=0.145,adg=0.145,acr=0.145,avt=0.145,cra=0,crb=0,spb=0,hpb=0,hpa=0,ata=0,pd=0,mu=0},{}},zl=56216},
        {level="5,2",view={20115},re={warTech ={{p3 =2,index=1}},crazytank={{p1=5,index=2},{p3=2,index=3}}},attr={{pole=1,spd=921,hp=54376,atk=15191,def=5197,bs=0.065,ca=0.078,da=0.065,dg=0.512,cr=0.078,vt=0.078,abs=0.148,aca=0.148,ada=0.148,adg=0.148,acr=0.148,avt=0.148,cra=0,crb=0,spb=0,hpb=0,hpa=0,ata=0,pd=0,mu=0},{}},zl=62303},
        {level="5,3",view={20115},re={warTech ={{p3 =2,index=1}},crazytank={{p1=5,index=2},{p3=2,index=3}}},attr={{pole=1,spd=934,hp=61021,atk=15817,def=5411,bs=0.066,ca=0.079,da=0.066,dg=0.079,cr=0.517,vt=0.079,abs=0.15,aca=0.15,ada=0.15,adg=0.15,acr=0.15,avt=0.15,cra=0,crb=0,spb=0,hpb=0,hpa=0,ata=0,pd=0,mu=0},{}},zl=68540},
        {level="5,4",view={20115},re={warTech ={{p3 =2,index=1}},crazytank={{p1=5,index=2},{p3=2,index=3}}},attr={{pole=1,spd=947,hp=62230,atk=16130,def=5518,bs=0.067,ca=0.08,da=0.067,dg=0.08,cr=0.08,vt=0.522,abs=0.152,aca=0.152,ada=0.152,adg=0.152,acr=0.152,avt=0.152,cra=0,crb=0,spb=0,hpb=0,hpa=0,ata=0,pd=0,mu=0},{}},zl=69898},
        {level="5,5",view={20115},re={warTech ={{p3 =2,index=1}},crazytank={{p1=5,index=2},{p3=2,index=3}}},attr={{pole=1,spd=960,hp=63438,atk=16444,def=5625,bs=0.471,ca=0.082,da=0.068,dg=0.082,cr=0.082,vt=0.082,abs=0.155,aca=0.155,ada=0.155,adg=0.155,acr=0.155,avt=0.155,cra=0,crb=0,spb=0,hpb=0,hpa=0,ata=0,pd=0,mu=0},{}},zl=71255},
        {level="5,6",view={20115},re={warTech ={{p3 =2,index=1}},crazytank={{p1=5,index=2},{p3=2,index=3}}},attr={{pole=1,spd=973,hp=50750,atk=14964,def=5119,bs=0.069,ca=0.532,da=0.069,dg=0.083,cr=0.083,vt=0.083,abs=0.157,aca=0.157,ada=0.157,adg=0.157,acr=0.157,avt=0.157,cra=0,crb=0,spb=0,hpb=0,hpa=0,ata=0,pd=0,mu=0},{}},zl=59027},
        {level="5,7",view={20115},re={warTech ={{p3 =2,index=1}},crazytank={{p1=5,index=2},{p3=2,index=3}}},attr={{pole=1,spd=986,hp=57094,atk=15950,def=5456,bs=0.07,ca=0.084,da=0.479,dg=0.084,cr=0.084,vt=0.084,abs=0.16,aca=0.16,ada=0.16,adg=0.16,acr=0.16,avt=0.16,cra=0,crb=0,spb=0,hpb=0,hpa=0,ata=0,pd=0,mu=0},{}},zl=65416},
        {level="5,8",view={20115},re={warTech ={{p3 =2,index=1}},crazytank={{p1=5,index=2},{p3=2,index=3}}},attr={{pole=1,spd=999,hp=64073,atk=16608,def=5681,bs=0.071,ca=0.085,da=0.071,dg=0.542,cr=0.085,vt=0.085,abs=0.162,aca=0.162,ada=0.162,adg=0.162,acr=0.162,avt=0.162,cra=0,crb=0,spb=0,hpb=0,hpa=0,ata=0,pd=0,mu=0},{}},zl=71968},
        {level="5,9",view={20115},re={warTech ={{p3 =2,index=1}},crazytank={{p1=5,index=2},{p3=2,index=3}}},attr={{pole=1,spd=1012,hp=65342,atk=16937,def=5794,bs=0.072,ca=0.087,da=0.072,dg=0.087,cr=0.547,vt=0.087,abs=0.164,aca=0.164,ada=0.164,adg=0.164,acr=0.164,avt=0.164,cra=0,crb=0,spb=0,hpb=0,hpa=0,ata=0,pd=0,mu=0},{}},zl=73394},
        {level="5,10",view={20115},re={warTech ={{p3 =2,index=1}},crazytank={{p1=5,index=2},{p3=2,index=3}}},attr={{pole=1,spd=1025,hp=66610,atk=18992,def=5315,bs=0.073,ca=0.088,da=0.073,dg=0.088,cr=0.088,vt=0.552,abs=0.167,aca=0.167,ada=0.167,adg=0.167,acr=0.167,avt=0.167,cra=0,crb=0,spb=0,hpb=0,hpa=0,ata=0,pd=0,mu=0},{}},zl=75764},
        {level="5,11",view={20115},re={warTech ={{p3 =2,index=1}},crazytank={{p1=5,index=2},{p3=2,index=3}}},attr={{pole=1,spd=1038,hp=53288,atk=15712,def=5375,bs=0.496,ca=0.089,da=0.074,dg=0.089,cr=0.089,vt=0.089,abs=0.169,aca=0.169,ada=0.169,adg=0.169,acr=0.169,avt=0.169,cra=0,crb=0,spb=0,hpb=0,hpa=0,ata=0,pd=0,mu=0},{}},zl=61979},
        {level="5,12",view={20115},re={warTech ={{p3 =2,index=1}},crazytank={{p1=5,index=2},{p3=2,index=3}}},attr={{pole=1,spd=1051,hp=59948,atk=16748,def=5729,bs=0.075,ca=0.562,da=0.075,dg=0.091,cr=0.091,vt=0.091,abs=0.171,aca=0.171,ada=0.171,adg=0.171,acr=0.171,avt=0.171,cra=0,crb=0,spb=0,hpb=0,hpa=0,ata=0,pd=0,mu=0},{}},zl=68687},
        {level="5,13",view={20115},re={warTech ={{p3 =2,index=1}},crazytank={{p1=5,index=2},{p3=2,index=3}}},attr={{pole=1,spd=1064,hp=67275,atk=17439,def=5965,bs=0.076,ca=0.092,da=0.505,dg=0.092,cr=0.092,vt=0.092,abs=0.174,aca=0.174,ada=0.174,adg=0.174,acr=0.174,avt=0.174,cra=0,crb=0,spb=0,hpb=0,hpa=0,ata=0,pd=0,mu=0},{}},zl=75565},
        {level="5,14",view={20115},re={warTech ={{p3 =2,index=1}},crazytank={{p1=5,index=2},{p3=2,index=3}}},attr={{pole=1,spd=1077,hp=68607,atk=17784,def=6084,bs=0.077,ca=0.093,da=0.077,dg=0.572,cr=0.093,vt=0.093,abs=0.176,aca=0.176,ada=0.176,adg=0.176,acr=0.176,avt=0.176,cra=0,crb=0,spb=0,hpb=0,hpa=0,ata=0,pd=0,mu=0},{}},zl=77062},
        {level="5,15",view={20115},re={warTech ={{p3 =2,index=1}},crazytank={{p1=5,index=2},{p3=2,index=3}}},attr={{pole=1,spd=1090,hp=69940,atk=18129,def=6202,bs=0.078,ca=0.094,da=0.078,dg=0.094,cr=0.577,vt=0.094,abs=0.179,aca=0.179,ada=0.179,adg=0.179,acr=0.179,avt=0.179,cra=0,crb=0,spb=0,hpb=0,hpa=0,ata=0,pd=0,mu=0},{}},zl=78559},
        {level="5,16",view={20115},re={warTech ={{p3 =2,index=1}},crazytank={{p1=5,index=2},{p3=2,index=3}}},attr={{pole=1,spd=1103,hp=55952,atk=16498,def=5644,bs=0.079,ca=0.096,da=0.079,dg=0.096,cr=0.096,vt=0.582,abs=0.181,aca=0.181,ada=0.181,adg=0.181,acr=0.181,avt=0.181,cra=0,crb=0,spb=0,hpb=0,hpa=0,ata=0,pd=0,mu=0},{}},zl=65078},
        {level="5,17",view={20115},re={warTech ={{p3 =2,index=1}},crazytank={{p1=5,index=2},{p3=2,index=3}}},attr={{pole=1,spd=1116,hp=62945,atk=17585,def=6016,bs=0.521,ca=0.097,da=0.08,dg=0.097,cr=0.097,vt=0.097,abs=0.183,aca=0.183,ada=0.183,adg=0.183,acr=0.183,avt=0.183,cra=0,crb=0,spb=0,hpb=0,hpa=0,ata=0,pd=0,mu=0},{}},zl=72121},
        {level="5,18",view={20115},re={warTech ={{p3 =2,index=1}},crazytank={{p1=5,index=2},{p3=2,index=3}}},attr={{pole=1,spd=1129,hp=70639,atk=18311,def=6264,bs=0.081,ca=0.592,da=0.081,dg=0.098,cr=0.098,vt=0.098,abs=0.186,aca=0.186,ada=0.186,adg=0.186,acr=0.186,avt=0.186,cra=0,crb=0,spb=0,hpb=0,hpa=0,ata=0,pd=0,mu=0},{}},zl=79345},
        {level="5,19",view={20115},re={warTech ={{p3 =2,index=1}},crazytank={{p1=5,index=2},{p3=2,index=3}}},attr={{pole=1,spd=1142,hp=72038,atk=18673,def=6388,bs=0.082,ca=0.099,da=0.53,dg=0.099,cr=0.099,vt=0.099,abs=0.188,aca=0.188,ada=0.188,adg=0.188,acr=0.188,avt=0.188,cra=0,crb=0,spb=0,hpb=0,hpa=0,ata=0,pd=0,mu=0},{}},zl=80915},
        {level="5,20",view={20115},re={warTech ={{p3 =2,index=1}},crazytank={{p1=5,index=2},{p3=2,index=3}}},attr={{pole=1,spd=1155,hp=73437,atk=20939,def=5860,bs=0.083,ca=0.101,da=0.083,dg=0.602,cr=0.101,vt=0.101,abs=0.19,aca=0.19,ada=0.19,adg=0.19,acr=0.19,avt=0.19,cra=0,crb=0,spb=0,hpb=0,hpa=0,ata=0,pd=0,mu=0},{}},zl=83530},
        {level="6,1",view={20115},re={warTech ={{p3 =2,index=1}},crazytank={{p1=5,index=2},{p3=2,index=3}}},attr={{pole=1,spd=1168,hp=58749,atk=17322,def=5926,bs=0.025,ca=0.03,da=0.025,dg=0.03,cr=0.182,vt=0.03,abs=0.057,aca=0.057,ada=0.057,adg=0.057,acr=0.057,avt=0.057,cra=0,crb=0,spb=0,hpb=0,hpa=0,ata=0,pd=0,mu=0},{}},zl=68330},
        {level="6,2",view={20115},re={warTech ={{p3 =2,index=1}},crazytank={{p1=5,index=2},{p3=2,index=3}}},attr={{pole=1,spd=1181,hp=66093,atk=18465,def=6317,bs=0.026,ca=0.031,da=0.026,dg=0.031,cr=0.031,vt=0.185,abs=0.058,aca=0.058,ada=0.058,adg=0.058,acr=0.058,avt=0.058,cra=0,crb=0,spb=0,hpb=0,hpa=0,ata=0,pd=0,mu=0},{}},zl=75729},
        {level="6,3",view={20115},re={warTech ={{p3 =2,index=1}},crazytank={{p1=5,index=2},{p3=2,index=3}}},attr={{pole=1,spd=1194,hp=73657,atk=19093,def=6531,bs=0.166,ca=0.031,da=0.026,dg=0.031,cr=0.031,vt=0.031,abs=0.06,aca=0.06,ada=0.06,adg=0.06,acr=0.06,avt=0.06,cra=0,crb=0,spb=0,hpb=0,hpa=0,ata=0,pd=0,mu=0},{}},zl=82734},
        {level="6,4",view={20115},re={warTech ={{p3 =2,index=1}},crazytank={{p1=5,index=2},{p3=2,index=3}}},attr={{pole=1,spd=1207,hp=73877,atk=19150,def=6551,bs=0.027,ca=0.191,da=0.027,dg=0.032,cr=0.032,vt=0.032,abs=0.061,aca=0.061,ada=0.061,adg=0.061,acr=0.061,avt=0.061,cra=0,crb=0,spb=0,hpb=0,hpa=0,ata=0,pd=0,mu=0},{}},zl=82981},
        {level="6,5",view={20115},re={warTech ={{p3 =2,index=1}},crazytank={{p1=5,index=2},{p3=2,index=3}}},attr={{pole=1,spd=1220,hp=74171,atk=19226,def=6577,bs=0.027,ca=0.033,da=0.172,dg=0.033,cr=0.033,vt=0.033,abs=0.062,aca=0.062,ada=0.062,adg=0.062,acr=0.062,avt=0.062,cra=0,crb=0,spb=0,hpb=0,hpa=0,ata=0,pd=0,mu=0},{}},zl=83311},
        {level="6,6",view={20115},re={warTech ={{p3 =2,index=1}},crazytank={{p1=5,index=2},{p3=2,index=3}}},attr={{pole=1,spd=1233,hp=59336,atk=17496,def=5985,bs=0.028,ca=0.033,da=0.028,dg=0.197,cr=0.033,vt=0.033,abs=0.064,aca=0.064,ada=0.064,adg=0.064,acr=0.064,avt=0.064,cra=0,crb=0,spb=0,hpb=0,hpa=0,ata=0,pd=0,mu=0},{}},zl=69014},
        {level="6,7",view={20115},re={warTech ={{p3 =2,index=1}},crazytank={{p1=5,index=2},{p3=2,index=3}}},attr={{pole=1,spd=1246,hp=66753,atk=18649,def=6380,bs=0.028,ca=0.034,da=0.028,dg=0.034,cr=0.2,vt=0.034,abs=0.065,aca=0.065,ada=0.065,adg=0.065,acr=0.065,avt=0.065,cra=0,crb=0,spb=0,hpb=0,hpa=0,ata=0,pd=0,mu=0},{}},zl=76485},
        {level="6,8",view={20115},re={warTech ={{p3 =2,index=1}},crazytank={{p1=5,index=2},{p3=2,index=3}}},attr={{pole=1,spd=1259,hp=74392,atk=19284,def=6597,bs=0.029,ca=0.035,da=0.029,dg=0.035,cr=0.035,vt=0.204,abs=0.066,aca=0.066,ada=0.066,adg=0.066,acr=0.066,avt=0.066,cra=0,crb=0,spb=0,hpb=0,hpa=0,ata=0,pd=0,mu=0},{}},zl=83560},
        {level="6,9",view={20115},re={warTech ={{p3 =2,index=1}},crazytank={{p1=5,index=2},{p3=2,index=3}}},attr={{pole=1,spd=1272,hp=74615,atk=19341,def=6616,bs=0.182,ca=0.035,da=0.029,dg=0.035,cr=0.035,vt=0.035,abs=0.067,aca=0.067,ada=0.067,adg=0.067,acr=0.067,avt=0.067,cra=0,crb=0,spb=0,hpb=0,hpa=0,ata=0,pd=0,mu=0},{}},zl=83810},
        {level="6,10",view={20115},re={warTech ={{p3 =2,index=1}},crazytank={{p1=5,index=2},{p3=2,index=3}}},attr={{pole=1,spd=1285,hp=74912,atk=21359,def=5978,bs=0.03,ca=0.21,da=0.03,dg=0.036,cr=0.036,vt=0.036,abs=0.069,aca=0.069,ada=0.069,adg=0.069,acr=0.069,avt=0.069,cra=0,crb=0,spb=0,hpb=0,hpa=0,ata=0,pd=0,mu=0},{}},zl=85207},
        {level="6,11",view={20115},re={warTech ={{p3 =2,index=1}},crazytank={{p1=5,index=2},{p3=2,index=3}}},attr={{pole=1,spd=1298,hp=59929,atk=17671,def=6045,bs=0.03,ca=0.037,da=0.188,dg=0.037,cr=0.037,vt=0.037,abs=0.07,aca=0.07,ada=0.07,adg=0.07,acr=0.07,avt=0.07,cra=0,crb=0,spb=0,hpb=0,hpa=0,ata=0,pd=0,mu=0},{}},zl=69704},
        {level="6,12",view={20115},re={warTech ={{p3 =2,index=1}},crazytank={{p1=5,index=2},{p3=2,index=3}}},attr={{pole=1,spd=1311,hp=67420,atk=18836,def=6443,bs=0.031,ca=0.037,da=0.031,dg=0.217,cr=0.037,vt=0.037,abs=0.071,aca=0.071,ada=0.071,adg=0.071,acr=0.071,avt=0.071,cra=0,crb=0,spb=0,hpb=0,hpa=0,ata=0,pd=0,mu=0},{}},zl=77249},
        {level="6,13",view={20115},re={warTech ={{p3 =2,index=1}},crazytank={{p1=5,index=2},{p3=2,index=3}}},attr={{pole=1,spd=1324,hp=75136,atk=19477,def=6663,bs=0.032,ca=0.038,da=0.032,dg=0.038,cr=0.22,vt=0.038,abs=0.072,aca=0.072,ada=0.072,adg=0.072,acr=0.072,avt=0.072,cra=0,crb=0,spb=0,hpb=0,hpa=0,ata=0,pd=0,mu=0},{}},zl=84396},
        {level="6,14",view={20115},re={warTech ={{p3 =2,index=1}},crazytank={{p1=5,index=2},{p3=2,index=3}}},attr={{pole=1,spd=1337,hp=75361,atk=19535,def=6683,bs=0.032,ca=0.039,da=0.032,dg=0.039,cr=0.039,vt=0.223,abs=0.074,aca=0.074,ada=0.074,adg=0.074,acr=0.074,avt=0.074,cra=0,crb=0,spb=0,hpb=0,hpa=0,ata=0,pd=0,mu=0},{}},zl=84649},
        {level="6,15",view={20115},re={warTech ={{p3 =2,index=1}},crazytank={{p1=5,index=2},{p3=2,index=3}}},attr={{pole=1,spd=1350,hp=75661,atk=19613,def=6709,bs=0.199,ca=0.039,da=0.033,dg=0.039,cr=0.039,vt=0.039,abs=0.075,aca=0.075,ada=0.075,adg=0.075,acr=0.075,avt=0.075,cra=0,crb=0,spb=0,hpb=0,hpa=0,ata=0,pd=0,mu=0},{}},zl=84985},
        {level="6,16",view={20115},re={warTech ={{p3 =2,index=1}},crazytank={{p1=5,index=2},{p3=2,index=3}}},attr={{pole=1,spd=1363,hp=60528,atk=17847,def=6105,bs=0.033,ca=0.23,da=0.033,dg=0.04,cr=0.04,vt=0.04,abs=0.077,aca=0.077,ada=0.077,adg=0.077,acr=0.077,avt=0.077,cra=0,crb=0,spb=0,hpb=0,hpa=0,ata=0,pd=0,mu=0},{}},zl=70400},
        {level="6,17",view={20115},re={warTech ={{p3 =2,index=1}},crazytank={{p1=5,index=2},{p3=2,index=3}}},attr={{pole=1,spd=1376,hp=68094,atk=19024,def=6508,bs=0.034,ca=0.041,da=0.205,dg=0.041,cr=0.041,vt=0.041,abs=0.078,aca=0.078,ada=0.078,adg=0.078,acr=0.078,avt=0.078,cra=0,crb=0,spb=0,hpb=0,hpa=0,ata=0,pd=0,mu=0},{}},zl=78021},
        {level="6,18",view={20115},re={warTech ={{p3 =2,index=1}},crazytank={{p1=5,index=2},{p3=2,index=3}}},attr={{pole=1,spd=1389,hp=75888,atk=19671,def=6729,bs=0.034,ca=0.042,da=0.034,dg=0.237,cr=0.042,vt=0.042,abs=0.079,aca=0.079,ada=0.079,adg=0.079,acr=0.079,avt=0.079,cra=0,crb=0,spb=0,hpb=0,hpa=0,ata=0,pd=0,mu=0},{}},zl=85240},
        {level="6,19",view={20115},re={warTech ={{p3 =2,index=1}},crazytank={{p1=5,index=2},{p3=2,index=3}}},attr={{pole=1,spd=1402,hp=76114,atk=19730,def=6749,bs=0.035,ca=0.042,da=0.035,dg=0.042,cr=0.24,vt=0.042,abs=0.081,aca=0.081,ada=0.081,adg=0.081,acr=0.081,avt=0.081,cra=0,crb=0,spb=0,hpb=0,hpa=0,ata=0,pd=0,mu=0},{}},zl=85494},
        {level="6,20",view={20115},re={warTech ={{p3 =2,index=1}},crazytank={{p1=5,index=2},{p3=2,index=3}}},attr={{pole=1,spd=1415,hp=80200,atk=21789,def=6098,bs=0.036,ca=0.043,da=0.036,dg=0.043,cr=0.043,vt=0.244,abs=0.082,aca=0.082,ada=0.082,adg=0.082,acr=0.082,avt=0.082,cra=0,crb=0,spb=0,hpb=0,hpa=0,ata=0,pd=0,mu=0},{}},zl=90072},
        {level="7,1",view={20115},re={warTech ={{p3 =2,index=1}},crazytank={{p1=6,index=2},{p3=2,index=3}}},attr={{pole=1,spd=1428,hp=64159,atk=18026,def=6166,bs=0.217,ca=0.044,da=0.036,dg=0.044,cr=0.044,vt=0.044,abs=0.084,aca=0.084,ada=0.084,adg=0.084,acr=0.084,avt=0.084,cra=0,crb=0,spb=0,hpb=0,hpa=0,ata=0,pd=0,mu=0},{}},zl=73625},
        {level="7,2",view={20115},re={warTech ={{p3 =2,index=1}},crazytank={{p1=6,index=2},{p3=2,index=3}}},attr={{pole=1,spd=1441,hp=72179,atk=19214,def=6573,bs=0.037,ca=0.251,da=0.037,dg=0.045,cr=0.045,vt=0.045,abs=0.085,aca=0.085,ada=0.085,adg=0.085,acr=0.085,avt=0.085,cra=0,crb=0,spb=0,hpb=0,hpa=0,ata=0,pd=0,mu=0},{}},zl=81638},
        {level="7,3",view={20115},re={warTech ={{p3 =2,index=1}},crazytank={{p1=6,index=2},{p3=2,index=3}}},attr={{pole=1,spd=1454,hp=81001,atk=19868,def=6797,bs=0.037,ca=0.045,da=0.223,dg=0.045,cr=0.045,vt=0.045,abs=0.086,aca=0.086,ada=0.086,adg=0.086,acr=0.086,avt=0.086,cra=0,crb=0,spb=0,hpb=0,hpa=0,ata=0,pd=0,mu=0},{}},zl=89721},
        {level="7,4",view={20115},re={warTech ={{p3 =2,index=1}},crazytank={{p1=6,index=2},{p3=2,index=3}}},attr={{pole=1,spd=1467,hp=82605,atk=19928,def=6817,bs=0.038,ca=0.046,da=0.038,dg=0.258,cr=0.046,vt=0.046,abs=0.088,aca=0.088,ada=0.088,adg=0.088,acr=0.088,avt=0.088,cra=0,crb=0,spb=0,hpb=0,hpa=0,ata=0,pd=0,mu=0},{}},zl=91125},
        {level="7,5",view={20115},re={warTech ={{p3 =2,index=1}},crazytank={{p1=6,index=2},{p3=2,index=3}}},attr={{pole=1,spd=1480,hp=84209,atk=20007,def=6844,bs=0.039,ca=0.047,da=0.039,dg=0.047,cr=0.262,vt=0.047,abs=0.09,aca=0.09,ada=0.09,adg=0.09,acr=0.09,avt=0.09,cra=0,crb=0,spb=0,hpb=0,hpa=0,ata=0,pd=0,mu=0},{}},zl=92550},
        {level="7,6",view={20115},re={warTech ={{p3 =2,index=1}},crazytank={{p1=6,index=2},{p3=2,index=3}}},attr={{pole=1,spd=1493,hp=67367,atk=18206,def=6228,bs=0.04,ca=0.048,da=0.04,dg=0.048,cr=0.048,vt=0.265,abs=0.091,aca=0.091,ada=0.091,adg=0.091,acr=0.091,avt=0.091,cra=0,crb=0,spb=0,hpb=0,hpa=0,ata=0,pd=0,mu=0},{}},zl=76500},
        {level="7,7",view={20115},re={warTech ={{p3 =2,index=1}},crazytank={{p1=6,index=2},{p3=2,index=3}}},attr={{pole=1,spd=1506,hp=75788,atk=19407,def=6639,bs=0.235,ca=0.049,da=0.04,dg=0.049,cr=0.049,vt=0.049,abs=0.093,aca=0.093,ada=0.093,adg=0.093,acr=0.093,avt=0.093,cra=0,crb=0,spb=0,hpb=0,hpa=0,ata=0,pd=0,mu=0},{}},zl=84861},
        {level="7,8",view={20115},re={warTech ={{p3 =2,index=1}},crazytank={{p1=6,index=2},{p3=2,index=3}}},attr={{pole=1,spd=1519,hp=85051,atk=20067,def=6865,bs=0.041,ca=0.273,da=0.041,dg=0.049,cr=0.049,vt=0.049,abs=0.094,aca=0.094,ada=0.094,adg=0.094,acr=0.094,avt=0.094,cra=0,crb=0,spb=0,hpb=0,hpa=0,ata=0,pd=0,mu=0},{}},zl=93319},
        {level="7,9",view={20115},re={warTech ={{p3 =2,index=1}},crazytank={{p1=6,index=2},{p3=2,index=3}}},attr={{pole=1,spd=1532,hp=86735,atk=20127,def=6885,bs=0.042,ca=0.05,da=0.242,dg=0.05,cr=0.05,vt=0.05,abs=0.096,aca=0.096,ada=0.096,adg=0.096,acr=0.096,avt=0.096,cra=0,crb=0,spb=0,hpb=0,hpa=0,ata=0,pd=0,mu=0},{}},zl=94789},
        {level="7,10",view={20115},re={warTech ={{p3 =2,index=1}},crazytank={{p1=6,index=2},{p3=2,index=3}}},attr={{pole=1,spd=1545,hp=88419,atk=22227,def=6221,bs=0.042,ca=0.051,da=0.042,dg=0.28,cr=0.051,vt=0.051,abs=0.097,aca=0.097,ada=0.097,adg=0.097,acr=0.097,avt=0.097,cra=0,crb=0,spb=0,hpb=0,hpa=0,ata=0,pd=0,mu=0},{}},zl=97389},
        {level="7,11",view={20115},re={warTech ={{p3 =2,index=1}},crazytank={{p1=6,index=2},{p3=2,index=3}}},attr={{pole=1,spd=1558,hp=70735,atk=18388,def=6290,bs=0.043,ca=0.052,da=0.043,dg=0.052,cr=0.284,vt=0.052,abs=0.099,aca=0.099,ada=0.099,adg=0.099,acr=0.099,avt=0.099,cra=0,crb=0,spb=0,hpb=0,hpa=0,ata=0,pd=0,mu=0},{}},zl=79510},
        {level="7,12",view={20115},re={warTech ={{p3 =2,index=1}},crazytank={{p1=6,index=2},{p3=2,index=3}}},attr={{pole=1,spd=1571,hp=79577,atk=19601,def=6705,bs=0.044,ca=0.053,da=0.044,dg=0.053,cr=0.053,vt=0.288,abs=0.1,aca=0.1,ada=0.1,adg=0.1,acr=0.1,avt=0.1,cra=0,crb=0,spb=0,hpb=0,hpa=0,ata=0,pd=0,mu=0},{}},zl=88235},
        {level="7,13",view={20115},re={warTech ={{p3 =2,index=1}},crazytank={{p1=6,index=2},{p3=2,index=3}}},attr={{pole=1,spd=1584,hp=89303,atk=20267,def=6933,bs=0.254,ca=0.053,da=0.044,dg=0.053,cr=0.053,vt=0.053,abs=0.102,aca=0.102,ada=0.102,adg=0.102,acr=0.102,avt=0.102,cra=0,crb=0,spb=0,hpb=0,hpa=0,ata=0,pd=0,mu=0},{}},zl=97085},
        {level="7,14",view={20115},re={warTech ={{p3 =2,index=1}},crazytank={{p1=6,index=2},{p3=2,index=3}}},attr={{pole=1,spd=1597,hp=91071,atk=20328,def=6954,bs=0.045,ca=0.295,da=0.045,dg=0.054,cr=0.054,vt=0.054,abs=0.103,aca=0.103,ada=0.103,adg=0.103,acr=0.103,avt=0.103,cra=0,crb=0,spb=0,hpb=0,hpa=0,ata=0,pd=0,mu=0},{}},zl=98627},
        {level="7,15",view={20115},re={warTech ={{p3 =2,index=1}},crazytank={{p1=6,index=2},{p3=2,index=3}}},attr={{pole=1,spd=1610,hp=92840,atk=20409,def=6982,bs=0.046,ca=0.055,da=0.261,dg=0.055,cr=0.055,vt=0.055,abs=0.105,aca=0.105,ada=0.105,adg=0.105,acr=0.105,avt=0.105,cra=0,crb=0,spb=0,hpb=0,hpa=0,ata=0,pd=0,mu=0},{}},zl=100192},
        {level="7,16",view={20115},re={warTech ={{p3 =2,index=1}},crazytank={{p1=6,index=2},{p3=2,index=3}}},attr={{pole=1,spd=1623,hp=74272,atk=18572,def=6353,bs=0.046,ca=0.056,da=0.046,dg=0.303,cr=0.056,vt=0.056,abs=0.106,aca=0.106,ada=0.106,adg=0.106,acr=0.106,avt=0.106,cra=0,crb=0,spb=0,hpb=0,hpa=0,ata=0,pd=0,mu=0},{}},zl=82664},
        {level="7,17",view={20115},re={warTech ={{p3 =2,index=1}},crazytank={{p1=6,index=2},{p3=2,index=3}}},attr={{pole=1,spd=1636,hp=83555,atk=19797,def=6772,bs=0.047,ca=0.057,da=0.047,dg=0.057,cr=0.307,vt=0.057,abs=0.108,aca=0.108,ada=0.108,adg=0.108,acr=0.108,avt=0.108,cra=0,crb=0,spb=0,hpb=0,hpa=0,ata=0,pd=0,mu=0},{}},zl=91770},
        {level="7,18",view={20115},re={warTech ={{p3 =2,index=1}},crazytank={{p1=6,index=2},{p3=2,index=3}}},attr={{pole=1,spd=1649,hp=93768,atk=20470,def=7003,bs=0.048,ca=0.058,da=0.048,dg=0.058,cr=0.058,vt=0.311,abs=0.11,aca=0.11,ada=0.11,adg=0.11,acr=0.11,avt=0.11,cra=0,crb=0,spb=0,hpb=0,hpa=0,ata=0,pd=0,mu=0},{}},zl=101034},
        {level="7,19",view={20115},re={warTech ={{p3 =2,index=1}},crazytank={{p1=6,index=2},{p3=2,index=3}}},attr={{pole=1,spd=1662,hp=95625,atk=20531,def=7024,bs=0.274,ca=0.059,da=0.048,dg=0.059,cr=0.059,vt=0.059,abs=0.111,aca=0.111,ada=0.111,adg=0.111,acr=0.111,avt=0.111,cra=0,crb=0,spb=0,hpb=0,hpa=0,ata=0,pd=0,mu=0},{}},zl=102650},
        {level="7,20",view={20115},re={warTech ={{p3 =2,index=1}},crazytank={{p1=6,index=2},{p3=2,index=3}}},attr={{pole=1,spd=1675,hp=97482,atk=22674,def=6345,bs=0.049,ca=0.319,da=0.049,dg=0.06,cr=0.06,vt=0.06,abs=0.113,aca=0.113,ada=0.113,adg=0.113,acr=0.113,avt=0.113,cra=0,crb=0,spb=0,hpb=0,hpa=0,ata=0,pd=0,mu=0},{}},zl=105417},
        {level="8,1",view={20115},re={warTech ={{p3 =2,index=1}},crazytank={{p1=6,index=2},{p3=3,index=3}}},attr={{pole=1,spd=1688,hp=77985,atk=18758,def=6417,bs=0.05,ca=0.06,da=0.282,dg=0.06,cr=0.06,vt=0.06,abs=0.115,aca=0.115,ada=0.115,adg=0.115,acr=0.115,avt=0.115,cra=0,crb=0,spb=0,hpb=0,hpa=0,ata=0,pd=0,mu=0},{}},zl=85966},
        {level="8,2",view={20115},re={warTech ={{p3 =2,index=1}},crazytank={{p1=6,index=2},{p3=3,index=3}}},attr={{pole=1,spd=1701,hp=87733,atk=19995,def=6840,bs=0.051,ca=0.061,da=0.051,dg=0.327,cr=0.061,vt=0.061,abs=0.116,aca=0.116,ada=0.116,adg=0.116,acr=0.116,avt=0.116,cra=0,crb=0,spb=0,hpb=0,hpa=0,ata=0,pd=0,mu=0},{}},zl=95473},
        {level="8,3",view={20115},re={warTech ={{p3 =2,index=1}},crazytank={{p1=6,index=2},{p3=3,index=3}}},attr={{pole=1,spd=1714,hp=97774,atk=20675,def=7073,bs=0.051,ca=0.062,da=0.051,dg=0.062,cr=0.331,vt=0.062,abs=0.118,aca=0.118,ada=0.118,adg=0.118,acr=0.118,avt=0.118,cra=0,crb=0,spb=0,hpb=0,hpa=0,ata=0,pd=0,mu=0},{}},zl=104601},
        {level="8,4",view={20115},re={warTech ={{p3 =2,index=1}},crazytank={{p1=6,index=2},{p3=3,index=3}}},attr={{pole=1,spd=1727,hp=98067,atk=20737,def=7094,bs=0.052,ca=0.063,da=0.052,dg=0.063,cr=0.063,vt=0.335,abs=0.12,aca=0.12,ada=0.12,adg=0.12,acr=0.12,avt=0.12,cra=0,crb=0,spb=0,hpb=0,hpa=0,ata=0,pd=0,mu=0},{}},zl=104915},
        {level="8,5",view={20115},re={warTech ={{p3 =2,index=1}},crazytank={{p1=6,index=2},{p3=3,index=3}}},attr={{pole=1,spd=1740,hp=98456,atk=20819,def=7122,bs=0.295,ca=0.064,da=0.053,dg=0.064,cr=0.064,vt=0.064,abs=0.122,aca=0.122,ada=0.122,adg=0.122,acr=0.122,avt=0.122,cra=0,crb=0,spb=0,hpb=0,hpa=0,ata=0,pd=0,mu=0},{}},zl=105330},
        {level="8,6",view={20115},re={warTech ={{p3 =2,index=1}},crazytank={{p1=6,index=2},{p3=3,index=3}}},attr={{pole=1,spd=1753,hp=78764,atk=18945,def=6481,bs=0.054,ca=0.344,da=0.054,dg=0.065,cr=0.065,vt=0.065,abs=0.123,aca=0.123,ada=0.123,adg=0.123,acr=0.123,avt=0.123,cra=0,crb=0,spb=0,hpb=0,hpa=0,ata=0,pd=0,mu=0},{}},zl=86825},
        {level="8,7",view={20115},re={warTech ={{p3 =2,index=1}},crazytank={{p1=6,index=2},{p3=3,index=3}}},attr={{pole=1,spd=1766,hp=88609,atk=20195,def=6908,bs=0.054,ca=0.066,da=0.302,dg=0.066,cr=0.066,vt=0.066,abs=0.125,aca=0.125,ada=0.125,adg=0.125,acr=0.125,avt=0.125,cra=0,crb=0,spb=0,hpb=0,hpa=0,ata=0,pd=0,mu=0},{}},zl=96426},
        {level="8,8",view={20115},re={warTech ={{p3 =2,index=1}},crazytank={{p1=6,index=2},{p3=3,index=3}}},attr={{pole=1,spd=1779,hp=98751,atk=20882,def=7143,bs=0.055,ca=0.067,da=0.055,dg=0.352,cr=0.067,vt=0.067,abs=0.127,aca=0.127,ada=0.127,adg=0.127,acr=0.127,avt=0.127,cra=0,crb=0,spb=0,hpb=0,hpa=0,ata=0,pd=0,mu=0},{}},zl=105646},
        {level="8,9",view={20115},re={warTech ={{p3 =2,index=1}},crazytank={{p1=6,index=2},{p3=3,index=3}}},attr={{pole=1,spd=1792,hp=99046,atk=20944,def=7165,bs=0.056,ca=0.068,da=0.056,dg=0.068,cr=0.356,vt=0.068,abs=0.128,aca=0.128,ada=0.128,adg=0.128,acr=0.128,avt=0.128,cra=0,crb=0,spb=0,hpb=0,hpa=0,ata=0,pd=0,mu=0},{}},zl=105962},
        {level="8,10",view={20115},re={warTech ={{p3 =2,index=1}},crazytank={{p1=6,index=2},{p3=3,index=3}}},attr={{pole=1,spd=1805,hp=99440,atk=23129,def=6473,bs=0.057,ca=0.068,da=0.057,dg=0.068,cr=0.068,vt=0.36,abs=0.13,aca=0.13,ada=0.13,adg=0.13,acr=0.13,avt=0.13,cra=0,crb=0,spb=0,hpb=0,hpa=0,ata=0,pd=0,mu=0},{}},zl=107535},
        {level="8,11",view={20115},re={warTech ={{p3 =2,index=1}},crazytank={{p1=6,index=2},{p3=3,index=3}}},attr={{pole=1,spd=1818,hp=79552,atk=19135,def=6546,bs=0.317,ca=0.07,da=0.058,dg=0.07,cr=0.07,vt=0.07,abs=0.132,aca=0.132,ada=0.132,adg=0.132,acr=0.132,avt=0.132,cra=0,crb=0,spb=0,hpb=0,hpa=0,ata=0,pd=0,mu=0},{}},zl=87694},
        {level="8,12",view={20115},re={warTech ={{p3 =2,index=1}},crazytank={{p1=6,index=2},{p3=3,index=3}}},attr={{pole=1,spd=1831,hp=89496,atk=20396,def=6977,bs=0.058,ca=0.369,da=0.058,dg=0.07,cr=0.07,vt=0.07,abs=0.134,aca=0.134,ada=0.134,adg=0.134,acr=0.134,avt=0.134,cra=0,crb=0,spb=0,hpb=0,hpa=0,ata=0,pd=0,mu=0},{}},zl=97390},
        {level="8,13",view={20115},re={warTech ={{p3 =2,index=1}},crazytank={{p1=6,index=2},{p3=3,index=3}}},attr={{pole=1,spd=1844,hp=99738,atk=21090,def=7215,bs=0.059,ca=0.071,da=0.324,dg=0.071,cr=0.071,vt=0.071,abs=0.136,aca=0.136,ada=0.136,adg=0.136,acr=0.136,avt=0.136,cra=0,crb=0,spb=0,hpb=0,hpa=0,ata=0,pd=0,mu=0},{}},zl=106702},
        {level="8,14",view={20115},re={warTech ={{p3 =2,index=1}},crazytank={{p1=6,index=2},{p3=3,index=3}}},attr={{pole=1,spd=1857,hp=100036,atk=21153,def=7236,bs=0.06,ca=0.072,da=0.06,dg=0.378,cr=0.072,vt=0.072,abs=0.137,aca=0.137,ada=0.137,adg=0.137,acr=0.137,avt=0.137,cra=0,crb=0,spb=0,hpb=0,hpa=0,ata=0,pd=0,mu=0},{}},zl=107020},
        {level="8,15",view={20115},re={warTech ={{p3 =2,index=1}},crazytank={{p1=6,index=2},{p3=3,index=3}}},attr={{pole=1,spd=1870,hp=100434,atk=21238,def=7265,bs=0.061,ca=0.073,da=0.061,dg=0.073,cr=0.382,vt=0.073,abs=0.139,aca=0.139,ada=0.139,adg=0.139,acr=0.139,avt=0.139,cra=0,crb=0,spb=0,hpb=0,hpa=0,ata=0,pd=0,mu=0},{}},zl=107447},
        {level="8,16",view={20115},re={warTech ={{p3 =2,index=1}},crazytank={{p1=6,index=2},{p3=3,index=3}}},attr={{pole=1,spd=1883,hp=80347,atk=19326,def=6611,bs=0.062,ca=0.074,da=0.062,dg=0.074,cr=0.074,vt=0.386,abs=0.141,aca=0.141,ada=0.141,adg=0.141,acr=0.141,avt=0.141,cra=0,crb=0,spb=0,hpb=0,hpa=0,ata=0,pd=0,mu=0},{}},zl=88570},
        {level="8,17",view={20115},re={warTech ={{p3 =2,index=1}},crazytank={{p1=6,index=2},{p3=3,index=3}}},attr={{pole=1,spd=1896,hp=90390,atk=20600,def=7047,bs=0.339,ca=0.075,da=0.062,dg=0.075,cr=0.075,vt=0.075,abs=0.143,aca=0.143,ada=0.143,adg=0.143,acr=0.143,avt=0.143,cra=0,crb=0,spb=0,hpb=0,hpa=0,ata=0,pd=0,mu=0},{}},zl=98364},
        {level="8,18",view={20115},re={warTech ={{p3 =2,index=1}},crazytank={{p1=6,index=2},{p3=3,index=3}}},attr={{pole=1,spd=1909,hp=100735,atk=21301,def=7287,bs=0.063,ca=0.395,da=0.063,dg=0.076,cr=0.076,vt=0.076,abs=0.145,aca=0.145,ada=0.145,adg=0.145,acr=0.145,avt=0.145,cra=0,crb=0,spb=0,hpb=0,hpa=0,ata=0,pd=0,mu=0},{}},zl=107769},
        {level="8,19",view={20115},re={warTech ={{p3 =2,index=1}},crazytank={{p1=6,index=2},{p3=3,index=3}}},attr={{pole=1,spd=1922,hp=101036,atk=21365,def=7309,bs=0.064,ca=0.077,da=0.347,dg=0.077,cr=0.077,vt=0.077,abs=0.147,aca=0.147,ada=0.147,adg=0.147,acr=0.147,avt=0.147,cra=0,crb=0,spb=0,hpb=0,hpa=0,ata=0,pd=0,mu=0},{}},zl=108091},
        {level="8,20",view={20115},re={warTech ={{p3 =2,index=1}},crazytank={{p1=6,index=2},{p3=3,index=3}}},attr={{pole=1,spd=1935,hp=101438,atk=23595,def=6604,bs=0.065,ca=0.078,da=0.065,dg=0.404,cr=0.078,vt=0.078,abs=0.149,aca=0.149,ada=0.149,adg=0.149,acr=0.149,avt=0.149,cra=0,crb=0,spb=0,hpb=0,hpa=0,ata=0,pd=0,mu=0},{}},zl=109697},
        {level="9,1",view={20115},re={warTech ={{p3 =2,index=1}},crazytank={{p1=6,index=2},{p3=3,index=3}}},attr={{pole=1,spd=1948,hp=81150,atk=19519,def=6677,bs=0.066,ca=0.079,da=0.066,dg=0.079,cr=0.409,vt=0.079,abs=0.151,aca=0.151,ada=0.151,adg=0.151,acr=0.151,avt=0.151,cra=0,crb=0,spb=0,hpb=0,hpa=0,ata=0,pd=0,mu=0},{}},zl=89455},
        {level="9,2",view={20115},re={warTech ={{p3 =2,index=1}},crazytank={{p1=6,index=2},{p3=3,index=3}}},attr={{pole=1,spd=1961,hp=91294,atk=20806,def=7118,bs=0.066,ca=0.08,da=0.066,dg=0.08,cr=0.08,vt=0.413,abs=0.152,aca=0.152,ada=0.152,adg=0.152,acr=0.152,avt=0.152,cra=0,crb=0,spb=0,hpb=0,hpa=0,ata=0,pd=0,mu=0},{}},zl=99348},
        {level="9,3",view={20115},re={warTech ={{p3 =2,index=1}},crazytank={{p1=6,index=2},{p3=3,index=3}}},attr={{pole=1,spd=1974,hp=101742,atk=21514,def=7360,bs=0.362,ca=0.081,da=0.067,dg=0.081,cr=0.081,vt=0.081,abs=0.154,aca=0.154,ada=0.154,adg=0.154,acr=0.154,avt=0.154,cra=0,crb=0,spb=0,hpb=0,hpa=0,ata=0,pd=0,mu=0},{}},zl=108846},
        {level="9,4",view={20115},re={warTech ={{p3 =2,index=1}},crazytank={{p1=6,index=2},{p3=3,index=3}}},attr={{pole=1,spd=1987,hp=102046,atk=21579,def=7382,bs=0.068,ca=0.422,da=0.068,dg=0.082,cr=0.082,vt=0.082,abs=0.156,aca=0.156,ada=0.156,adg=0.156,acr=0.156,avt=0.156,cra=0,crb=0,spb=0,hpb=0,hpa=0,ata=0,pd=0,mu=0},{}},zl=109172},
        {level="9,5",view={20115},re={warTech ={{p3 =2,index=1}},crazytank={{p1=6,index=2},{p3=3,index=3}}},attr={{pole=1,spd=2000,hp=102452,atk=21664,def=7411,bs=0.069,ca=0.083,da=0.37,dg=0.083,cr=0.083,vt=0.083,abs=0.158,aca=0.158,ada=0.158,adg=0.158,acr=0.158,avt=0.158,cra=0,crb=0,spb=0,hpb=0,hpa=0,ata=0,pd=0,mu=0},{}},zl=109605},
        {level="9,6",view={20115},re={warTech ={{p3 =2,index=1}},crazytank={{p1=6,index=2},{p3=3,index=3}}},attr={{pole=1,spd=2013,hp=81961,atk=19715,def=6744,bs=0.07,ca=0.085,da=0.07,dg=0.431,cr=0.085,vt=0.085,abs=0.16,aca=0.16,ada=0.16,adg=0.16,acr=0.16,avt=0.16,cra=0,crb=0,spb=0,hpb=0,hpa=0,ata=0,pd=0,mu=0},{}},zl=90350},
        {level="9,7",view={20115},re={warTech ={{p3 =2,index=1}},crazytank={{p1=6,index=2},{p3=3,index=3}}},attr={{pole=1,spd=2026,hp=92206,atk=21015,def=7189,bs=0.071,ca=0.086,da=0.071,dg=0.086,cr=0.436,vt=0.086,abs=0.162,aca=0.162,ada=0.162,adg=0.162,acr=0.162,avt=0.162,cra=0,crb=0,spb=0,hpb=0,hpa=0,ata=0,pd=0,mu=0},{}},zl=100341},
        {level="9,8",view={20115},re={warTech ={{p3 =2,index=1}},crazytank={{p1=6,index=2},{p3=3,index=3}}},attr={{pole=1,spd=2039,hp=102759,atk=21729,def=7433,bs=0.071,ca=0.086,da=0.071,dg=0.086,cr=0.086,vt=0.441,abs=0.164,aca=0.164,ada=0.164,adg=0.164,acr=0.164,avt=0.164,cra=0,crb=0,spb=0,hpb=0,hpa=0,ata=0,pd=0,mu=0},{}},zl=109934},
        {level="9,9",view={20115},re={warTech ={{p3 =2,index=1}},crazytank={{p1=6,index=2},{p3=3,index=3}}},attr={{pole=1,spd=2052,hp=103066,atk=21794,def=7456,bs=0.386,ca=0.087,da=0.072,dg=0.087,cr=0.087,vt=0.087,abs=0.166,aca=0.166,ada=0.166,adg=0.166,acr=0.166,avt=0.166,cra=0,crb=0,spb=0,hpb=0,hpa=0,ata=0,pd=0,mu=0},{}},zl=110263},
        {level="9,10",view={20115},re={warTech ={{p3 =2,index=1}},crazytank={{p1=6,index=2},{p3=3,index=3}}},attr={{pole=1,spd=2065,hp=103476,atk=24069,def=6736,bs=0.073,ca=0.45,da=0.073,dg=0.089,cr=0.089,vt=0.089,abs=0.168,aca=0.168,ada=0.168,adg=0.168,acr=0.168,avt=0.168,cra=0,crb=0,spb=0,hpb=0,hpa=0,ata=0,pd=0,mu=0},{}},zl=111900},
        {level="9,11",view={20115},re={warTech ={{p3 =2,index=1}},crazytank={{p1=6,index=2},{p3=3,index=3}}},attr={{pole=1,spd=2078,hp=82780,atk=19912,def=6812,bs=0.074,ca=0.09,da=0.394,dg=0.09,cr=0.09,vt=0.09,abs=0.171,aca=0.171,ada=0.171,adg=0.171,acr=0.171,avt=0.171,cra=0,crb=0,spb=0,hpb=0,hpa=0,ata=0,pd=0,mu=0},{}},zl=91253},
        {level="9,12",view={20115},re={warTech ={{p3 =2,index=1}},crazytank={{p1=6,index=2},{p3=3,index=3}}},attr={{pole=1,spd=2091,hp=93128,atk=21225,def=7261,bs=0.075,ca=0.091,da=0.075,dg=0.46,cr=0.091,vt=0.091,abs=0.172,aca=0.172,ada=0.172,adg=0.172,acr=0.172,avt=0.172,cra=0,crb=0,spb=0,hpb=0,hpa=0,ata=0,pd=0,mu=0},{}},zl=101345},
        {level="9,13",view={20115},re={warTech ={{p3 =2,index=1}},crazytank={{p1=6,index=2},{p3=3,index=3}}},attr={{pole=1,spd=2104,hp=103786,atk=21947,def=7508,bs=0.076,ca=0.092,da=0.076,dg=0.092,cr=0.465,vt=0.092,abs=0.174,aca=0.174,ada=0.174,adg=0.174,acr=0.174,avt=0.174,cra=0,crb=0,spb=0,hpb=0,hpa=0,ata=0,pd=0,mu=0},{}},zl=111034},
        {level="9,14",view={20115},re={warTech ={{p3 =2,index=1}},crazytank={{p1=6,index=2},{p3=3,index=3}}},attr={{pole=1,spd=2117,hp=104096,atk=22012,def=7530,bs=0.077,ca=0.093,da=0.077,dg=0.093,cr=0.093,vt=0.469,abs=0.177,aca=0.177,ada=0.177,adg=0.177,acr=0.177,avt=0.177,cra=0,crb=0,spb=0,hpb=0,hpa=0,ata=0,pd=0,mu=0},{}},zl=111365},
        {level="9,15",view={20115},re={warTech ={{p3 =2,index=1}},crazytank={{p1=6,index=2},{p3=3,index=3}}},attr={{pole=1,spd=2130,hp=104510,atk=22100,def=7560,bs=0.41,ca=0.094,da=0.078,dg=0.094,cr=0.094,vt=0.094,abs=0.178,aca=0.178,ada=0.178,adg=0.178,acr=0.178,avt=0.178,cra=0,crb=0,spb=0,hpb=0,hpa=0,ata=0,pd=0,mu=0},{}},zl=111808},
        {level="9,16",view={20115},re={warTech ={{p3 =2,index=1}},crazytank={{p1=6,index=2},{p3=3,index=3}}},attr={{pole=1,spd=2143,hp=83608,atk=20111,def=6880,bs=0.079,ca=0.479,da=0.079,dg=0.095,cr=0.095,vt=0.095,abs=0.18,aca=0.18,ada=0.18,adg=0.18,acr=0.18,avt=0.18,cra=0,crb=0,spb=0,hpb=0,hpa=0,ata=0,pd=0,mu=0},{}},zl=92165},
        {level="9,17",view={20115},re={warTech ={{p3 =2,index=1}},crazytank={{p1=6,index=2},{p3=3,index=3}}},attr={{pole=1,spd=2156,hp=94059,atk=21437,def=7333,bs=0.08,ca=0.096,da=0.418,dg=0.096,cr=0.096,vt=0.096,abs=0.183,aca=0.183,ada=0.183,adg=0.183,acr=0.183,avt=0.183,cra=0,crb=0,spb=0,hpb=0,hpa=0,ata=0,pd=0,mu=0},{}},zl=102357},
        {level="9,18",view={20115},re={warTech ={{p3 =2,index=1}},crazytank={{p1=6,index=2},{p3=3,index=3}}},attr={{pole=1,spd=2169,hp=104823,atk=22166,def=7583,bs=0.081,ca=0.098,da=0.081,dg=0.49,cr=0.098,vt=0.098,abs=0.185,aca=0.185,ada=0.185,adg=0.185,acr=0.185,avt=0.185,cra=0,crb=0,spb=0,hpb=0,hpa=0,ata=0,pd=0,mu=0},{}},zl=112143},
        {level="9,19",view={20115},re={warTech ={{p3 =2,index=1}},crazytank={{p1=6,index=2},{p3=3,index=3}}},attr={{pole=1,spd=2182,hp=105137,atk=22233,def=7606,bs=0.082,ca=0.099,da=0.082,dg=0.099,cr=0.495,vt=0.099,abs=0.187,aca=0.187,ada=0.187,adg=0.187,acr=0.187,avt=0.187,cra=0,crb=0,spb=0,hpb=0,hpa=0,ata=0,pd=0,mu=0},{}},zl=112480},
        {level="9,20",view={20115},re={warTech ={{p3 =2,index=1}},crazytank={{p1=6,index=2},{p3=3,index=3}}},attr={{pole=1,spd=2195,hp=105555,atk=24553,def=6872,bs=0.083,ca=0.099,da=0.083,dg=0.099,cr=0.099,vt=0.499,abs=0.189,aca=0.189,ada=0.189,adg=0.189,acr=0.189,avt=0.189,cra=0,crb=0,spb=0,hpb=0,hpa=0,ata=0,pd=0,mu=0},{}},zl=114150},
        {level="10,1",view={20115},re={warTech ={{p3 =2,index=1}},crazytank={{p1=7,index=2},{p3=3,index=3}}},attr={{pole=1,spd=2208,hp=84444,atk=20312,def=6949,bs=0.436,ca=0.101,da=0.084,dg=0.101,cr=0.101,vt=0.101,abs=0.191,aca=0.191,ada=0.191,adg=0.191,acr=0.191,avt=0.191,cra=0,crb=0,spb=0,hpb=0,hpa=0,ata=0,pd=0,mu=0},{}},zl=93087},
        {level="10,2",view={20115},re={warTech ={{p3 =2,index=1}},crazytank={{p1=7,index=2},{p3=3,index=3}}},attr={{pole=1,spd=2221,hp=94999,atk=21651,def=7407,bs=0.084,ca=0.51,da=0.084,dg=0.102,cr=0.102,vt=0.102,abs=0.193,aca=0.193,ada=0.193,adg=0.193,acr=0.193,avt=0.193,cra=0,crb=0,spb=0,hpb=0,hpa=0,ata=0,pd=0,mu=0},{}},zl=103380},
        {level="10,3",view={20115},re={warTech ={{p3 =2,index=1}},crazytank={{p1=7,index=2},{p3=3,index=3}}},attr={{pole=1,spd=2234,hp=105871,atk=22388,def=7659,bs=0.085,ca=0.103,da=0.444,dg=0.103,cr=0.103,vt=0.103,abs=0.195,aca=0.195,ada=0.195,adg=0.195,acr=0.195,avt=0.195,cra=0,crb=0,spb=0,hpb=0,hpa=0,ata=0,pd=0,mu=0},{}},zl=113265},
        {level="10,4",view={20115},re={warTech ={{p3 =2,index=1}},crazytank={{p1=7,index=2},{p3=3,index=3}}},attr={{pole=1,spd=2247,hp=106188,atk=22455,def=7682,bs=0.086,ca=0.104,da=0.086,dg=0.52,cr=0.104,vt=0.104,abs=0.197,aca=0.197,ada=0.197,adg=0.197,acr=0.197,avt=0.197,cra=0,crb=0,spb=0,hpb=0,hpa=0,ata=0,pd=0,mu=0},{}},zl=113604},
        {level="10,5",view={20115},re={warTech ={{p3 =2,index=1}},crazytank={{p1=7,index=2},{p3=3,index=3}}},attr={{pole=1,spd=2260,hp=106610,atk=22544,def=7712,bs=0.087,ca=0.105,da=0.087,dg=0.105,cr=0.525,vt=0.105,abs=0.2,aca=0.2,ada=0.2,adg=0.2,acr=0.2,avt=0.2,cra=0,crb=0,spb=0,hpb=0,hpa=0,ata=0,pd=0,mu=0},{}},zl=114055},
        {level="10,6",view={20115},re={warTech ={{p3 =2,index=1}},crazytank={{p1=7,index=2},{p3=3,index=3}}},attr={{pole=1,spd=2273,hp=85288,atk=20515,def=7018,bs=0.088,ca=0.107,da=0.088,dg=0.107,cr=0.107,vt=0.53,abs=0.202,aca=0.202,ada=0.202,adg=0.202,acr=0.202,avt=0.202,cra=0,crb=0,spb=0,hpb=0,hpa=0,ata=0,pd=0,mu=0},{}},zl=94017},
        {level="10,7",view={20115},re={warTech ={{p3 =2,index=1}},crazytank={{p1=7,index=2},{p3=3,index=3}}},attr={{pole=1,spd=2286,hp=95948,atk=21868,def=7481,bs=0.461,ca=0.108,da=0.089,dg=0.108,cr=0.108,vt=0.108,abs=0.204,aca=0.204,ada=0.204,adg=0.204,acr=0.204,avt=0.204,cra=0,crb=0,spb=0,hpb=0,hpa=0,ata=0,pd=0,mu=0},{}},zl=104414},
        {level="10,8",view={20115},re={warTech ={{p3 =2,index=1}},crazytank={{p1=7,index=2},{p3=3,index=3}}},attr={{pole=1,spd=2299,hp=106930,atk=22612,def=7735,bs=0.09,ca=0.54,da=0.09,dg=0.109,cr=0.109,vt=0.109,abs=0.207,aca=0.207,ada=0.207,adg=0.207,acr=0.207,avt=0.207,cra=0,crb=0,spb=0,hpb=0,hpa=0,ata=0,pd=0,mu=0},{}},zl=114397},
        {level="10,9",view={20115},re={warTech ={{p3 =2,index=1}},crazytank={{p1=7,index=2},{p3=3,index=3}}},attr={{pole=1,spd=2312,hp=107249,atk=22679,def=7758,bs=0.091,ca=0.11,da=0.47,dg=0.11,cr=0.11,vt=0.11,abs=0.209,aca=0.209,ada=0.209,adg=0.209,acr=0.209,avt=0.209,cra=0,crb=0,spb=0,hpb=0,hpa=0,ata=0,pd=0,mu=0},{}},zl=114738},
        {level="10,10",view={20115},re={warTech ={{p3 =2,index=1}},crazytank={{p1=7,index=2},{p3=3,index=3}}},attr={{pole=1,spd=2325,hp=107676,atk=25047,def=7010,bs=0.092,ca=0.111,da=0.092,dg=0.551,cr=0.111,vt=0.111,abs=0.211,aca=0.211,ada=0.211,adg=0.211,acr=0.211,avt=0.211,cra=0,crb=0,spb=0,hpb=0,hpa=0,ata=0,pd=0,mu=0},{}},zl=116444},
        {level="10,11",view={20115},re={warTech ={{p3 =2,index=1}},crazytank={{p1=7,index=2},{p3=3,index=3}}},attr={{pole=1,spd=2338,hp=86140,atk=20720,def=7088,bs=0.093,ca=0.112,da=0.093,dg=0.112,cr=0.556,vt=0.112,abs=0.213,aca=0.213,ada=0.213,adg=0.213,acr=0.213,avt=0.213,cra=0,crb=0,spb=0,hpb=0,hpa=0,ata=0,pd=0,mu=0},{}},zl=94956},
        {level="10,12",view={20115},re={warTech ={{p3 =2,index=1}},crazytank={{p1=7,index=2},{p3=3,index=3}}},attr={{pole=1,spd=2351,hp=96908,atk=22086,def=7556,bs=0.094,ca=0.113,da=0.094,dg=0.113,cr=0.113,vt=0.561,abs=0.216,aca=0.216,ada=0.216,adg=0.216,acr=0.216,avt=0.216,cra=0,crb=0,spb=0,hpb=0,hpa=0,ata=0,pd=0,mu=0},{}},zl=105458},
        {level="10,13",view={20115},re={warTech ={{p3 =2,index=1}},crazytank={{p1=7,index=2},{p3=3,index=3}}},attr={{pole=1,spd=2364,hp=107999,atk=22838,def=7813,bs=0.488,ca=0.115,da=0.095,dg=0.115,cr=0.115,vt=0.115,abs=0.218,aca=0.218,ada=0.218,adg=0.218,acr=0.218,avt=0.218,cra=0,crb=0,spb=0,hpb=0,hpa=0,ata=0,pd=0,mu=0},{}},zl=115541},
        {level="10,14",view={20115},re={warTech ={{p3 =2,index=1}},crazytank={{p1=7,index=2},{p3=3,index=3}}},attr={{pole=1,spd=2377,hp=108322,atk=22906,def=7836,bs=0.096,ca=0.572,da=0.096,dg=0.116,cr=0.116,vt=0.116,abs=0.22,aca=0.22,ada=0.22,adg=0.22,acr=0.22,avt=0.22,cra=0,crb=0,spb=0,hpb=0,hpa=0,ata=0,pd=0,mu=0},{}},zl=115886},
        {level="10,15",view={20115},re={warTech ={{p3 =2,index=1}},crazytank={{p1=7,index=2},{p3=3,index=3}}},attr={{pole=1,spd=2390,hp=108752,atk=22997,def=7867,bs=0.097,ca=0.117,da=0.497,dg=0.117,cr=0.117,vt=0.117,abs=0.223,aca=0.223,ada=0.223,adg=0.223,acr=0.223,avt=0.223,cra=0,crb=0,spb=0,hpb=0,hpa=0,ata=0,pd=0,mu=0},{}},zl=116346},
        {level="10,16",view={20115},re={warTech ={{p3 =2,index=1}},crazytank={{p1=7,index=2},{p3=3,index=3}}},attr={{pole=1,spd=2403,hp=87001,atk=20928,def=7159,bs=0.098,ca=0.118,da=0.098,dg=0.583,cr=0.118,vt=0.118,abs=0.225,aca=0.225,ada=0.225,adg=0.225,acr=0.225,avt=0.225,cra=0,crb=0,spb=0,hpb=0,hpa=0,ata=0,pd=0,mu=0},{}},zl=95906},
        {level="10,17",view={20115},re={warTech ={{p3 =2,index=1}},crazytank={{p1=7,index=2},{p3=3,index=3}}},attr={{pole=1,spd=2416,hp=97876,atk=22307,def=7631,bs=0.099,ca=0.12,da=0.099,dg=0.12,cr=0.588,vt=0.12,abs=0.227,aca=0.227,ada=0.227,adg=0.227,acr=0.227,avt=0.227,cra=0,crb=0,spb=0,hpb=0,hpa=0,ata=0,pd=0,mu=0},{}},zl=106511},
        {level="10,18",view={20115},re={warTech ={{p3 =2,index=1}},crazytank={{p1=7,index=2},{p3=3,index=3}}},attr={{pole=1,spd=2429,hp=109077,atk=23066,def=7891,bs=0.1,ca=0.121,da=0.1,dg=0.121,cr=0.121,vt=0.594,abs=0.23,aca=0.23,ada=0.23,adg=0.23,acr=0.23,avt=0.23,cra=0,crb=0,spb=0,hpb=0,hpa=0,ata=0,pd=0,mu=0},{}},zl=116695},
        {level="10,19",view={20115},re={warTech ={{p3 =2,index=1}},crazytank={{p1=7,index=2},{p3=3,index=3}}},attr={{pole=1,spd=2442,hp=109404,atk=23135,def=7914,bs=0.516,ca=0.122,da=0.101,dg=0.122,cr=0.122,vt=0.122,abs=0.232,aca=0.232,ada=0.232,adg=0.232,acr=0.232,avt=0.232,cra=0,crb=0,spb=0,hpb=0,hpa=0,ata=0,pd=0,mu=0},{}},zl=117044},
        {level="10,20",view={20115},re={warTech ={{p3 =2,index=1}},crazytank={{p1=7,index=2},{p3=3,index=3}}},attr={{pole=1,spd=2455,hp=109839,atk=25549,def=7151,bs=0.102,ca=0.604,da=0.102,dg=0.123,cr=0.123,vt=0.123,abs=0.234,aca=0.234,ada=0.234,adg=0.234,acr=0.234,avt=0.234,cra=0,crb=0,spb=0,hpb=0,hpa=0,ata=0,pd=0,mu=0},{}},zl=118782},
        {level="11,1",view={20115},re={warTech ={{p3 =2,index=1}},crazytank={{p1=7,index=2},{p3=3,index=3}}},attr={{pole=1,spd=2468,hp=87871,atk=21137,def=7231,bs=0.103,ca=0.125,da=0.525,dg=0.125,cr=0.125,vt=0.125,abs=0.237,aca=0.237,ada=0.237,adg=0.237,acr=0.237,avt=0.237,cra=0,crb=0,spb=0,hpb=0,hpa=0,ata=0,pd=0,mu=0},{}},zl=96865},
        {level="11,2",view={20115},re={warTech ={{p3 =2,index=1}},crazytank={{p1=7,index=2},{p3=3,index=3}}},attr={{pole=1,spd=2481,hp=98855,atk=22530,def=7707,bs=0.104,ca=0.126,da=0.104,dg=0.616,cr=0.126,vt=0.126,abs=0.239,aca=0.239,ada=0.239,adg=0.239,acr=0.239,avt=0.239,cra=0,crb=0,spb=0,hpb=0,hpa=0,ata=0,pd=0,mu=0},{}},zl=107576},
        {level="11,3",view={20115},re={warTech ={{p3 =2,index=1}},crazytank={{p1=7,index=2},{p3=3,index=3}}},attr={{pole=1,spd=2494,hp=110168,atk=23297,def=7970,bs=0.106,ca=0.127,da=0.106,dg=0.127,cr=0.621,vt=0.127,abs=0.241,aca=0.241,ada=0.241,adg=0.241,acr=0.241,avt=0.241,cra=0,crb=0,spb=0,hpb=0,hpa=0,ata=0,pd=0,mu=0},{}},zl=117862},
        {level="11,4",view={20115},re={warTech ={{p3 =2,index=1}},crazytank={{p1=7,index=2},{p3=3,index=3}}},attr={{pole=1,spd=2507,hp=110498,atk=23367,def=7994,bs=0.107,ca=0.128,da=0.107,dg=0.128,cr=0.128,vt=0.627,abs=0.244,aca=0.244,ada=0.244,adg=0.244,acr=0.244,avt=0.244,cra=0,crb=0,spb=0,hpb=0,hpa=0,ata=0,pd=0,mu=0},{}},zl=118215},
        {level="11,5",view={20115},re={warTech ={{p3 =2,index=1}},crazytank={{p1=7,index=2},{p3=3,index=3}}},attr={{pole=1,spd=2520,hp=110937,atk=23460,def=8025,bs=0.544,ca=0.13,da=0.108,dg=0.13,cr=0.13,vt=0.13,abs=0.246,aca=0.246,ada=0.246,adg=0.246,acr=0.246,avt=0.246,cra=0,crb=0,spb=0,hpb=0,hpa=0,ata=0,pd=0,mu=0},{}},zl=118685},
        {level="11,6",view={20115},re={warTech ={{p3 =2,index=1}},crazytank={{p1=7,index=2},{p3=3,index=3}}},attr={{pole=1,spd=2533,hp=88750,atk=21348,def=7303,bs=0.109,ca=0.638,da=0.109,dg=0.131,cr=0.131,vt=0.131,abs=0.249,aca=0.249,ada=0.249,adg=0.249,acr=0.249,avt=0.249,cra=0,crb=0,spb=0,hpb=0,hpa=0,ata=0,pd=0,mu=0},{}},zl=97834},
        {level="11,7",view={20115},re={warTech ={{p3 =2,index=1}},crazytank={{p1=7,index=2},{p3=3,index=3}}},attr={{pole=1,spd=2546,hp=99843,atk=22756,def=7785,bs=0.11,ca=0.132,da=0.553,dg=0.132,cr=0.132,vt=0.132,abs=0.251,aca=0.251,ada=0.251,adg=0.251,acr=0.251,avt=0.251,cra=0,crb=0,spb=0,hpb=0,hpa=0,ata=0,pd=0,mu=0},{}},zl=108653},
        {level="11,8",view={20115},re={warTech ={{p3 =2,index=1}},crazytank={{p1=7,index=2},{p3=3,index=3}}},attr={{pole=1,spd=2559,hp=111270,atk=23530,def=8049,bs=0.111,ca=0.133,da=0.111,dg=0.649,cr=0.133,vt=0.133,abs=0.254,aca=0.254,ada=0.254,adg=0.254,acr=0.254,avt=0.254,cra=0,crb=0,spb=0,hpb=0,hpa=0,ata=0,pd=0,mu=0},{}},zl=119040},
        {level="11,9",view={20115},re={warTech ={{p3 =2,index=1}},crazytank={{p1=7,index=2},{p3=3,index=3}}},attr={{pole=1,spd=2572,hp=111603,atk=23600,def=8073,bs=0.112,ca=0.135,da=0.112,dg=0.135,cr=0.655,vt=0.135,abs=0.256,aca=0.256,ada=0.256,adg=0.256,acr=0.256,avt=0.256,cra=0,crb=0,spb=0,hpb=0,hpa=0,ata=0,pd=0,mu=0},{}},zl=119396},
        {level="11,10",view={20115},re={warTech ={{p3 =2,index=1}},crazytank={{p1=7,index=2},{p3=3,index=3}}},attr={{pole=1,spd=2585,hp=112047,atk=26063,def=7295,bs=0.113,ca=0.136,da=0.113,dg=0.136,cr=0.136,vt=0.661,abs=0.258,aca=0.258,ada=0.258,adg=0.258,acr=0.258,avt=0.258,cra=0,crb=0,spb=0,hpb=0,hpa=0,ata=0,pd=0,mu=0},{}},zl=121170},
        {level="11,11",view={20115},re={warTech ={{p3 =2,index=1}},crazytank={{p1=7,index=2},{p3=3,index=3}}},attr={{pole=1,spd=2598,hp=89637,atk=21562,def=7376,bs=0.573,ca=0.138,da=0.114,dg=0.138,cr=0.138,vt=0.138,abs=0.261,aca=0.261,ada=0.261,adg=0.261,acr=0.261,avt=0.261,cra=0,crb=0,spb=0,hpb=0,hpa=0,ata=0,pd=0,mu=0},{}},zl=98812},
        {level="11,12",view={20115},re={warTech ={{p3 =2,index=1}},crazytank={{p1=7,index=2},{p3=3,index=3}}},attr={{pole=1,spd=2611,hp=100842,atk=22983,def=7862,bs=0.115,ca=0.672,da=0.115,dg=0.139,cr=0.139,vt=0.139,abs=0.263,aca=0.263,ada=0.263,adg=0.263,acr=0.263,avt=0.263,cra=0,crb=0,spb=0,hpb=0,hpa=0,ata=0,pd=0,mu=0},{}},zl=109739},
        {level="11,13",view={20115},re={warTech ={{p3 =2,index=1}},crazytank={{p1=7,index=2},{p3=3,index=3}}},attr={{pole=1,spd=2624,hp=112382,atk=23765,def=8130,bs=0.116,ca=0.14,da=0.582,dg=0.14,cr=0.14,vt=0.14,abs=0.266,aca=0.266,ada=0.266,adg=0.266,acr=0.266,avt=0.266,cra=0,crb=0,spb=0,hpb=0,hpa=0,ata=0,pd=0,mu=0},{}},zl=120230},
        {level="11,14",view={20115},re={warTech ={{p3 =2,index=1}},crazytank={{p1=7,index=2},{p3=3,index=3}}},attr={{pole=1,spd=2637,hp=112718,atk=23836,def=8154,bs=0.117,ca=0.142,da=0.117,dg=0.685,cr=0.142,vt=0.142,abs=0.269,aca=0.269,ada=0.269,adg=0.269,acr=0.269,avt=0.269,cra=0,crb=0,spb=0,hpb=0,hpa=0,ata=0,pd=0,mu=0},{}},zl=120590},
        {level="11,15",view={20115},re={warTech ={{p3 =2,index=1}},crazytank={{p1=7,index=2},{p3=3,index=3}}},attr={{pole=1,spd=2650,hp=113167,atk=23931,def=8187,bs=0.118,ca=0.143,da=0.118,dg=0.143,cr=0.69,vt=0.143,abs=0.271,aca=0.271,ada=0.271,adg=0.271,acr=0.271,avt=0.271,cra=0,crb=0,spb=0,hpb=0,hpa=0,ata=0,pd=0,mu=0},{}},zl=121070},
        {level="11,16",view={20115},re={warTech ={{p3 =2,index=1}},crazytank={{p1=7,index=2},{p3=3,index=3}}},attr={{pole=1,spd=2663,hp=90533,atk=21777,def=7450,bs=0.119,ca=0.144,da=0.119,dg=0.144,cr=0.144,vt=0.696,abs=0.274,aca=0.274,ada=0.274,adg=0.274,acr=0.274,avt=0.274,cra=0,crb=0,spb=0,hpb=0,hpa=0,ata=0,pd=0,mu=0},{}},zl=99800},
        {level="11,17",view={20115},re={warTech ={{p3 =2,index=1}},crazytank={{p1=7,index=2},{p3=3,index=3}}},attr={{pole=1,spd=2676,hp=101850,atk=23213,def=7941,bs=0.602,ca=0.146,da=0.12,dg=0.146,cr=0.146,vt=0.146,abs=0.276,aca=0.276,ada=0.276,adg=0.276,acr=0.276,avt=0.276,cra=0,crb=0,spb=0,hpb=0,hpa=0,ata=0,pd=0,mu=0},{}},zl=110836},
        {level="11,18",view={20115},re={warTech ={{p3 =2,index=1}},crazytank={{p1=7,index=2},{p3=3,index=3}}},attr={{pole=1,spd=2689,hp=113506,atk=24003,def=8211,bs=0.122,ca=0.708,da=0.122,dg=0.147,cr=0.147,vt=0.147,abs=0.279,aca=0.279,ada=0.279,adg=0.279,acr=0.279,avt=0.279,cra=0,crb=0,spb=0,hpb=0,hpa=0,ata=0,pd=0,mu=0},{}},zl=121433},
        {level="11,19",view={20115},re={warTech ={{p3 =2,index=1}},crazytank={{p1=7,index=2},{p3=3,index=3}}},attr={{pole=1,spd=2702,hp=113845,atk=24075,def=8236,bs=0.123,ca=0.148,da=0.612,dg=0.148,cr=0.148,vt=0.148,abs=0.282,aca=0.282,ada=0.282,adg=0.282,acr=0.282,avt=0.282,cra=0,crb=0,spb=0,hpb=0,hpa=0,ata=0,pd=0,mu=0},{}},zl=121796},
        {level="11,20",view={20115},re={warTech ={{p3 =2,index=1}},crazytank={{p1=7,index=2},{p3=3,index=3}}},attr={{pole=1,spd=2715,hp=115430,atk=26587,def=7441,bs=0.124,ca=0.149,da=0.124,dg=0.72,cr=0.149,vt=0.149,abs=0.284,aca=0.284,ada=0.284,adg=0.284,acr=0.284,avt=0.284,cra=0,crb=0,spb=0,hpb=0,hpa=0,ata=0,pd=0,mu=0},{}},zl=124548},
        {level="12,1",view={20115},re={warTech ={{p3 =2,index=1}},crazytank={{p1=7,index=2},{p3=3,index=3}}},attr={{pole=1,spd=2728,hp=92344,atk=21995,def=7524,bs=0.126,ca=0.151,da=0.126,dg=0.151,cr=0.726,vt=0.151,abs=0.287,aca=0.287,ada=0.287,adg=0.287,acr=0.287,avt=0.287,cra=0,crb=0,spb=0,hpb=0,hpa=0,ata=0,pd=0,mu=0},{}},zl=101552},
        {level="12,2",view={20115},re={warTech ={{p3 =2,index=1}},crazytank={{p1=7,index=2},{p3=3,index=3}}},attr={{pole=1,spd=2741,hp=103887,atk=23445,def=8020,bs=0.127,ca=0.153,da=0.127,dg=0.153,cr=0.153,vt=0.732,abs=0.289,aca=0.289,ada=0.289,adg=0.289,acr=0.289,avt=0.289,cra=0,crb=0,spb=0,hpb=0,hpa=0,ata=0,pd=0,mu=0},{}},zl=112793},
        {level="12,3",view={20115},re={warTech ={{p3 =2,index=1}},crazytank={{p1=7,index=2},{p3=3,index=3}}},attr={{pole=1,spd=2754,hp=115775,atk=24243,def=8293,bs=0.633,ca=0.154,da=0.128,dg=0.154,cr=0.154,vt=0.154,abs=0.292,aca=0.292,ada=0.292,adg=0.292,acr=0.292,avt=0.292,cra=0,crb=0,spb=0,hpb=0,hpa=0,ata=0,pd=0,mu=0},{}},zl=123592},
        {level="12,4",view={20115},re={warTech ={{p3 =2,index=1}},crazytank={{p1=7,index=2},{p3=3,index=3}}},attr={{pole=1,spd=2767,hp=116121,atk=24315,def=8318,bs=0.129,ca=0.744,da=0.129,dg=0.155,cr=0.155,vt=0.155,abs=0.295,aca=0.295,ada=0.295,adg=0.295,acr=0.295,avt=0.295,cra=0,crb=0,spb=0,hpb=0,hpa=0,ata=0,pd=0,mu=0},{}},zl=123961},
        {level="12,5",view={20115},re={warTech ={{p3 =2,index=1}},crazytank={{p1=7,index=2},{p3=3,index=3}}},attr={{pole=1,spd=2780,hp=117738,atk=24412,def=8351,bs=0.13,ca=0.157,da=0.643,dg=0.157,cr=0.157,vt=0.157,abs=0.297,aca=0.297,ada=0.297,adg=0.297,acr=0.297,avt=0.297,cra=0,crb=0,spb=0,hpb=0,hpa=0,ata=0,pd=0,mu=0},{}},zl=125417},
        {level="12,6",view={20115},re={warTech ={{p3 =2,index=1}},crazytank={{p1=7,index=2},{p3=3,index=3}}},attr={{pole=1,spd=2793,hp=94190,atk=22215,def=7600,bs=0.131,ca=0.158,da=0.131,dg=0.757,cr=0.158,vt=0.158,abs=0.3,aca=0.3,ada=0.3,adg=0.3,acr=0.3,avt=0.3,cra=0,crb=0,spb=0,hpb=0,hpa=0,ata=0,pd=0,mu=0},{}},zl=103337},
        {level="12,7",view={20115},re={warTech ={{p3 =2,index=1}},crazytank={{p1=7,index=2},{p3=3,index=3}}},attr={{pole=1,spd=2806,hp=105964,atk=23680,def=8101,bs=0.132,ca=0.159,da=0.132,dg=0.159,cr=0.763,vt=0.159,abs=0.303,aca=0.303,ada=0.303,adg=0.303,acr=0.303,avt=0.303,cra=0,crb=0,spb=0,hpb=0,hpa=0,ata=0,pd=0,mu=0},{}},zl=114787},
        {level="12,8",view={20115},re={warTech ={{p3 =2,index=1}},crazytank={{p1=7,index=2},{p3=3,index=3}}},attr={{pole=1,spd=2819,hp=118091,atk=24485,def=8376,bs=0.133,ca=0.161,da=0.133,dg=0.161,cr=0.161,vt=0.769,abs=0.305,aca=0.305,ada=0.305,adg=0.305,acr=0.305,avt=0.305,cra=0,crb=0,spb=0,hpb=0,hpa=0,ata=0,pd=0,mu=0},{}},zl=125793},
        {level="12,9",view={20115},re={warTech ={{p3 =2,index=1}},crazytank={{p1=7,index=2},{p3=3,index=3}}},attr={{pole=1,spd=2832,hp=118444,atk=24559,def=8401,bs=0.664,ca=0.163,da=0.135,dg=0.163,cr=0.163,vt=0.163,abs=0.308,aca=0.308,ada=0.308,adg=0.308,acr=0.308,avt=0.308,cra=0,crb=0,spb=0,hpb=0,hpa=0,ata=0,pd=0,mu=0},{}},zl=126170},
        {level="12,10",view={20115},re={warTech ={{p3 =2,index=1}},crazytank={{p1=7,index=2},{p3=3,index=3}}},attr={{pole=1,spd=2845,hp=120093,atk=27121,def=7591,bs=0.136,ca=0.781,da=0.136,dg=0.164,cr=0.164,vt=0.164,abs=0.311,aca=0.311,ada=0.311,adg=0.311,acr=0.311,avt=0.311,cra=0,crb=0,spb=0,hpb=0,hpa=0,ata=0,pd=0,mu=0},{}},zl=129004},
        {level="12,11",view={20115},re={warTech ={{p3 =2,index=1}},crazytank={{p1=7,index=2},{p3=3,index=3}}},attr={{pole=1,spd=2858,hp=96073,atk=22437,def=7676,bs=0.137,ca=0.165,da=0.674,dg=0.165,cr=0.165,vt=0.165,abs=0.313,aca=0.313,ada=0.313,adg=0.313,acr=0.313,avt=0.313,cra=0,crb=0,spb=0,hpb=0,hpa=0,ata=0,pd=0,mu=0},{}},zl=105155},
        {level="12,12",view={20115},re={warTech ={{p3 =2,index=1}},crazytank={{p1=7,index=2},{p3=3,index=3}}},attr={{pole=1,spd=2871,hp=108083,atk=23917,def=8182,bs=0.138,ca=0.167,da=0.138,dg=0.794,cr=0.167,vt=0.167,abs=0.316,aca=0.316,ada=0.316,adg=0.316,acr=0.316,avt=0.316,cra=0,crb=0,spb=0,hpb=0,hpa=0,ata=0,pd=0,mu=0},{}},zl=116818},
        {level="12,13",view={20115},re={warTech ={{p3 =2,index=1}},crazytank={{p1=7,index=2},{p3=3,index=3}}},attr={{pole=1,spd=2884,hp=120452,atk=24730,def=8460,bs=0.139,ca=0.168,da=0.139,dg=0.168,cr=0.8,vt=0.168,abs=0.319,aca=0.319,ada=0.319,adg=0.319,acr=0.319,avt=0.319,cra=0,crb=0,spb=0,hpb=0,hpa=0,ata=0,pd=0,mu=0},{}},zl=128035},
        {level="12,14",view={20115},re={warTech ={{p3 =2,index=1}},crazytank={{p1=7,index=2},{p3=3,index=3}}},attr={{pole=1,spd=2897,hp=120813,atk=24804,def=8485,bs=0.141,ca=0.17,da=0.141,dg=0.17,cr=0.17,vt=0.807,abs=0.322,aca=0.322,ada=0.322,adg=0.322,acr=0.322,avt=0.322,cra=0,crb=0,spb=0,hpb=0,hpa=0,ata=0,pd=0,mu=0},{}},zl=128418},
        {level="12,15",view={20115},re={warTech ={{p3 =2,index=1}},crazytank={{p1=7,index=2},{p3=3,index=3}}},attr={{pole=1,spd=2910,hp=122494,atk=24903,def=8519,bs=0.696,ca=0.171,da=0.142,dg=0.171,cr=0.171,vt=0.171,abs=0.325,aca=0.325,ada=0.325,adg=0.325,acr=0.325,avt=0.325,cra=0,crb=0,spb=0,hpb=0,hpa=0,ata=0,pd=0,mu=0},{}},zl=129930},
        {level="12,16",view={20115},re={warTech ={{p3 =2,index=1}},crazytank={{p1=7,index=2},{p3=3,index=3}}},attr={{pole=1,spd=2923,hp=97994,atk=22662,def=7752,bs=0.143,ca=0.819,da=0.143,dg=0.173,cr=0.173,vt=0.173,abs=0.327,aca=0.327,ada=0.327,adg=0.327,acr=0.327,avt=0.327,cra=0,crb=0,spb=0,hpb=0,hpa=0,ata=0,pd=0,mu=0},{}},zl=107006},
        {level="12,17",view={20115},re={warTech ={{p3 =2,index=1}},crazytank={{p1=7,index=2},{p3=3,index=3}}},attr={{pole=1,spd=2936,hp=110244,atk=24156,def=8263,bs=0.144,ca=0.174,da=0.707,dg=0.174,cr=0.174,vt=0.174,abs=0.33,aca=0.33,ada=0.33,adg=0.33,acr=0.33,avt=0.33,cra=0,crb=0,spb=0,hpb=0,hpa=0,ata=0,pd=0,mu=0},{}},zl=118885},
        {level="12,18",view={20115},re={warTech ={{p3 =2,index=1}},crazytank={{p1=7,index=2},{p3=3,index=3}}},attr={{pole=1,spd=2949,hp=122861,atk=24978,def=8545,bs=0.145,ca=0.176,da=0.145,dg=0.832,cr=0.176,vt=0.176,abs=0.333,aca=0.333,ada=0.333,adg=0.333,acr=0.333,avt=0.333,cra=0,crb=0,spb=0,hpb=0,hpa=0,ata=0,pd=0,mu=0},{}},zl=130320},
        {level="12,19",view={20115},re={warTech ={{p3 =2,index=1}},crazytank={{p1=7,index=2},{p3=3,index=3}}},attr={{pole=1,spd=2962,hp=123228,atk=25052,def=8570,bs=0.147,ca=0.177,da=0.147,dg=0.177,cr=0.839,vt=0.177,abs=0.336,aca=0.336,ada=0.336,adg=0.336,acr=0.336,avt=0.336,cra=0,crb=0,spb=0,hpb=0,hpa=0,ata=0,pd=0,mu=0},{}},zl=130708},
        {level="12,20",view={20115},re={warTech ={{p3 =2,index=1}},crazytank={{p1=7,index=2},{p3=3,index=3}}},attr={{pole=1,spd=2975,hp=124944,atk=27667,def=7743,bs=0.148,ca=0.179,da=0.148,dg=0.179,cr=0.179,vt=0.845,abs=0.339,aca=0.339,ada=0.339,adg=0.339,acr=0.339,avt=0.339,cra=0,crb=0,spb=0,hpb=0,hpa=0,ata=0,pd=0,mu=0},{}},zl=133628},
        {level="13,1",view={20115},re={warTech ={{p3 =2,index=1}},crazytank={{p1=8,index=2},{p3=3,index=3}}},attr={{pole=1,spd=2988,hp=99954,atk=22888,def=7830,bs=0.729,ca=0.18,da=0.149,dg=0.18,cr=0.18,vt=0.18,abs=0.341,aca=0.341,ada=0.341,adg=0.341,acr=0.341,avt=0.341,cra=0,crb=0,spb=0,hpb=0,hpa=0,ata=0,pd=0,mu=0},{}},zl=108893},
        {level="13,2",view={20115},re={warTech ={{p3 =2,index=1}},crazytank={{p1=8,index=2},{p3=3,index=3}}},attr={{pole=1,spd=3001,hp=112449,atk=24397,def=8346,bs=0.151,ca=0.858,da=0.151,dg=0.182,cr=0.182,vt=0.182,abs=0.345,aca=0.345,ada=0.345,adg=0.345,acr=0.345,avt=0.345,cra=0,crb=0,spb=0,hpb=0,hpa=0,ata=0,pd=0,mu=0},{}},zl=120993},
        {level="13,3",view={20115},re={warTech ={{p3 =2,index=1}},crazytank={{p1=8,index=2},{p3=3,index=3}}},attr={{pole=1,spd=3014,hp=125318,atk=25227,def=8630,bs=0.152,ca=0.183,da=0.74,dg=0.183,cr=0.183,vt=0.183,abs=0.347,aca=0.347,ada=0.347,adg=0.347,acr=0.347,avt=0.347,cra=0,crb=0,spb=0,hpb=0,hpa=0,ata=0,pd=0,mu=0},{}},zl=132645},
        {level="13,4",view={20115},re={warTech ={{p3 =2,index=1}},crazytank={{p1=8,index=2},{p3=3,index=3}}},attr={{pole=1,spd=3027,hp=125692,atk=25303,def=8656,bs=0.153,ca=0.185,da=0.153,dg=0.871,cr=0.185,vt=0.185,abs=0.35,aca=0.35,ada=0.35,adg=0.35,acr=0.35,avt=0.35,cra=0,crb=0,spb=0,hpb=0,hpa=0,ata=0,pd=0,mu=0},{}},zl=133042},
        {level="13,5",view={20115},re={warTech ={{p3 =2,index=1}},crazytank={{p1=8,index=2},{p3=3,index=3}}},attr={{pole=1,spd=3040,hp=127442,atk=25403,def=8690,bs=0.155,ca=0.186,da=0.155,dg=0.186,cr=0.878,vt=0.186,abs=0.353,aca=0.353,ada=0.353,adg=0.353,acr=0.353,avt=0.353,cra=0,crb=0,spb=0,hpb=0,hpa=0,ata=0,pd=0,mu=0},{}},zl=134612},
        {level="13,6",view={20115},re={warTech ={{p3 =2,index=1}},crazytank={{p1=8,index=2},{p3=3,index=3}}},attr={{pole=1,spd=3053,hp=101953,atk=23117,def=7908,bs=0.156,ca=0.188,da=0.156,dg=0.188,cr=0.188,vt=0.885,abs=0.356,aca=0.356,ada=0.356,adg=0.356,acr=0.356,avt=0.356,cra=0,crb=0,spb=0,hpb=0,hpa=0,ata=0,pd=0,mu=0},{}},zl=110815},
        {level="13,7",view={20115},re={warTech ={{p3 =2,index=1}},crazytank={{p1=8,index=2},{p3=3,index=3}}},attr={{pole=1,spd=3066,hp=114697,atk=24641,def=8430,bs=0.762,ca=0.189,da=0.157,dg=0.189,cr=0.189,vt=0.189,abs=0.359,aca=0.359,ada=0.359,adg=0.359,acr=0.359,avt=0.359,cra=0,crb=0,spb=0,hpb=0,hpa=0,ata=0,pd=0,mu=0},{}},zl=123140},
        {level="13,8",view={20115},re={warTech ={{p3 =2,index=1}},crazytank={{p1=8,index=2},{p3=3,index=3}}},attr={{pole=1,spd=3079,hp=127823,atk=25480,def=8716,bs=0.158,ca=0.899,da=0.158,dg=0.191,cr=0.191,vt=0.191,abs=0.362,aca=0.362,ada=0.362,adg=0.362,acr=0.362,avt=0.362,cra=0,crb=0,spb=0,hpb=0,hpa=0,ata=0,pd=0,mu=0},{}},zl=135015},
        {level="13,9",view={20115},re={warTech ={{p3 =2,index=1}},crazytank={{p1=8,index=2},{p3=3,index=3}}},attr={{pole=1,spd=3092,hp=128206,atk=25556,def=8742,bs=0.16,ca=0.192,da=0.773,dg=0.192,cr=0.192,vt=0.192,abs=0.365,aca=0.365,ada=0.365,adg=0.365,acr=0.365,avt=0.365,cra=0,crb=0,spb=0,hpb=0,hpa=0,ata=0,pd=0,mu=0},{}},zl=135420},
        {level="13,10",view={20115},re={warTech ={{p3 =2,index=1}},crazytank={{p1=8,index=2},{p3=3,index=3}}},attr={{pole=1,spd=3105,hp=129990,atk=28222,def=7899,bs=0.161,ca=0.194,da=0.161,dg=0.912,cr=0.194,vt=0.194,abs=0.368,aca=0.368,ada=0.368,adg=0.368,acr=0.368,avt=0.368,cra=0,crb=0,spb=0,hpb=0,hpa=0,ata=0,pd=0,mu=0},{}},zl=138425},
        {level="13,11",view={20115},re={warTech ={{p3 =2,index=1}},crazytank={{p1=8,index=2},{p3=3,index=3}}},attr={{pole=1,spd=3118,hp=103992,atk=23348,def=7987,bs=0.162,ca=0.195,da=0.162,dg=0.195,cr=0.919,vt=0.195,abs=0.371,aca=0.371,ada=0.371,adg=0.371,acr=0.371,avt=0.371,cra=0,crb=0,spb=0,hpb=0,hpa=0,ata=0,pd=0,mu=0},{}},zl=112772},
        {level="13,12",view={20115},re={warTech ={{p3 =2,index=1}},crazytank={{p1=8,index=2},{p3=3,index=3}}},attr={{pole=1,spd=3131,hp=116991,atk=24888,def=8514,bs=0.163,ca=0.197,da=0.163,dg=0.197,cr=0.197,vt=0.926,abs=0.373,aca=0.373,ada=0.373,adg=0.373,acr=0.373,avt=0.373,cra=0,crb=0,spb=0,hpb=0,hpa=0,ata=0,pd=0,mu=0},{}},zl=125327},
        {level="13,13",view={20115},re={warTech ={{p3 =2,index=1}},crazytank={{p1=8,index=2},{p3=3,index=3}}},attr={{pole=1,spd=3144,hp=130379,atk=25734,def=8804,bs=0.796,ca=0.199,da=0.165,dg=0.199,cr=0.199,vt=0.199,abs=0.377,aca=0.377,ada=0.377,adg=0.377,acr=0.377,avt=0.377,cra=0,crb=0,spb=0,hpb=0,hpa=0,ata=0,pd=0,mu=0},{}},zl=137430},
        {level="13,14",view={20115},re={warTech ={{p3 =2,index=1}},crazytank={{p1=8,index=2},{p3=3,index=3}}},attr={{pole=1,spd=3157,hp=130769,atk=25811,def=8830,bs=0.166,ca=0.939,da=0.166,dg=0.2,cr=0.2,vt=0.2,abs=0.38,aca=0.38,ada=0.38,adg=0.38,acr=0.38,avt=0.38,cra=0,crb=0,spb=0,hpb=0,hpa=0,ata=0,pd=0,mu=0},{}},zl=137841},
        {level="13,15",view={20115},re={warTech ={{p3 =2,index=1}},crazytank={{p1=8,index=2},{p3=3,index=3}}},attr={{pole=1,spd=3170,hp=132589,atk=25914,def=8865,bs=0.167,ca=0.202,da=0.808,dg=0.202,cr=0.202,vt=0.202,abs=0.383,aca=0.383,ada=0.383,adg=0.383,acr=0.383,avt=0.383,cra=0,crb=0,spb=0,hpb=0,hpa=0,ata=0,pd=0,mu=0},{}},zl=139473},
        {level="13,16",view={20115},re={warTech ={{p3 =2,index=1}},crazytank={{p1=8,index=2},{p3=3,index=3}}},attr={{pole=1,spd=3183,hp=106071,atk=23582,def=8067,bs=0.169,ca=0.204,da=0.169,dg=0.953,cr=0.204,vt=0.204,abs=0.386,aca=0.386,ada=0.386,adg=0.386,acr=0.386,avt=0.386,cra=0,crb=0,spb=0,hpb=0,hpa=0,ata=0,pd=0,mu=0},{}},zl=114766},
        {level="13,17",view={20115},re={warTech ={{p3 =2,index=1}},crazytank={{p1=8,index=2},{p3=3,index=3}}},attr={{pole=1,spd=3196,hp=119330,atk=25137,def=8599,bs=0.17,ca=0.205,da=0.17,dg=0.205,cr=0.96,vt=0.205,abs=0.389,aca=0.389,ada=0.389,adg=0.389,acr=0.389,avt=0.389,cra=0,crb=0,spb=0,hpb=0,hpa=0,ata=0,pd=0,mu=0},{}},zl=127555},
        {level="13,18",view={20115},re={warTech ={{p3 =2,index=1}},crazytank={{p1=8,index=2},{p3=3,index=3}}},attr={{pole=1,spd=3209,hp=132986,atk=25992,def=8892,bs=0.171,ca=0.207,da=0.171,dg=0.207,cr=0.207,vt=0.967,abs=0.392,aca=0.392,ada=0.392,adg=0.392,acr=0.392,avt=0.392,cra=0,crb=0,spb=0,hpb=0,hpa=0,ata=0,pd=0,mu=0},{}},zl=139891},
        {level="13,19",view={20115},re={warTech ={{p3 =2,index=1}},crazytank={{p1=8,index=2},{p3=3,index=3}}},attr={{pole=1,spd=3222,hp=133384,atk=26069,def=8918,bs=0.831,ca=0.208,da=0.173,dg=0.208,cr=0.208,vt=0.208,abs=0.395,aca=0.395,ada=0.395,adg=0.395,acr=0.395,avt=0.395,cra=0,crb=0,spb=0,hpb=0,hpa=0,ata=0,pd=0,mu=0},{}},zl=140309},
        {level="13,20",view={20115},re={warTech ={{p3 =2,index=1}},crazytank={{p1=8,index=2},{p3=3,index=3}}},attr={{pole=1,spd=3235,hp=135240,atk=28790,def=8058,bs=0.174,ca=0.981,da=0.174,dg=0.21,cr=0.21,vt=0.21,abs=0.398,aca=0.398,ada=0.398,adg=0.398,acr=0.398,avt=0.398,cra=0,crb=0,spb=0,hpb=0,hpa=0,ata=0,pd=0,mu=0},{}},zl=143406},
        {level="14,1",view={20115},re={warTech ={{p3 =2,index=1}},crazytank={{p1=8,index=2},{p3=3,index=3}}},attr={{pole=1,spd=3248,hp=108192,atk=23818,def=8148,bs=0.175,ca=0.212,da=0.843,dg=0.212,cr=0.212,vt=0.212,abs=0.401,aca=0.401,ada=0.401,adg=0.401,acr=0.401,avt=0.401,cra=0,crb=0,spb=0,hpb=0,hpa=0,ata=0,pd=0,mu=0},{}},zl=116798},
        {level="14,2",view={20115},re={warTech ={{p3 =2,index=1}},crazytank={{p1=8,index=2},{p3=3,index=3}}},attr={{pole=1,spd=3261,hp=121716,atk=25388,def=8685,bs=0.177,ca=0.213,da=0.177,dg=0.995,cr=0.213,vt=0.213,abs=0.404,aca=0.404,ada=0.404,adg=0.404,acr=0.404,avt=0.404,cra=0,crb=0,spb=0,hpb=0,hpa=0,ata=0,pd=0,mu=0},{}},zl=129824},
        {level="14,3",view={20115},re={warTech ={{p3 =2,index=1}},crazytank={{p1=8,index=2},{p3=3,index=3}}},attr={{pole=1,spd=3274,hp=135646,atk=26252,def=8981,bs=0.178,ca=0.215,da=0.178,dg=0.215,cr=1.002,vt=0.215,abs=0.408,aca=0.408,ada=0.408,adg=0.408,acr=0.408,avt=0.408,cra=0,crb=0,spb=0,hpb=0,hpa=0,ata=0,pd=0,mu=0},{}},zl=142399},
        {level="14,4",view={20115},re={warTech ={{p3 =2,index=1}},crazytank={{p1=8,index=2},{p3=3,index=3}}},attr={{pole=1,spd=3287,hp=136051,atk=26330,def=9007,bs=0.179,ca=0.217,da=0.179,dg=0.217,cr=0.217,vt=1.009,abs=0.411,aca=0.411,ada=0.411,adg=0.411,acr=0.411,avt=0.411,cra=0,crb=0,spb=0,hpb=0,hpa=0,ata=0,pd=0,mu=0},{}},zl=142823},
        {level="14,5",view={20115},re={warTech ={{p3 =2,index=1}},crazytank={{p1=8,index=2},{p3=3,index=3}}},attr={{pole=1,spd=3300,hp=137945,atk=26435,def=9043,bs=0.867,ca=0.218,da=0.181,dg=0.218,cr=0.218,vt=0.218,abs=0.413,aca=0.413,ada=0.413,adg=0.413,acr=0.413,avt=0.413,cra=0,crb=0,spb=0,hpb=0,hpa=0,ata=0,pd=0,mu=0},{}},zl=144519},
        {level="14,6",view={20115},re={warTech ={{p3 =2,index=1}},crazytank={{p1=8,index=2},{p3=3,index=3}}},attr={{pole=1,spd=3313,hp=110356,atk=24056,def=8229,bs=0.183,ca=1.023,da=0.183,dg=0.22,cr=0.22,vt=0.22,abs=0.417,aca=0.417,ada=0.417,adg=0.417,acr=0.417,avt=0.417,cra=0,crb=0,spb=0,hpb=0,hpa=0,ata=0,pd=0,mu=0},{}},zl=118867},
        {level="14,7",view={20115},re={warTech ={{p3 =2,index=1}},crazytank={{p1=8,index=2},{p3=3,index=3}}},attr={{pole=1,spd=3326,hp=124151,atk=25642,def=8772,bs=0.184,ca=0.222,da=0.879,dg=0.222,cr=0.222,vt=0.222,abs=0.42,aca=0.42,ada=0.42,adg=0.42,acr=0.42,avt=0.42,cra=0,crb=0,spb=0,hpb=0,hpa=0,ata=0,pd=0,mu=0},{}},zl=132137},
        {level="14,8",view={20115},re={warTech ={{p3 =2,index=1}},crazytank={{p1=8,index=2},{p3=3,index=3}}},attr={{pole=1,spd=3339,hp=138358,atk=26514,def=9070,bs=0.185,ca=0.223,da=0.185,dg=1.038,cr=0.223,vt=0.223,abs=0.423,aca=0.423,ada=0.423,adg=0.423,acr=0.423,avt=0.423,cra=0,crb=0,spb=0,hpb=0,hpa=0,ata=0,pd=0,mu=0},{}},zl=144951},
        {level="14,9",view={20115},re={warTech ={{p3 =2,index=1}},crazytank={{p1=8,index=2},{p3=3,index=3}}},attr={{pole=1,spd=3352,hp=138772,atk=26593,def=9097,bs=0.187,ca=0.225,da=0.187,dg=0.225,cr=1.045,vt=0.225,abs=0.426,aca=0.426,ada=0.426,adg=0.426,acr=0.426,avt=0.426,cra=0,crb=0,spb=0,hpb=0,hpa=0,ata=0,pd=0,mu=0},{}},zl=145385},
        {level="14,10",view={20115},re={warTech ={{p3 =2,index=1}},crazytank={{p1=8,index=2},{p3=3,index=3}}},attr={{pole=1,spd=3365,hp=140703,atk=29368,def=8220,bs=0.188,ca=0.226,da=0.188,dg=0.226,cr=0.226,vt=1.052,abs=0.429,aca=0.429,ada=0.429,adg=0.429,acr=0.429,avt=0.429,cra=0,crb=0,spb=0,hpb=0,hpa=0,ata=0,pd=0,mu=0},{}},zl=148575},
        {level="14,11",view={20115},re={warTech ={{p3 =2,index=1}},crazytank={{p1=8,index=2},{p3=3,index=3}}},attr={{pole=1,spd=3378,hp=112562,atk=24296,def=8312,bs=0.904,ca=0.229,da=0.189,dg=0.229,cr=0.229,vt=0.229,abs=0.433,aca=0.433,ada=0.433,adg=0.433,acr=0.433,avt=0.433,cra=0,crb=0,spb=0,hpb=0,hpa=0,ata=0,pd=0,mu=0},{}},zl=120975},
        {level="14,12",view={20115},re={warTech ={{p3 =2,index=1}},crazytank={{p1=8,index=2},{p3=3,index=3}}},attr={{pole=1,spd=3391,hp=126633,atk=25898,def=8860,bs=0.191,ca=1.067,da=0.191,dg=0.23,cr=0.23,vt=0.23,abs=0.436,aca=0.436,ada=0.436,adg=0.436,acr=0.436,avt=0.436,cra=0,crb=0,spb=0,hpb=0,hpa=0,ata=0,pd=0,mu=0},{}},zl=134492},
        {level="14,13",view={20115},re={warTech ={{p3 =2,index=1}},crazytank={{p1=8,index=2},{p3=3,index=3}}},attr={{pole=1,spd=3404,hp=141125,atk=26779,def=9161,bs=0.192,ca=0.232,da=0.916,dg=0.232,cr=0.232,vt=0.232,abs=0.439,aca=0.439,ada=0.439,adg=0.439,acr=0.439,avt=0.439,cra=0,crb=0,spb=0,hpb=0,hpa=0,ata=0,pd=0,mu=0},{}},zl=147554},
        {level="14,14",view={20115},re={warTech ={{p3 =2,index=1}},crazytank={{p1=8,index=2},{p3=3,index=3}}},attr={{pole=1,spd=3417,hp=141547,atk=26859,def=9188,bs=0.194,ca=0.233,da=0.194,dg=1.081,cr=0.233,vt=0.233,abs=0.443,aca=0.443,ada=0.443,adg=0.443,acr=0.443,avt=0.443,cra=0,crb=0,spb=0,hpb=0,hpa=0,ata=0,pd=0,mu=0},{}},zl=147995},
        {level="14,15",view={20115},re={warTech ={{p3 =2,index=1}},crazytank={{p1=8,index=2},{p3=3,index=3}}},attr={{pole=1,spd=3430,hp=143517,atk=26966,def=9225,bs=0.195,ca=0.235,da=0.195,dg=0.235,cr=1.089,vt=0.235,abs=0.446,aca=0.446,ada=0.446,adg=0.446,acr=0.446,avt=0.446,cra=0,crb=0,spb=0,hpb=0,hpa=0,ata=0,pd=0,mu=0},{}},zl=149756},
        {level="14,16",view={20115},re={warTech ={{p3 =2,index=1}},crazytank={{p1=8,index=2},{p3=3,index=3}}},attr={{pole=1,spd=3443,hp=114813,atk=24539,def=8395,bs=0.196,ca=0.237,da=0.196,dg=0.237,cr=0.237,vt=1.096,abs=0.449,aca=0.449,ada=0.449,adg=0.449,acr=0.449,avt=0.449,cra=0,crb=0,spb=0,hpb=0,hpa=0,ata=0,pd=0,mu=0},{}},zl=123122},
        {level="14,17",view={20115},re={warTech ={{p3 =2,index=1}},crazytank={{p1=8,index=2},{p3=3,index=3}}},attr={{pole=1,spd=3456,hp=129165,atk=26157,def=8948,bs=0.941,ca=0.239,da=0.198,dg=0.239,cr=0.239,vt=0.239,abs=0.452,aca=0.452,ada=0.452,adg=0.452,acr=0.452,avt=0.452,cra=0,crb=0,spb=0,hpb=0,hpa=0,ata=0,pd=0,mu=0},{}},zl=136891},
        {level="14,18",view={20115},re={warTech ={{p3 =2,index=1}},crazytank={{p1=8,index=2},{p3=3,index=3}}},attr={{pole=1,spd=3469,hp=143947,atk=27047,def=9253,bs=0.199,ca=1.111,da=0.199,dg=0.24,cr=0.24,vt=0.24,abs=0.455,aca=0.455,ada=0.455,adg=0.455,acr=0.455,avt=0.455,cra=0,crb=0,spb=0,hpb=0,hpa=0,ata=0,pd=0,mu=0},{}},zl=150205},
        {level="14,19",view={20115},re={warTech ={{p3 =2,index=1}},crazytank={{p1=8,index=2},{p3=3,index=3}}},attr={{pole=1,spd=3482,hp=144378,atk=27128,def=9280,bs=0.201,ca=0.242,da=0.953,dg=0.242,cr=0.242,vt=0.242,abs=0.459,aca=0.459,ada=0.459,adg=0.459,acr=0.459,avt=0.459,cra=0,crb=0,spb=0,hpb=0,hpa=0,ata=0,pd=0,mu=0},{}},zl=150655},
        {level="14,20",view={20115},re={warTech ={{p3 =2,index=1}},crazytank={{p1=8,index=2},{p3=3,index=3}}},attr={{pole=1,spd=3495,hp=146387,atk=29959,def=8385,bs=0.202,ca=0.244,da=0.202,dg=1.126,cr=0.244,vt=0.244,abs=0.462,aca=0.462,ada=0.462,adg=0.462,acr=0.462,avt=0.462,cra=0,crb=0,spb=0,hpb=0,hpa=0,ata=0,pd=0,mu=0},{}},zl=153942},
        {level="15,1",view={20115},re={warTech ={{p3 =2,index=1}},crazytank={{p1=8,index=2},{p3=3,index=3}}},attr={{pole=1,spd=3508,hp=133212,atk=24785,def=8479,bs=0.203,ca=0.245,da=0.203,dg=0.245,cr=1.133,vt=0.245,abs=0.465,aca=0.465,ada=0.465,adg=0.465,acr=0.465,avt=0.465,cra=0,crb=0,spb=0,hpb=0,hpa=0,ata=0,pd=0,mu=0},{}},zl=138730},
        {level="15,2",view={20115},re={warTech ={{p3 =2,index=1}},crazytank={{p1=8,index=2},{p3=3,index=3}}},attr={{pole=1,spd=3521,hp=141995,atk=26419,def=9038,bs=0.205,ca=0.247,da=0.205,dg=0.247,cr=0.247,vt=1.141,abs=0.469,aca=0.469,ada=0.469,adg=0.469,acr=0.469,avt=0.469,cra=0,crb=0,spb=0,hpb=0,hpa=0,ata=0,pd=0,mu=0},{}},zl=147876},
        {level="15,3",view={20115},re={warTech ={{p3 =2,index=1}},crazytank={{p1=8,index=2},{p3=3,index=3}}},attr={{pole=1,spd=3534,hp=146825,atk=27318,def=9345,bs=0.979,ca=0.249,da=0.206,dg=0.249,cr=0.249,vt=0.249,abs=0.472,aca=0.472,ada=0.472,adg=0.472,acr=0.472,avt=0.472,cra=0,crb=0,spb=0,hpb=0,hpa=0,ata=0,pd=0,mu=0},{}},zl=152906},
        {level="15,4",view={20115},re={warTech ={{p3 =2,index=1}},crazytank={{p1=8,index=2},{p3=3,index=3}}},attr={{pole=1,spd=3547,hp=147265,atk=27399,def=9373,bs=0.208,ca=1.157,da=0.208,dg=0.251,cr=0.251,vt=0.251,abs=0.476,aca=0.476,ada=0.476,adg=0.476,acr=0.476,avt=0.476,cra=0,crb=0,spb=0,hpb=0,hpa=0,ata=0,pd=0,mu=0},{}},zl=153364},
        {level="15,5",view={20115},re={warTech ={{p3 =2,index=1}},crazytank={{p1=8,index=2},{p3=3,index=3}}},attr={{pole=1,spd=3560,hp=147850,atk=27508,def=9410,bs=0.209,ca=0.253,da=0.991,dg=0.253,cr=0.253,vt=0.253,abs=0.479,aca=0.479,ada=0.479,adg=0.479,acr=0.479,avt=0.479,cra=0,crb=0,spb=0,hpb=0,hpa=0,ata=0,pd=0,mu=0},{}},zl=153973},
        {level="15,6",view={20115},re={warTech ={{p3 =2,index=1}},crazytank={{p1=8,index=2},{p3=3,index=3}}},attr={{pole=1,spd=3573,hp=134543,atk=25032,def=8563,bs=0.211,ca=0.254,da=0.211,dg=1.172,cr=0.254,vt=0.254,abs=0.482,aca=0.482,ada=0.482,adg=0.482,acr=0.482,avt=0.482,cra=0,crb=0,spb=0,hpb=0,hpa=0,ata=0,pd=0,mu=0},{}},zl=140115},
        {level="15,7",view={20115},re={warTech ={{p3 =2,index=1}},crazytank={{p1=8,index=2},{p3=3,index=3}}},attr={{pole=1,spd=3586,hp=143414,atk=26683,def=9128,bs=0.212,ca=0.257,da=0.212,dg=0.257,cr=1.18,vt=0.257,abs=0.486,aca=0.486,ada=0.486,adg=0.486,acr=0.486,avt=0.486,cra=0,crb=0,spb=0,hpb=0,hpa=0,ata=0,pd=0,mu=0},{}},zl=149354},
        {level="15,8",view={20115},re={warTech ={{p3 =2,index=1}},crazytank={{p1=8,index=2},{p3=3,index=3}}},attr={{pole=1,spd=3599,hp=148293,atk=27591,def=9439,bs=0.214,ca=0.258,da=0.214,dg=0.258,cr=0.258,vt=1.188,abs=0.489,aca=0.489,ada=0.489,adg=0.489,acr=0.489,avt=0.489,cra=0,crb=0,spb=0,hpb=0,hpa=0,ata=0,pd=0,mu=0},{}},zl=154435},
        {level="15,9",view={20115},re={warTech ={{p3 =2,index=1}},crazytank={{p1=8,index=2},{p3=3,index=3}}},attr={{pole=1,spd=3612,hp=148737,atk=27673,def=9467,bs=1.017,ca=0.26,da=0.216,dg=0.26,cr=0.26,vt=0.26,abs=0.492,aca=0.492,ada=0.492,adg=0.492,acr=0.492,avt=0.492,cra=0,crb=0,spb=0,hpb=0,hpa=0,ata=0,pd=0,mu=0},{}},zl=154897},
        {level="15,10",view={20115},re={warTech ={{p3 =2,index=1}},crazytank={{p1=8,index=2},{p3=3,index=3}}},attr={{pole=1,spd=3625,hp=149328,atk=30561,def=8554,bs=0.217,ca=1.203,da=0.217,dg=0.261,cr=0.261,vt=0.261,abs=0.496,aca=0.496,ada=0.496,adg=0.496,acr=0.496,avt=0.496,cra=0,crb=0,spb=0,hpb=0,hpa=0,ata=0,pd=0,mu=0},{}},zl=157035},
        {level="15,11",view={20115},re={warTech ={{p3 =2,index=1}},crazytank={{p1=8,index=2},{p3=3,index=3}}},attr={{pole=1,spd=3638,hp=135888,atk=25283,def=8649,bs=0.219,ca=0.264,da=1.03,dg=0.264,cr=0.264,vt=0.264,abs=0.499,aca=0.499,ada=0.499,adg=0.499,acr=0.499,avt=0.499,cra=0,crb=0,spb=0,hpb=0,hpa=0,ata=0,pd=0,mu=0},{}},zl=141516},
        {level="15,12",view={20115},re={warTech ={{p3 =2,index=1}},crazytank={{p1=8,index=2},{p3=3,index=3}}},attr={{pole=1,spd=3651,hp=144848,atk=26950,def=9219,bs=0.22,ca=0.265,da=0.22,dg=1.219,cr=0.265,vt=0.265,abs=0.503,aca=0.503,ada=0.503,adg=0.503,acr=0.503,avt=0.503,cra=0,crb=0,spb=0,hpb=0,hpa=0,ata=0,pd=0,mu=0},{}},zl=150847},
        {level="15,13",view={20115},re={warTech ={{p3 =2,index=1}},crazytank={{p1=8,index=2},{p3=3,index=3}}},attr={{pole=1,spd=3664,hp=149776,atk=27867,def=9533,bs=0.222,ca=0.267,da=0.222,dg=0.267,cr=1.226,vt=0.267,abs=0.506,aca=0.506,ada=0.506,adg=0.506,acr=0.506,avt=0.506,cra=0,crb=0,spb=0,hpb=0,hpa=0,ata=0,pd=0,mu=0},{}},zl=155980},
        {level="15,14",view={20115},re={warTech ={{p3 =2,index=1}},crazytank={{p1=8,index=2},{p3=3,index=3}}},attr={{pole=1,spd=3677,hp=150224,atk=27950,def=9562,bs=0.223,ca=0.269,da=0.223,dg=0.269,cr=0.269,vt=1.234,abs=0.51,aca=0.51,ada=0.51,adg=0.51,acr=0.51,avt=0.51,cra=0,crb=0,spb=0,hpb=0,hpa=0,ata=0,pd=0,mu=0},{}},zl=156446},
        {level="15,15",view={20115},re={warTech ={{p3 =2,index=1}},crazytank={{p1=8,index=2},{p3=3,index=3}}},attr={{pole=1,spd=3690,hp=150821,atk=28061,def=9600,bs=1.057,ca=0.271,da=0.225,dg=0.271,cr=0.271,vt=0.271,abs=0.514,aca=0.514,ada=0.514,adg=0.514,acr=0.514,avt=0.514,cra=0,crb=0,spb=0,hpb=0,hpa=0,ata=0,pd=0,mu=0},{}},zl=157068},
        {level="15,16",view={20115},re={warTech ={{p3 =2,index=1}},crazytank={{p1=8,index=2},{p3=3,index=3}}},attr={{pole=1,spd=3703,hp=137246,atk=25536,def=8736,bs=0.226,ca=1.25,da=0.226,dg=0.273,cr=0.273,vt=0.273,abs=0.517,aca=0.517,ada=0.517,adg=0.517,acr=0.517,avt=0.517,cra=0,crb=0,spb=0,hpb=0,hpa=0,ata=0,pd=0,mu=0},{}},zl=142931},
        {level="15,17",view={20115},re={warTech ={{p3 =2,index=1}},crazytank={{p1=8,index=2},{p3=3,index=3}}},attr={{pole=1,spd=3716,hp=146296,atk=27219,def=9312,bs=0.228,ca=0.274,da=1.07,dg=0.274,cr=0.274,vt=0.274,abs=0.521,aca=0.521,ada=0.521,adg=0.521,acr=0.521,avt=0.521,cra=0,crb=0,spb=0,hpb=0,hpa=0,ata=0,pd=0,mu=0},{}},zl=152355},
        {level="15,18",view={20115},re={warTech ={{p3 =2,index=1}},crazytank={{p1=8,index=2},{p3=3,index=3}}},attr={{pole=1,spd=3729,hp=151273,atk=28145,def=9628,bs=0.229,ca=0.276,da=0.229,dg=1.266,cr=0.276,vt=0.276,abs=0.524,aca=0.524,ada=0.524,adg=0.524,acr=0.524,avt=0.524,cra=0,crb=0,spb=0,hpb=0,hpa=0,ata=0,pd=0,mu=0},{}},zl=157538},
        {level="15,19",view={20115},re={warTech ={{p3 =2,index=1}},crazytank={{p1=8,index=2},{p3=3,index=3}}},attr={{pole=1,spd=3742,hp=151725,atk=28230,def=9657,bs=0.231,ca=0.279,da=0.231,dg=0.279,cr=1.274,vt=0.279,abs=0.527,aca=0.527,ada=0.527,adg=0.527,acr=0.527,avt=0.527,cra=0,crb=0,spb=0,hpb=0,hpa=0,ata=0,pd=0,mu=0},{}},zl=158010},
        {level="15,20",view={20115},re={warTech ={{p3 =2,index=1}},crazytank={{p1=8,index=2},{p3=3,index=3}}},attr={{pole=1,spd=3755,hp=152329,atk=31176,def=8726,bs=0.232,ca=0.28,da=0.232,dg=0.28,cr=0.28,vt=1.282,abs=0.531,aca=0.531,ada=0.531,adg=0.531,acr=0.531,avt=0.531,cra=0,crb=0,spb=0,hpb=0,hpa=0,ata=0,pd=0,mu=0},{}},zl=160192},
        {level="16,1",view={20115},re={warTech ={{p3 =2,index=1}},crazytank={{p1=9,index=2},{p3=3,index=3}}},attr={{pole=1,spd=3768,hp=138619,atk=25791,def=8823,bs=1.097,ca=0.282,da=0.234,dg=0.282,cr=0.282,vt=0.282,abs=0.535,aca=0.535,ada=0.535,adg=0.535,acr=0.535,avt=0.535,cra=0,crb=0,spb=0,hpb=0,hpa=0,ata=0,pd=0,mu=0},{}},zl=144360},
        {level="16,2",view={20115},re={warTech ={{p3 =2,index=1}},crazytank={{p1=9,index=2},{p3=3,index=3}}},attr={{pole=1,spd=3781,hp=147758,atk=27492,def=9405,bs=0.235,ca=1.298,da=0.235,dg=0.284,cr=0.284,vt=0.284,abs=0.538,aca=0.538,ada=0.538,adg=0.538,acr=0.538,avt=0.538,cra=0,crb=0,spb=0,hpb=0,hpa=0,ata=0,pd=0,mu=0},{}},zl=153879},
        {level="16,3",view={20115},re={warTech ={{p3 =2,index=1}},crazytank={{p1=9,index=2},{p3=3,index=3}}},attr={{pole=1,spd=3794,hp=152785,atk=28427,def=9725,bs=0.237,ca=0.286,da=1.111,dg=0.286,cr=0.286,vt=0.286,abs=0.542,aca=0.542,ada=0.542,adg=0.542,acr=0.542,avt=0.542,cra=0,crb=0,spb=0,hpb=0,hpa=0,ata=0,pd=0,mu=0},{}},zl=159114},
        {level="16,4",view={20115},re={warTech ={{p3 =2,index=1}},crazytank={{p1=9,index=2},{p3=3,index=3}}},attr={{pole=1,spd=3807,hp=153243,atk=28512,def=9754,bs=0.239,ca=0.288,da=0.239,dg=1.314,cr=0.288,vt=0.288,abs=0.545,aca=0.545,ada=0.545,adg=0.545,acr=0.545,avt=0.545,cra=0,crb=0,spb=0,hpb=0,hpa=0,ata=0,pd=0,mu=0},{}},zl=159590},
        {level="16,5",view={20115},re={warTech ={{p3 =2,index=1}},crazytank={{p1=9,index=2},{p3=3,index=3}}},attr={{pole=1,spd=3820,hp=153852,atk=28625,def=9793,bs=0.24,ca=0.289,da=0.24,dg=0.289,cr=1.322,vt=0.289,abs=0.549,aca=0.549,ada=0.549,adg=0.549,acr=0.549,avt=0.549,cra=0,crb=0,spb=0,hpb=0,hpa=0,ata=0,pd=0,mu=0},{}},zl=160225},
        {level="16,6",view={20115},re={warTech ={{p3 =2,index=1}},crazytank={{p1=9,index=2},{p3=3,index=3}}},attr={{pole=1,spd=3833,hp=140005,atk=26049,def=8911,bs=0.242,ca=0.292,da=0.242,dg=0.292,cr=0.292,vt=1.33,abs=0.553,aca=0.553,ada=0.553,adg=0.553,acr=0.553,avt=0.553,cra=0,crb=0,spb=0,hpb=0,hpa=0,ata=0,pd=0,mu=0},{}},zl=145804},
        {level="16,7",view={20115},re={warTech ={{p3 =2,index=1}},crazytank={{p1=9,index=2},{p3=3,index=3}}},attr={{pole=1,spd=3846,hp=149236,atk=27766,def=9499,bs=1.138,ca=0.294,da=0.243,dg=0.294,cr=0.294,vt=0.294,abs=0.556,aca=0.556,ada=0.556,adg=0.556,acr=0.556,avt=0.556,cra=0,crb=0,spb=0,hpb=0,hpa=0,ata=0,pd=0,mu=0},{}},zl=155417},
        {level="16,8",view={20115},re={warTech ={{p3 =2,index=1}},crazytank={{p1=9,index=2},{p3=3,index=3}}},attr={{pole=1,spd=3859,hp=154314,atk=28711,def=9822,bs=0.245,ca=1.347,da=0.245,dg=0.295,cr=0.295,vt=0.295,abs=0.56,aca=0.56,ada=0.56,adg=0.56,acr=0.56,avt=0.56,cra=0,crb=0,spb=0,hpb=0,hpa=0,ata=0,pd=0,mu=0},{}},zl=160705},
        {level="16,9",view={20115},re={warTech ={{p3 =2,index=1}},crazytank={{p1=9,index=2},{p3=3,index=3}}},attr={{pole=1,spd=3872,hp=154775,atk=28797,def=9851,bs=0.246,ca=0.297,da=1.152,dg=0.297,cr=0.297,vt=0.297,abs=0.564,aca=0.564,ada=0.564,adg=0.564,acr=0.564,avt=0.564,cra=0,crb=0,spb=0,hpb=0,hpa=0,ata=0,pd=0,mu=0},{}},zl=161185},
        {level="16,10",view={20115},re={warTech ={{p3 =2,index=1}},crazytank={{p1=9,index=2},{p3=3,index=3}}},attr={{pole=1,spd=3885,hp=155391,atk=31802,def=8901,bs=0.248,ca=0.3,da=0.248,dg=1.363,cr=0.3,vt=0.3,abs=0.567,aca=0.567,ada=0.567,adg=0.567,acr=0.567,avt=0.567,cra=0,crb=0,spb=0,hpb=0,hpa=0,ata=0,pd=0,mu=0},{}},zl=163411},
        {level="16,11",view={20115},re={warTech ={{p3 =2,index=1}},crazytank={{p1=9,index=2},{p3=3,index=3}}},attr={{pole=1,spd=3898,hp=141405,atk=26309,def=9000,bs=0.249,ca=0.301,da=0.249,dg=0.301,cr=1.371,vt=0.301,abs=0.571,aca=0.571,ada=0.571,adg=0.571,acr=0.571,avt=0.571,cra=0,crb=0,spb=0,hpb=0,hpa=0,ata=0,pd=0,mu=0},{}},zl=147261},
        {level="16,12",view={20115},re={warTech ={{p3 =2,index=1}},crazytank={{p1=9,index=2},{p3=3,index=3}}},attr={{pole=1,spd=3911,hp=150728,atk=28044,def=9594,bs=0.252,ca=0.303,da=0.252,dg=0.303,cr=0.303,vt=1.38,abs=0.575,aca=0.575,ada=0.575,adg=0.575,acr=0.575,avt=0.575,cra=0,crb=0,spb=0,hpb=0,hpa=0,ata=0,pd=0,mu=0},{}},zl=156971},
        {level="16,13",view={20115},re={warTech ={{p3 =2,index=1}},crazytank={{p1=9,index=2},{p3=3,index=3}}},attr={{pole=1,spd=3924,hp=155856,atk=28998,def=9920,bs=1.18,ca=0.305,da=0.253,dg=0.305,cr=0.305,vt=0.305,abs=0.579,aca=0.579,ada=0.579,adg=0.579,acr=0.579,avt=0.579,cra=0,crb=0,spb=0,hpb=0,hpa=0,ata=0,pd=0,mu=0},{}},zl=162311},
        {level="16,14",view={20115},re={warTech ={{p3 =2,index=1}},crazytank={{p1=9,index=2},{p3=3,index=3}}},attr={{pole=1,spd=3937,hp=156322,atk=29085,def=9950,bs=0.255,ca=1.396,da=0.255,dg=0.308,cr=0.308,vt=0.308,abs=0.582,aca=0.582,ada=0.582,adg=0.582,acr=0.582,avt=0.582,cra=0,crb=0,spb=0,hpb=0,hpa=0,ata=0,pd=0,mu=0},{}},zl=162797},
        {level="16,15",view={20115},re={warTech ={{p3 =2,index=1}},crazytank={{p1=9,index=2},{p3=3,index=3}}},attr={{pole=1,spd=3950,hp=156944,atk=29201,def=9989,bs=0.257,ca=0.309,da=1.194,dg=0.309,cr=0.309,vt=0.309,abs=0.586,aca=0.586,ada=0.586,adg=0.586,acr=0.586,avt=0.586,cra=0,crb=0,spb=0,hpb=0,hpa=0,ata=0,pd=0,mu=0},{}},zl=163445},
        {level="16,16",view={20115},re={warTech ={{p3 =2,index=1}},crazytank={{p1=9,index=2},{p3=3,index=3}}},attr={{pole=1,spd=3963,hp=142819,atk=26573,def=9090,bs=0.258,ca=0.311,da=0.258,dg=1.413,cr=0.311,vt=0.311,abs=0.59,aca=0.59,ada=0.59,adg=0.59,acr=0.59,avt=0.59,cra=0,crb=0,spb=0,hpb=0,hpa=0,ata=0,pd=0,mu=0},{}},zl=148735},
        {level="16,17",view={20115},re={warTech ={{p3 =2,index=1}},crazytank={{p1=9,index=2},{p3=3,index=3}}},attr={{pole=1,spd=3976,hp=152235,atk=28325,def=9690,bs=0.26,ca=0.313,da=0.26,dg=0.313,cr=1.422,vt=0.313,abs=0.593,aca=0.593,ada=0.593,adg=0.593,acr=0.593,avt=0.593,cra=0,crb=0,spb=0,hpb=0,hpa=0,ata=0,pd=0,mu=0},{}},zl=158541},
        {level="16,18",view={20115},re={warTech ={{p3 =2,index=1}},crazytank={{p1=9,index=2},{p3=3,index=3}}},attr={{pole=1,spd=3989,hp=157414,atk=29288,def=10019,bs=0.262,ca=0.315,da=0.262,dg=0.315,cr=0.315,vt=1.431,abs=0.598,aca=0.598,ada=0.598,adg=0.598,acr=0.598,avt=0.598,cra=0,crb=0,spb=0,hpb=0,hpa=0,ata=0,pd=0,mu=0},{}},zl=163934},
        {level="16,19",view={20115},re={warTech ={{p3 =2,index=1}},crazytank={{p1=9,index=2},{p3=3,index=3}}},attr={{pole=1,spd=4002,hp=157885,atk=29376,def=10049,bs=1.222,ca=0.317,da=0.263,dg=0.317,cr=0.317,vt=0.317,abs=0.601,aca=0.601,ada=0.601,adg=0.601,acr=0.601,avt=0.601,cra=0,crb=0,spb=0,hpb=0,hpa=0,ata=0,pd=0,mu=0},{}},zl=164425},
        {level="16,20",view={20115},re={warTech ={{p3 =2,index=1}},crazytank={{p1=9,index=2},{p3=3,index=3}}},attr={{pole=1,spd=4015,hp=158513,atk=32442,def=9080,bs=0.265,ca=1.448,da=0.265,dg=0.319,cr=0.319,vt=0.319,abs=0.605,aca=0.605,ada=0.605,adg=0.605,acr=0.605,avt=0.605,cra=0,crb=0,spb=0,hpb=0,hpa=0,ata=0,pd=0,mu=0},{}},zl=166695},
        {level="17,1",view={20115},re={warTech ={{p3 =2,index=1}},crazytank={{p1=9,index=2},{p3=3,index=3}}},attr={{pole=1,spd=4028,hp=144247,atk=26838,def=9181,bs=1.166,ca=0.3,da=0.249,dg=0.3,cr=0.3,vt=0.3,abs=0.568,aca=0.568,ada=0.568,adg=0.568,acr=0.568,avt=0.568,cra=0,crb=0,spb=0,hpb=0,hpa=0,ata=0,pd=0,mu=0},{}},zl=150221},
        {level="17,2",view={20115},re={warTech ={{p3 =2,index=1}},crazytank={{p1=9,index=2},{p3=3,index=3}}},attr={{pole=1,spd=4041,hp=153758,atk=28608,def=9787,bs=0.25,ca=1.379,da=0.25,dg=0.302,cr=0.302,vt=0.302,abs=0.572,aca=0.572,ada=0.572,adg=0.572,acr=0.572,avt=0.572,cra=0,crb=0,spb=0,hpb=0,hpa=0,ata=0,pd=0,mu=0},{}},zl=160127},
        {level="17,3",view={20115},re={warTech ={{p3 =2,index=1}},crazytank={{p1=9,index=2},{p3=3,index=3}}},attr={{pole=1,spd=4054,hp=158989,atk=29581,def=10120,bs=0.252,ca=0.304,da=1.18,dg=0.304,cr=0.304,vt=0.304,abs=0.576,aca=0.576,ada=0.576,adg=0.576,acr=0.576,avt=0.576,cra=0,crb=0,spb=0,hpb=0,hpa=0,ata=0,pd=0,mu=0},{}},zl=165575},
        {level="17,4",view={20115},re={warTech ={{p3 =2,index=1}},crazytank={{p1=9,index=2},{p3=3,index=3}}},attr={{pole=1,spd=4067,hp=159464,atk=29670,def=10150,bs=0.253,ca=0.306,da=0.253,dg=1.396,cr=0.306,vt=0.306,abs=0.579,aca=0.579,ada=0.579,adg=0.579,acr=0.579,avt=0.579,cra=0,crb=0,spb=0,hpb=0,hpa=0,ata=0,pd=0,mu=0},{}},zl=166070},
        {level="17,5",view={20115},re={warTech ={{p3 =2,index=1}},crazytank={{p1=9,index=2},{p3=3,index=3}}},attr={{pole=1,spd=4080,hp=160098,atk=29788,def=10190,bs=0.255,ca=0.307,da=0.255,dg=0.307,cr=1.404,vt=0.307,abs=0.583,aca=0.583,ada=0.583,adg=0.583,acr=0.583,avt=0.583,cra=0,crb=0,spb=0,hpb=0,hpa=0,ata=0,pd=0,mu=0},{}},zl=166730},
        {level="17,6",view={20115},re={warTech ={{p3 =2,index=1}},crazytank={{p1=9,index=2},{p3=3,index=3}}},attr={{pole=1,spd=4093,hp=145689,atk=27107,def=9273,bs=0.257,ca=0.31,da=0.257,dg=0.31,cr=0.31,vt=1.412,abs=0.587,aca=0.587,ada=0.587,adg=0.587,acr=0.587,avt=0.587,cra=0,crb=0,spb=0,hpb=0,hpa=0,ata=0,pd=0,mu=0},{}},zl=151724},
        {level="17,7",view={20115},re={warTech ={{p3 =2,index=1}},crazytank={{p1=9,index=2},{p3=3,index=3}}},attr={{pole=1,spd=4106,hp=155295,atk=28894,def=9884,bs=1.208,ca=0.312,da=0.258,dg=0.312,cr=0.312,vt=0.312,abs=0.59,aca=0.59,ada=0.59,adg=0.59,acr=0.59,avt=0.59,cra=0,crb=0,spb=0,hpb=0,hpa=0,ata=0,pd=0,mu=0},{}},zl=161727},
        {level="17,8",view={20115},re={warTech ={{p3 =2,index=1}},crazytank={{p1=9,index=2},{p3=3,index=3}}},attr={{pole=1,spd=4119,hp=160578,atk=29877,def=10221,bs=0.26,ca=1.429,da=0.26,dg=0.314,cr=0.314,vt=0.314,abs=0.595,aca=0.595,ada=0.595,adg=0.595,acr=0.595,avt=0.595,cra=0,crb=0,spb=0,hpb=0,hpa=0,ata=0,pd=0,mu=0},{}},zl=167230},
        {level="17,9",view={20115},re={warTech ={{p3 =2,index=1}},crazytank={{p1=9,index=2},{p3=3,index=3}}},attr={{pole=1,spd=4132,hp=161058,atk=29966,def=10251,bs=0.261,ca=0.315,da=1.223,dg=0.315,cr=0.315,vt=0.315,abs=0.598,aca=0.598,ada=0.598,adg=0.598,acr=0.598,avt=0.598,cra=0,crb=0,spb=0,hpb=0,hpa=0,ata=0,pd=0,mu=0},{}},zl=167729},
        {level="17,10",view={20115},re={warTech ={{p3 =2,index=1}},crazytank={{p1=9,index=2},{p3=3,index=3}}},attr={{pole=1,spd=4145,hp=161698,atk=33093,def=9262,bs=0.263,ca=0.318,da=0.263,dg=1.446,cr=0.318,vt=0.318,abs=0.602,aca=0.602,ada=0.602,adg=0.602,acr=0.602,avt=0.602,cra=0,crb=0,spb=0,hpb=0,hpa=0,ata=0,pd=0,mu=0},{}},zl=170044},
        {level="17,11",view={20115},re={warTech ={{p3 =2,index=1}},crazytank={{p1=9,index=2},{p3=3,index=3}}},attr={{pole=1,spd=4158,hp=147145,atk=27378,def=9366,bs=0.265,ca=0.32,da=0.265,dg=0.32,cr=1.455,vt=0.32,abs=0.606,aca=0.606,ada=0.606,adg=0.606,acr=0.606,avt=0.606,cra=0,crb=0,spb=0,hpb=0,hpa=0,ata=0,pd=0,mu=0},{}},zl=153240},
        {level="17,12",view={20115},re={warTech ={{p3 =2,index=1}},crazytank={{p1=9,index=2},{p3=3,index=3}}},attr={{pole=1,spd=4171,hp=156847,atk=29183,def=9983,bs=0.267,ca=0.322,da=0.267,dg=0.322,cr=0.322,vt=1.463,abs=0.609,aca=0.609,ada=0.609,adg=0.609,acr=0.609,avt=0.609,cra=0,crb=0,spb=0,hpb=0,hpa=0,ata=0,pd=0,mu=0},{}},zl=163344},
        {level="17,13",view={20115},re={warTech ={{p3 =2,index=1}},crazytank={{p1=9,index=2},{p3=3,index=3}}},attr={{pole=1,spd=4184,hp=162183,atk=30176,def=10323,bs=1.251,ca=0.323,da=0.269,dg=0.323,cr=0.323,vt=0.323,abs=0.614,aca=0.614,ada=0.614,adg=0.614,acr=0.614,avt=0.614,cra=0,crb=0,spb=0,hpb=0,hpa=0,ata=0,pd=0,mu=0},{}},zl=168901},
        {level="17,14",view={20115},re={warTech ={{p3 =2,index=1}},crazytank={{p1=9,index=2},{p3=3,index=3}}},attr={{pole=1,spd=4197,hp=162668,atk=30266,def=10354,bs=0.27,ca=1.48,da=0.27,dg=0.326,cr=0.326,vt=0.326,abs=0.617,aca=0.617,ada=0.617,adg=0.617,acr=0.617,avt=0.617,cra=0,crb=0,spb=0,hpb=0,hpa=0,ata=0,pd=0,mu=0},{}},zl=169406},
        {level="17,15",view={20115},re={warTech ={{p3 =2,index=1}},crazytank={{p1=9,index=2},{p3=3,index=3}}},attr={{pole=1,spd=4210,hp=163315,atk=30386,def=10395,bs=0.272,ca=0.328,da=1.266,dg=0.328,cr=0.328,vt=0.328,abs=0.621,aca=0.621,ada=0.621,adg=0.621,acr=0.621,avt=0.621,cra=0,crb=0,spb=0,hpb=0,hpa=0,ata=0,pd=0,mu=0},{}},zl=170080},
        {level="17,16",view={20115},re={warTech ={{p3 =2,index=1}},crazytank={{p1=9,index=2},{p3=3,index=3}}},attr={{pole=1,spd=4223,hp=148616,atk=27651,def=9459,bs=0.274,ca=0.33,da=0.274,dg=1.498,cr=0.33,vt=0.33,abs=0.625,aca=0.625,ada=0.625,adg=0.625,acr=0.625,avt=0.625,cra=0,crb=0,spb=0,hpb=0,hpa=0,ata=0,pd=0,mu=0},{}},zl=154771},
        {level="17,17",view={20115},re={warTech ={{p3 =2,index=1}},crazytank={{p1=9,index=2},{p3=3,index=3}}},attr={{pole=1,spd=4236,hp=158415,atk=29475,def=10083,bs=0.275,ca=0.331,da=0.275,dg=0.331,cr=1.506,vt=0.331,abs=0.629,aca=0.629,ada=0.629,adg=0.629,acr=0.629,avt=0.629,cra=0,crb=0,spb=0,hpb=0,hpa=0,ata=0,pd=0,mu=0},{}},zl=164977},
        {level="17,18",view={20115},re={warTech ={{p3 =2,index=1}},crazytank={{p1=9,index=2},{p3=3,index=3}}},attr={{pole=1,spd=4249,hp=163805,atk=30477,def=10426,bs=0.277,ca=0.334,da=0.277,dg=0.334,cr=0.334,vt=1.516,abs=0.633,aca=0.633,ada=0.633,adg=0.633,acr=0.633,avt=0.633,cra=0,crb=0,spb=0,hpb=0,hpa=0,ata=0,pd=0,mu=0},{}},zl=170590},
        {level="17,19",view={20115},re={warTech ={{p3 =2,index=1}},crazytank={{p1=9,index=2},{p3=3,index=3}}},attr={{pole=1,spd=4262,hp=164294,atk=30569,def=10457,bs=1.295,ca=0.336,da=0.279,dg=0.336,cr=0.336,vt=0.336,abs=0.637,aca=0.637,ada=0.637,adg=0.637,acr=0.637,avt=0.637,cra=0,crb=0,spb=0,hpb=0,hpa=0,ata=0,pd=0,mu=0},{}},zl=171100},
        {level="17,20",view={20115},re={warTech ={{p3 =2,index=1}},crazytank={{p1=9,index=2},{p3=3,index=3}}},attr={{pole=1,spd=4275,hp=164948,atk=33759,def=9449,bs=0.28,ca=1.533,da=0.28,dg=0.338,cr=0.338,vt=0.338,abs=0.64,aca=0.64,ada=0.64,adg=0.64,acr=0.64,avt=0.64,cra=0,crb=0,spb=0,hpb=0,hpa=0,ata=0,pd=0,mu=0},{}},zl=173463},
    },
    --冒险章节奖励：level=需要通关的关卡；re=关卡奖励；
    levelPvechapter={
        {level=10,re={p={{p7279=3,index=3}},crazytank={{p3=10,index=1},{p6=1,index=2}}}},
        {level=20,re={p={{p7279=3,index=3}},crazytank={{p3=15,index=1},{p6=1,index=2}}}},
        {level=40,re={p={{p7279=3,index=3}},crazytank={{p3=20,index=1},{p6=1,index=2}}}},
        {level=60,re={p={{p7279=3,index=3}},crazytank={{p3=25,index=1},{p6=1,index=2}}}},
        {level=80,re={p={{p7279=3,index=3}},crazytank={{p3=30,index=1},{p6=1,index=2}}}},
        {level=100,re={p={{p7279=3,index=3}},crazytank={{p3=35,index=1},{p6=1,index=2}}}},
        {level=120,re={p={{p7279=3,index=3}},crazytank={{p3=40,index=1},{p6=1,index=2}}}},
        {level=140,re={p={{p7279=3,index=3}},crazytank={{p3=45,index=1},{p6=1,index=2}}}},
        {level=160,re={p={{p7279=3,index=3}},crazytank={{p3=50,index=1},{p6=1,index=2}}}},
        {level=180,re={p={{p7279=3,index=3}},crazytank={{p3=55,index=1},{p6=1,index=2}}}},
        {level=200,re={p={{p7279=4,index=3}},crazytank={{p3=60,index=1},{p6=2,index=2}}}},
        {level=220,re={p={{p7279=4,index=3}},crazytank={{p3=65,index=1},{p6=2,index=2}}}},
        {level=240,re={p={{p7279=4,index=3}},crazytank={{p3=70,index=1},{p6=2,index=2}}}},
        {level=260,re={p={{p7279=4,index=3}},crazytank={{p3=75,index=1},{p6=2,index=2}}}},
        {level=280,re={p={{p7279=4,index=3}},crazytank={{p3=80,index=1},{p6=3,index=2}}}},
        {level=300,re={p={{p7279=4,index=3}},crazytank={{p3=85,index=1},{p6=3,index=2}}}},
        {level=320,re={p={{p7279=4,index=3}},crazytank={{p3=90,index=1},{p6=3,index=2}}}},
    },
    --宝箱等级：ra=品质掉落概率；lvup=升级耗费次数；p2=金币消耗；time=时间消耗（单位：秒）；
    boxlv={
        {ra={0.89,0.1,0.01,0,0,0,0,0,0},lvup=1,p2=0,time=0},
        {ra={0.79,0.18,0.028,0.002,0,0,0,0,0},lvup=1,p2=50,time=600},
        {ra={0.7,0.23,0.06,0.01,0,0,0,0,0},lvup=4,p2=200,time=10440},
        {ra={0.64,0.26,0.08,0.018,0.002,0,0,0,0},lvup=5,p2=280,time=42600},
        {ra={0.58,0.29,0.1,0.0258,0.004,0.0002,0,0,0},lvup=5,p2=400,time=48840},
        {ra={0.5,0.33,0.13,0.0316,0.008,0.0004,0,0,0},lvup=5,p2=520,time=49320},
        {ra={0.43,0.36,0.16,0.0391,0.01,0.0008,0.0001,0,0},lvup=5,p2=660,time=53010},
        {ra={0.36,0.39,0.19,0.046,0.0122,0.0016,0.0002,0,0},lvup=5,p2=820,time=53208},
        {ra={0.29,0.4,0.22,0.067,0.0194,0.0032,0.0004,0,0},lvup=5,p2=960,time=66960},
        {ra={0.25,0.38,0.25,0.0861,0.0266,0.0064,0.0008,0.0001,0},lvup=5,p2=1120,time=97020},
        {ra={0.2,0.37,0.28,0.1048,0.0338,0.0096,0.0016,0.0002,0},lvup=5,p2=1280,time=135900},
        {ra={0.15,0.36,0.31,0.1234,0.041,0.0128,0.0024,0.0004,0},lvup=5,p2=1480,time=185040},
        {ra={0.1,0.35,0.34,0.1395,0.0482,0.018,0.0036,0.0006,0.0001},lvup=5,p2=2920,time=246060},
        {ra={0,0.33,0.4,0.1737,0.0626,0.026,0.0064,0.001,0.0003},lvup=5,p2=2140,time=320640},
        {ra={0,0.26,0.4,0.21,0.08,0.038,0.0099,0.0016,0.0005},lvup=5,p2=2380,time=410460},
        {ra={0,0.18,0.35,0.2943,0.1,0.058,0.015,0.002,0.0007},lvup=5,p2=2600,time=517380},
        {ra={0,0.14,0.28,0.3184,0.16,0.078,0.02,0.0027,0.0009},lvup=5,p2=2860,time=643320},
        {ra={0,0.08,0.23,0.35,0.22,0.089,0.0259,0.004,0.0011},lvup=5,p2=3100,time=790320},
        {ra={0,0,0.1302,0.35,0.3,0.16,0.05,0.008,0.0018},lvup=5,p2=3380,time=960420},
        {ra={0,0,0.05,0.27,0.38,0.21,0.07,0.017,0.003},lvup=5,p2=3640,time=1155780},
    },
    --装备部位：lv=等级；ra=品质；spd=速度；hp=生命；atk=攻击；def=防御；bs=吸血；ca=反击；da=连击；dg=闪避；cr=暴击；vt=击晕；abs=忽视吸血；aca=忽视反击；ada=忽视连击；adg=忽视闪避；acr=忽视暴击；avt=忽视击晕；cra=暴虐；crb=仁爱；spb=泥泞；hpb=禁疗；hpa=回复；ata=欺凌；pd=掠财；mu=角斗士；
    eqlsit1={
        e40={lv=65,ra=5,spd=220,hp=6000,atk=1600,def=550,da=0.03,aca=0.03},
        c40={lv=60,ra=5,spd=200,hp=5500,atk=1500,def=500,da=0.025,adg=0.025},
        b40={lv=70,ra=5,spd=240,hp=6500,atk=1700,def=600,da=0.035,avt=0.035},
        f41={lv=90,ra=9,spd=300,hp=9750,atk=1930,def=700,bs=0.065,hpa=0.06},
        f42={lv=90,ra=9,spd=300,hp=9750,atk=1930,def=700,ca=0.065,hpa=0.06},
        f43={lv=90,ra=9,spd=300,hp=9750,atk=1930,def=700,da=0.065,hpa=0.06},
        f44={lv=90,ra=9,spd=300,hp=9750,atk=1930,def=700,dg=0.065,hpa=0.06},
        f45={lv=90,ra=9,spd=300,hp=9750,atk=1930,def=700,cr=0.065,hpa=0.06},
        f46={lv=90,ra=9,spd=300,hp=9750,atk=1930,def=700,vt=0.065,hpa=0.06},
        i41={lv=95,ra=9,spd=320,hp=10650,atk=2100,def=800,bs=0.07,hpa=0.07},
        i42={lv=95,ra=9,spd=320,hp=10650,atk=2100,def=800,ca=0.07,hpa=0.07},
        i43={lv=95,ra=9,spd=320,hp=10650,atk=2100,def=800,da=0.07,hpa=0.07},
        i44={lv=95,ra=9,spd=320,hp=10650,atk=2100,def=800,dg=0.07,hpa=0.07},
        i45={lv=95,ra=9,spd=320,hp=10650,atk=2100,def=800,cr=0.07,hpa=0.07},
        i46={lv=95,ra=9,spd=320,hp=10650,atk=2100,def=800,vt=0.07,hpa=0.07},
        l41={lv=100,ra=9,spd=340,hp=11500,atk=2270,def=900,bs=0.08,hpa=0.08},
        l42={lv=100,ra=9,spd=340,hp=11500,atk=2270,def=900,ca=0.08,hpa=0.08},
        l43={lv=100,ra=9,spd=340,hp=11500,atk=2270,def=900,da=0.08,hpa=0.08},
        l44={lv=100,ra=9,spd=340,hp=11500,atk=2270,def=900,dg=0.08,hpa=0.08},
        l45={lv=100,ra=9,spd=340,hp=11500,atk=2270,def=900,cr=0.08,hpa=0.08},
        l46={lv=100,ra=9,spd=340,hp=11500,atk=2270,def=900,vt=0.08,hpa=0.08},
    },
    --装备部位2：icon=图标；p=装备部位；s=星级；q=品质；
    eqlsit2={
        a1={icon="a01",p=1,s=1,q=1},
        a2={icon="a02",p=1,s=1,q=2},
        a3={icon="a03",p=1,s=1,q=3},
        a4={icon="a04",p=1,s=1,q=3},
        a5={icon="a05",p=1,s=1,q=4},
        a6={icon="a06",p=1,s=1,q=4},
        a7={icon="a07",p=1,s=1,q=5},
        a8={icon="a08",p=1,s=1,q=5},
        a9={icon="a08",p=1,s=1,q=6},
        a10={icon="a09",p=1,s=1,q=6},
        a11={icon="a09",p=1,s=1,q=7},
        a12={icon="a10",p=1,s=1,q=7},
        a13={icon="a10",p=1,s=1,q=8},
        a14={icon="a11",p=1,s=1,q=8},
        a15={icon="a11",p=1,s=1,q=9},
        a16={icon="a12",p=1,s=1,q=9},
        b1={icon="b01",p=2,s=1,q=1},
        b2={icon="b02",p=2,s=1,q=2},
        b3={icon="b03",p=2,s=1,q=3},
        b4={icon="b04",p=2,s=1,q=3},
        b5={icon="b05",p=2,s=1,q=4},
        b6={icon="b06",p=2,s=1,q=4},
        b7={icon="b07",p=2,s=1,q=5},
        b8={icon="b08",p=2,s=1,q=5},
        b9={icon="b08",p=2,s=1,q=6},
        b10={icon="b09",p=2,s=1,q=6},
        b11={icon="b09",p=2,s=1,q=7},
        b12={icon="b10",p=2,s=1,q=7},
        b13={icon="b10",p=2,s=1,q=8},
        b14={icon="b11",p=2,s=1,q=8},
        b15={icon="b11",p=2,s=1,q=9},
        b16={icon="b12",p=2,s=1,q=9},
        c1={icon="c01",p=3,s=1,q=1},
        c2={icon="c02",p=3,s=1,q=2},
        c3={icon="c03",p=3,s=1,q=3},
        c4={icon="c04",p=3,s=1,q=3},
        c5={icon="c05",p=3,s=1,q=4},
        c6={icon="c06",p=3,s=1,q=4},
        c7={icon="c07",p=3,s=1,q=5},
        c8={icon="c08",p=3,s=1,q=5},
        c9={icon="c08",p=3,s=1,q=6},
        c10={icon="c09",p=3,s=1,q=6},
        c11={icon="c09",p=3,s=1,q=7},
        c12={icon="c10",p=3,s=1,q=7},
        c13={icon="c10",p=3,s=1,q=8},
        c14={icon="c11",p=3,s=1,q=8},
        c15={icon="c11",p=3,s=1,q=9},
        c16={icon="c12",p=3,s=1,q=9},
        d1={icon="d01",p=4,s=1,q=1},
        d2={icon="d02",p=4,s=1,q=2},
        d3={icon="d03",p=4,s=1,q=3},
        d4={icon="d04",p=4,s=1,q=3},
        d5={icon="d05",p=4,s=1,q=4},
        d6={icon="d06",p=4,s=1,q=4},
        d7={icon="d07",p=4,s=1,q=5},
        d8={icon="d08",p=4,s=1,q=5},
        d9={icon="d08",p=4,s=1,q=6},
        d10={icon="d09",p=4,s=1,q=6},
        d11={icon="d09",p=4,s=1,q=7},
        d12={icon="d10",p=4,s=1,q=7},
        d13={icon="d10",p=4,s=1,q=8},
        d14={icon="d11",p=4,s=1,q=8},
        d15={icon="d11",p=4,s=1,q=9},
        d16={icon="d12",p=4,s=1,q=9},
        e1={icon="e01",p=5,s=1,q=1},
        e2={icon="e02",p=5,s=1,q=2},
        e3={icon="e03",p=5,s=1,q=3},
        e4={icon="e04",p=5,s=1,q=3},
        e5={icon="e05",p=5,s=1,q=4},
        e6={icon="e06",p=5,s=1,q=4},
        e7={icon="e07",p=5,s=1,q=5},
        e8={icon="e08",p=5,s=1,q=5},
        e9={icon="e08",p=5,s=1,q=6},
        e10={icon="e09",p=5,s=1,q=6},
        e11={icon="e09",p=5,s=1,q=7},
        e12={icon="e10",p=5,s=1,q=7},
        e13={icon="e10",p=5,s=1,q=8},
        e14={icon="e11",p=5,s=1,q=8},
        e15={icon="e11",p=5,s=1,q=9},
        e16={icon="e12",p=5,s=1,q=9},
        f1={icon="f01",p=6,s=1,q=1},
        f2={icon="f02",p=6,s=1,q=2},
        f3={icon="f03",p=6,s=1,q=3},
        f4={icon="f04",p=6,s=1,q=3},
        f5={icon="f05",p=6,s=1,q=4},
        f6={icon="f06",p=6,s=1,q=4},
        f7={icon="f07",p=6,s=1,q=5},
        f8={icon="f08",p=6,s=1,q=5},
        f9={icon="f08",p=6,s=1,q=6},
        f10={icon="f09",p=6,s=1,q=6},
        f11={icon="f09",p=6,s=1,q=7},
        f12={icon="f10",p=6,s=1,q=7},
        f13={icon="f10",p=6,s=1,q=8},
        f14={icon="f11",p=6,s=1,q=8},
        f15={icon="f11",p=6,s=1,q=9},
        f16={icon="f12",p=6,s=1,q=9},
        g1={icon="g01",p=7,s=1,q=1},
        g2={icon="g02",p=7,s=1,q=2},
        g3={icon="g03",p=7,s=1,q=3},
        g4={icon="g04",p=7,s=1,q=3},
        g5={icon="g05",p=7,s=1,q=4},
        g6={icon="g06",p=7,s=1,q=4},
        g7={icon="g07",p=7,s=1,q=5},
        g8={icon="g08",p=7,s=1,q=5},
        g9={icon="g08",p=7,s=1,q=6},
        g10={icon="g09",p=7,s=1,q=6},
        g11={icon="g09",p=7,s=1,q=7},
        g12={icon="g10",p=7,s=1,q=7},
        g13={icon="g10",p=7,s=1,q=8},
        g14={icon="g11",p=7,s=1,q=8},
        g15={icon="g11",p=7,s=1,q=9},
        g16={icon="g12",p=7,s=1,q=9},
        h1={icon="h01",p=8,s=1,q=1},
        h2={icon="h02",p=8,s=1,q=2},
        h3={icon="h03",p=8,s=1,q=3},
        h4={icon="h04",p=8,s=1,q=3},
        h5={icon="h05",p=8,s=1,q=4},
        h6={icon="h06",p=8,s=1,q=4},
        h7={icon="h07",p=8,s=1,q=5},
        h8={icon="h08",p=8,s=1,q=5},
        h9={icon="h08",p=8,s=1,q=6},
        h10={icon="h09",p=8,s=1,q=6},
        h11={icon="h09",p=8,s=1,q=7},
        h12={icon="h10",p=8,s=1,q=7},
        h13={icon="h10",p=8,s=1,q=8},
        h14={icon="h11",p=8,s=1,q=8},
        h15={icon="h11",p=8,s=1,q=9},
        h16={icon="h12",p=8,s=1,q=9},
        i1={icon="i01",p=9,s=1,q=1},
        i2={icon="i02",p=9,s=1,q=2},
        i3={icon="i03",p=9,s=1,q=3},
        i4={icon="i04",p=9,s=1,q=3},
        i5={icon="i05",p=9,s=1,q=4},
        i6={icon="i06",p=9,s=1,q=4},
        i7={icon="i07",p=9,s=1,q=5},
        i8={icon="i08",p=9,s=1,q=5},
        i9={icon="i08",p=9,s=1,q=6},
        i10={icon="i09",p=9,s=1,q=6},
        i11={icon="i09",p=9,s=1,q=7},
        i12={icon="i10",p=9,s=1,q=7},
        i13={icon="i10",p=9,s=1,q=8},
        i14={icon="i11",p=9,s=1,q=8},
        i15={icon="i11",p=9,s=1,q=9},
        i16={icon="i12",p=9,s=1,q=9},
        j1={icon="j01",p=10,s=1,q=1},
        j2={icon="j02",p=10,s=1,q=2},
        j3={icon="j03",p=10,s=1,q=3},
        j4={icon="j04",p=10,s=1,q=3},
        j5={icon="j05",p=10,s=1,q=4},
        j6={icon="j06",p=10,s=1,q=4},
        j7={icon="j07",p=10,s=1,q=5},
        j8={icon="j08",p=10,s=1,q=5},
        j9={icon="j08",p=10,s=1,q=6},
        j10={icon="j09",p=10,s=1,q=6},
        j11={icon="j09",p=10,s=1,q=7},
        j12={icon="j10",p=10,s=1,q=7},
        j13={icon="j10",p=10,s=1,q=8},
        j14={icon="j11",p=10,s=1,q=8},
        j15={icon="j11",p=10,s=1,q=9},
        j16={icon="j12",p=10,s=1,q=9},
        k1={icon="k01",p=11,s=1,q=1},
        k2={icon="k02",p=11,s=1,q=2},
        k3={icon="k03",p=11,s=1,q=3},
        k4={icon="k04",p=11,s=1,q=3},
        k5={icon="k05",p=11,s=1,q=4},
        k6={icon="k06",p=11,s=1,q=4},
        k7={icon="k07",p=11,s=1,q=5},
        k8={icon="k08",p=11,s=1,q=5},
        k9={icon="k08",p=11,s=1,q=6},
        k10={icon="k09",p=11,s=1,q=6},
        k11={icon="k09",p=11,s=1,q=7},
        k12={icon="k10",p=11,s=1,q=7},
        k13={icon="k10",p=11,s=1,q=8},
        k14={icon="k11",p=11,s=1,q=8},
        k15={icon="k11",p=11,s=1,q=9},
        k16={icon="k12",p=11,s=1,q=9},
        l1={icon="l01",p=12,s=1,q=1},
        l2={icon="l02",p=12,s=1,q=2},
        l3={icon="l03",p=12,s=1,q=3},
        l4={icon="l04",p=12,s=1,q=3},
        l5={icon="l05",p=12,s=1,q=4},
        l6={icon="l06",p=12,s=1,q=4},
        l7={icon="l07",p=12,s=1,q=5},
        l8={icon="l08",p=12,s=1,q=5},
        l9={icon="l08",p=12,s=1,q=6},
        l10={icon="l09",p=12,s=1,q=6},
        l11={icon="l09",p=12,s=1,q=7},
        l12={icon="l10",p=12,s=1,q=7},
        l13={icon="l10",p=12,s=1,q=8},
        l14={icon="l11",p=12,s=1,q=8},
        l15={icon="l11",p=12,s=1,q=9},
        l16={icon="l12",p=12,s=1,q=9},
    },
    --装备部位池：部位=部位（根据品质和等级随机）；
    eqpool={
        ---按部位分组输出
        [1]={
            {"a1"},
            {"a2"},
            {"a3","a4"},
            {"a5","a6"},
            {"a7","a8"},
            {"a9","a10"},
            {"a11","a12"},
            {"a13","a14"},
            {"a15","a16"},
        },
        [2]={
            {"b1"},
            {"b2"},
            {"b3","b4"},
            {"b5","b6"},
            {"b7","b8"},
            {"b9","b10"},
            {"b11","b12"},
            {"b13","b14"},
            {"b15","b16"},
        },
        [3]={
            {"c1"},
            {"c2"},
            {"c3","c4"},
            {"c5","c6"},
            {"c7","c8"},
            {"c9","c10"},
            {"c11","c12"},
            {"c13","c14"},
            {"c15","c16"},
        },
        [4]={
            {"d1"},
            {"d2"},
            {"d3","d4"},
            {"d5","d6"},
            {"d7","d8"},
            {"d9","d10"},
            {"d11","d12"},
            {"d13","d14"},
            {"d15","d16"},
        },
        [5]={
            {"e1"},
            {"e2"},
            {"e3","e4"},
            {"e5","e6"},
            {"e7","e8"},
            {"e9","e10"},
            {"e11","e12"},
            {"e13","e14"},
            {"e15","e16"},
        },
        [6]={
            {"f1"},
            {"f2"},
            {"f3","f4"},
            {"f5","f6"},
            {"f7","f8"},
            {"f9","f10"},
            {"f11","f12"},
            {"f13","f14"},
            {"f15","f16"},
        },
        [7]={
            {"g1"},
            {"g2"},
            {"g3","g4"},
            {"g5","g6"},
            {"g7","g8"},
            {"g9","g10"},
            {"g11","g12"},
            {"g13","g14"},
            {"g15","g16"},
        },
        [8]={
            {"h1"},
            {"h2"},
            {"h3","h4"},
            {"h5","h6"},
            {"h7","h8"},
            {"h9","h10"},
            {"h11","h12"},
            {"h13","h14"},
            {"h15","h16"},
        },
        [9]={
            {"i1"},
            {"i2"},
            {"i3","i4"},
            {"i5","i6"},
            {"i7","i8"},
            {"i9","i10"},
            {"i11","i12"},
            {"i13","i14"},
            {"i15","i16"},
        },
        [10]={
            {"j1"},
            {"j2"},
            {"j3","j4"},
            {"j5","j6"},
            {"j7","j8"},
            {"j9","j10"},
            {"j11","j12"},
            {"j13","j14"},
            {"j15","j16"},
        },
        [11]={
            {"k1"},
            {"k2"},
            {"k3","k4"},
            {"k5","k6"},
            {"k7","k8"},
            {"k9","k10"},
            {"k11","k12"},
            {"k13","k14"},
            {"k15","k16"},
        },
        [12]={
            {"l1"},
            {"l2"},
            {"l3","l4"},
            {"l5","l6"},
            {"l7","l8"},
            {"l9","l10"},
            {"l11","l12"},
            {"l13","l14"},
            {"l15","l16"},
        },
    },
    --装备基础属性倍率：
    eqj={
        spd={0,2,4,6,8,10,15,20,22},
        hp={0,2.5,5,7.5,10,12.5,15,18,21},
        atk={0,2.5,5,7.5,10,12.5,15,18,21},
        def={0,2.5,5,7.5,10,12.5,15,18,21},
    },
    --装备基础属性值：lv=等级（这个等级前（包括）；hp=生命价值；atk=攻击价值；def=防御价值；
    eqsv={
        {lv=10,hp=50,atk=15,def=5},
        {lv=40,hp=70,atk=18,def=5},
        {lv=60,hp=110,atk=19,def=6},
        {lv=80,hp=110,atk=18,def=7},
        {lv=100,hp=110,atk=20,def=8},
        {lv=9999,hp=110,atk=21,def=10},
    },
    --装备等级随机区间输出：
    eqlq={
        lv={-2,-1,0,1,2},
        qz={10,15,50,15,10},
    },
    --装备的特殊属性数量输出：eqt2=2级属性数量；eqt3=3级属性数量；
    eqtn={
        {eqt2=0,eqt3=0},
        {eqt2=1,eqt3=0},
        {eqt2=1,eqt3=0},
        {eqt2=1,eqt3=0},
        {eqt2=1,eqt3=1},
        {eqt2=1,eqt3=1},
        {eqt2=1,eqt3=1},
        {eqt2=1,eqt3=1},
        {eqt2=1,eqt3=1},
    },
    --装备特殊属性区间：lv=属性类型（table内为各个品质的随机值，若为1个值，则直接取值；左开右闭区间；保留三位小数）；
    eqt={
        bs={lv="bs",{0},{0},{0.01,0.015},{0.015,0.02},{0.02,0.025},{0.025,0.035},{0.035,0.045},{0.045,0.065},{0.065,0.09}},
        ca={lv="ca",{0},{0.01},{0.01,0.015},{0.015,0.02},{0.02,0.025},{0.025,0.035},{0.035,0.045},{0.045,0.065},{0.065,0.09}},
        da={lv="da",{0},{0.01},{0.01,0.015},{0.015,0.02},{0.02,0.025},{0.025,0.035},{0.035,0.045},{0.045,0.065},{0.065,0.09}},
        dg={lv="dg",{0},{0},{0.01,0.015},{0.015,0.02},{0.02,0.025},{0.025,0.035},{0.035,0.045},{0.045,0.065},{0.065,0.09}},
        cr={lv="cr",{0},{0.01},{0.01,0.015},{0.015,0.02},{0.02,0.025},{0.025,0.035},{0.035,0.045},{0.045,0.065},{0.065,0.09}},
        vt={lv="vt",{0},{0.01},{0.01,0.015},{0.015,0.02},{0.02,0.025},{0.025,0.035},{0.035,0.045},{0.045,0.065},{0.065,0.09}},
        abs={lv="abs",{0},{0},{0},{0},{0.005},{0.005,0.01},{0.01,0.015},{0.015,0.025},{0.025,0.035}},
        aca={lv="aca",{0},{0},{0},{0},{0.005},{0.005,0.01},{0.01,0.015},{0.015,0.025},{0.025,0.035}},
        ada={lv="ada",{0},{0},{0},{0},{0.005},{0.005,0.01},{0.01,0.015},{0.015,0.025},{0.025,0.035}},
        adg={lv="adg",{0},{0},{0},{0},{0.005},{0.005,0.01},{0.01,0.015},{0.015,0.025},{0.025,0.035}},
        acr={lv="acr",{0},{0},{0},{0},{0.005},{0.005,0.01},{0.01,0.015},{0.015,0.025},{0.025,0.035}},
        avt={lv="avt",{0},{0},{0},{0},{0.005},{0.005,0.01},{0.01,0.015},{0.015,0.025},{0.025,0.035}},
        cra={lv="cra",{0},{0},{0},{0},{0.01,0.015},{0.015,0.02},{0.02,0.025},{0.025,0.035},{0.035,0.045}},
        crb={lv="crb",{0},{0},{0},{0},{0.01,0.015},{0.015,0.02},{0.02,0.025},{0.025,0.035},{0.035,0.045}},
        spb={lv="spb",{0},{0},{0},{0},{0.01,0.015},{0.015,0.02},{0.02,0.025},{0.025,0.035},{0.035,0.045}},
        hpb={lv="hpb",{0},{0},{0},{0},{0.01,0.015},{0.015,0.02},{0.02,0.025},{0.025,0.035},{0.035,0.045}},
        hpa={lv="hpa",{0},{0},{0},{0},{0.01,0.015},{0.015,0.045},{0.045,0.055},{0.055,0.065},{0.065,0.075}},
        ata={lv="ata",{0},{0},{0},{0},{0.01,0.02},{0.01,0.02},{0.01,0.02},{0.01,0.02},{0.01,0.02}},
        pd={lv="pd",{0},{0},{0},{0},{0.01,0.02},{0.01,0.02},{0.01,0.02},{0.01,0.02},{0.01,0.02}},
        mu={lv="mu",{0},{0},{0},{0},{1},{1},{2},{2},{3}},
    },
    --开箱道具掉落：item=道具；display=道具；num=道具数量；boxlv=开放宝箱等级；chance=概率；dropnum=每日掉落；decre=递减系数；insure=保底概率；onedrop=一键开箱的掉落概率；
    boxdrop={
        {item="crazytank_p2",display={crazytank={{p2=1,index=1}}},num=50,boxlv=2,chance=0.04,dropnum=15,decre=0.6,insure=0.001,onedrop=0.002},
        {item="crazytank_p3",display={crazytank={{p3=1,index=1}}},num=1,boxlv=3,chance=0.04,dropnum=10,decre=0.6,insure=0.001,onedrop=0.002},
        {item="crazytank_p4",display={crazytank={{p4=1,index=1}}},num=1,boxlv=2,chance=0.04,dropnum=10,decre=0.6,insure=0.001,onedrop=0.002},
    },
    --主线任务：id=排序id；next=下个任务；type=任务类型；p1=参数1；p2=参数2；re=奖励内容；
    maintask={
        ---开启宝箱{0}/{1}次
        t1={id=1,next=3,type="bx",p1=4,re={crazytank={{p1=3,index=1}}}},
        ---开启宝箱{0}/{1}次
        t2={id=2,next=3,type="bx",p1=4,re={crazytank={{p1=3,index=1}}}},
        ---穿戴{0}件{1}品质以上的装备
        t3={id=3,next=4,type="ep",p1=5,p2=1,re={crazytank={{p1=3,index=1}}}},
        ---出售装备{0}/{1}次
        t4={id=4,next=5,type="ce",p1=1,re={crazytank={{p1=3,index=1}}}},
        ---获得{0}材料{1}/{2}个
        t5={id=5,next=6,type="f1",p1=5,p2="p2",re={crazytank={{p1=3,index=1}}}},
        ---穿戴{0}件{1}品质以上的装备
        t6={id=6,next=7,type="ep",p1=3,p2=2,re={crazytank={{p1=3,index=1}}}},
        ---开启宝箱{0}/{1}次
        t7={id=7,next=8,type="bx",p1=5,re={crazytank={{p1=3,index=1}}}},
        ---穿戴{0}件{1}品质以上的装备
        t8={id=8,next=9,type="ep",p1=10,p2=1,re={crazytank={{p1=3,index=1}}}},
        ---获得{0}材料{1}/{2}个
        t9={id=9,next=10,type="f1",p1=50,p2="p7",re={crazytank={{p1=3,index=1}}}},
        ---提升等级到{0}/{1}级
        t10={id=10,next=11,type="lv",p1=3,re={crazytank={{p1=3,index=1}}}},
        ---通关冒险第{0}关
        t11={id=11,next=12,type="cg",p1=1,re={crazytank={{p1=3,index=1}}}},
        ---提升等级到{0}/{1}级
        t12={id=12,next=13,type="lv",p1=4,re={crazytank={{p2=100,index=1}}}},
        ---通关冒险第{0}关
        t13={id=13,next=14,type="cg",p1=2,re={crazytank={{p1=3,index=1}}}},
        ---获得{0}材料{1}/{2}个
        t14={id=14,next=15,type="f1",p1=30,p2="p2",re={crazytank={{p2=100,index=1}}}},
        ---升级宝箱{0}次
        t15={id=15,next=16,type="lb",p1=1,re={crazytank={{p1=3,index=1}}}},
        ---通关冒险第{0}关
        t16={id=16,next=17,type="cg",p1=3,re={crazytank={{p2=100,index=1}}}},
        ---提升等级到{0}/{1}级
        t17={id=17,next=18,type="lv",p1=5,re={crazytank={{p1=3,index=1}}}},
        ---通关冒险第{0}关
        t18={id=18,next=19,type="cg",p1=4,re={crazytank={{p2=100,index=1}}}},
        ---穿戴{0}件{1}品质以上的装备
        t19={id=19,next=20,type="ep",p1=4,p2=2,re={crazytank={{p1=3,index=1}}}},
        ---通关冒险第{0}关
        t20={id=20,next=21,type="cg",p1=5,re={crazytank={{p2=100,index=1}}}},
        ---获得{0}材料{1}/{2}个
        t21={id=21,next=1021,type="f1",p1=50,p2="p2",re={crazytank={{p1=3,index=1}}}},
        ---出售装备{0}/{1}次
        t1021={id=22,next=22,type="ce",p1=10,re={crazytank={{p2=100,index=1}}}},
        ---升级宝箱{0}次
        t22={id=23,next=23,type="lb",p1=2,re={crazytank={{p1=3,index=1}}}},
        ---通关冒险第{0}关
        t23={id=24,next=1022,type="cg",p1=6,re={crazytank={{p2=100,index=1}}}},
        ---开启宝箱{0}/{1}次
        t1022={id=25,next=1023,type="bx",p1=15,re={crazytank={{p1=3,index=1}}}},
        ---提升等级到{0}/{1}级
        t1023={id=26,next=24,type="lv",p1=8,re={crazytank={{p2=100,index=1}}}},
        ---穿戴{0}件{1}品质以上的装备
        t24={id=27,next=25,type="ep",p1=1,p2=3,re={crazytank={{p1=3,index=1}}}},
        ---通关冒险第{0}关
        t25={id=28,next=26,type="cg",p1=8,re={crazytank={{p2=100,index=1}}}},
        ---提升等级到{0}/{1}级
        t26={id=29,next=27,type="lv",p1=9,re={crazytank={{p1=3,index=1}}}},
        ---升级宝箱{0}次
        t27={id=30,next=28,type="lb",p1=3,re={crazytank={{p2=100,index=1}}}},
        ---宝箱等级达到{0}/{1}级
        t28={id=31,next=1027,type="bl",p1=3,re={crazytank={{p1=3,index=1}}}},
        ---开启宝箱{0}/{1}次
        t1027={id=32,next=29,type="bx",p1=20,re={crazytank={{p2=100,index=1}}}},
        ---通关冒险第{0}关
        t29={id=33,next=1028,type="cg",p1=10,re={crazytank={{p1=3,index=1}}}},
        ---穿戴{0}件{1}品质以上的装备
        t1028={id=34,next=30,type="ep",p1=3,p2=3,re={crazytank={{p1=3,index=1}}}},
        ---提升等级到{0}/{1}级
        t30={id=35,next=31,type="lv",p1=10,re={crazytank={{p4=3,index=1}}}},
        ---竞技场挑战{0}次
        t31={id=36,next=33,type="p1",p1=1,re={crazytank={{p1=3,index=1}}}},
        ---竞技场挑战{0}次
        t32={id=37,next=33,type="p1",p1=1,re={crazytank={{p4=1,index=1}}}},
        ---开启宝箱{0}/{1}次
        t33={id=38,next=34,type="bx",p1=20,re={crazytank={{p2=100,index=1}}}},
        ---通关冒险第{0}关
        t34={id=39,next=35,type="cg",p1=11,re={crazytank={{p1=3,index=1}}}},
        ---获得{0}材料{1}/{2}个
        t35={id=40,next=36,type="f1",p1=50,p2="p2",re={crazytank={{p2=100,index=1}}}},
        ---通关冒险第{0}关
        t36={id=41,next=37,type="cg",p1=12,re={crazytank={{p1=3,index=1}}}},
        ---出售装备{0}/{1}次
        t37={id=42,next=38,type="ce",p1=10,re={crazytank={{p2=100,index=1}}}},
        ---提升等级到{0}/{1}级
        t38={id=43,next=39,type="lv",p1=12,re={crazytank={{p1=3,index=1}}}},
        ---通关冒险第{0}关
        t39={id=44,next=40,type="cg",p1=13,re={crazytank={{p1=3,index=1}}}},
        ---出售装备{0}/{1}次
        t40={id=45,next=41,type="ce",p1=15,re={crazytank={{p1=3,index=1}}}},
        ---通关冒险第{0}关
        t41={id=46,next=42,type="cg",p1=14,re={crazytank={{p1=3,index=1}}}},
        ---提升等级到{0}/{1}级
        t42={id=47,next=43,type="lv",p1=13,re={crazytank={{p1=3,index=1}}}},
        ---竞技场挑战{0}次
        t43={id=48,next=44,type="p1",p1=2,re={crazytank={{p4=1,index=1}}}},
        ---开启宝箱{0}/{1}次
        t44={id=49,next=45,type="bx",p1=30,re={crazytank={{p2=100,index=1}}}},
        ---竞技场胜利{0}次
        t45={id=50,next=46,type="p2",p1=1,re={crazytank={{p1=3,index=1}}}},
        ---提升等级到{0}/{1}级
        t46={id=51,next=47,type="lv",p1=15,re={crazytank={{p2=100,index=1}}}},
        ---升级宝箱{0}次
        t47={id=52,next=48,type="lb",p1=6,re={crazytank={{p1=3,index=1}}}},
        ---出售装备{0}/{1}次
        t48={id=53,next=49,type="ce",p1=15,re={crazytank={{p2=100,index=1}}}},
        ---穿戴{0}件{1}品质以上的装备
        t49={id=54,next=50,type="ep",p1=2,p2=4,re={crazytank={{p1=3,index=1}}}},
        ---通关冒险第{0}关
        t50={id=55,next=51,type="cg",p1=15,re={crazytank={{p2=100,index=1}}}},
        ---开启宝箱{0}/{1}次
        t51={id=56,next=52,type="bx",p1=30,re={crazytank={{p1=3,index=1}}}},
        ---升级宝箱{0}次
        t52={id=57,next=53,type="lb",p1=7,re={crazytank={{p2=100,index=1}}}},
        ---穿戴{0}件{1}品质以上的装备
        t53={id=58,next=54,type="ep",p1=3,p2=4,re={crazytank={{p1=3,index=1}}}},
        ---提升等级到{0}/{1}级
        t54={id=59,next=55,type="lv",p1=18,re={crazytank={{p2=100,index=1}}}},
        ---通关冒险第{0}关
        t55={id=60,next=56,type="cg",p1=16,re={crazytank={{p1=3,index=1}}}},
        ---升级宝箱{0}次
        t56={id=61,next=57,type="lb",p1=8,re={crazytank={{p1=3,index=1}}}},
        ---竞技场挑战{0}次
        t57={id=62,next=58,type="p1",p1=2,re={crazytank={{p4=1,index=1}}}},
        ---通关冒险第{0}关
        t58={id=63,next=59,type="cg",p1=17,re={crazytank={{p2=100,index=1}}}},
        ---穿戴{0}件{1}品质以上的装备
        t59={id=64,next=60,type="ep",p1=4,p2=4,re={crazytank={{p1=3,index=1}}}},
        ---通关冒险第{0}关
        t60={id=65,next=61,type="cg",p1=18,re={crazytank={{p2=100,index=1}}}},
        ---提升等级到{0}/{1}级
        t61={id=66,next=62,type="lv",p1=22,re={crazytank={{p1=3,index=1}}}},
        ---升级宝箱{0}次
        t62={id=67,next=63,type="lb",p1=12,re={crazytank={{p2=100,index=1}}}},
        ---通关冒险第{0}关
        t63={id=68,next=64,type="cg",p1=19,re={crazytank={{p1=3,index=1}}}},
        ---竞技场挑战{0}次
        t64={id=69,next=66,type="p1",p1=3,re={crazytank={{p4=1,index=1}}}},
        ---竞技场胜利{0}次
        t65={id=70,next=66,type="p2",p1=1,re={crazytank={{p2=100,index=1}}}},
        ---通关冒险第{0}关
        t66={id=71,next=67,type="cg",p1=20,re={crazytank={{p1=3,index=1}}}},
        ---升级宝箱{0}次
        t67={id=72,next=68,type="lb",p1=15,re={crazytank={{p2=100,index=1}}}},
        ---开启宝箱{0}/{1}次
        t68={id=73,next=69,type="bx",p1=30,re={crazytank={{p1=3,index=1}}}},
        ---提升等级到{0}/{1}级
        t69={id=74,next=70,type="lv",p1=23,re={crazytank={{p2=100,index=1}}}},
        ---开启宝箱{0}/{1}次
        t70={id=75,next=71,type="bx",p1=40,re={crazytank={{p1=3,index=1}}}},
        ---提升等级到{0}/{1}级
        t71={id=76,next=72,type="lv",p1=24,re={crazytank={{p2=100,index=1}}}},
        ---开启宝箱{0}/{1}次
        t72={id=77,next=73,type="bx",p1=40,re={crazytank={{p1=3,index=1}}}},
        ---提升等级到{0}/{1}级
        t73={id=78,next=74,type="lv",p1=25,re={crazytank={{p2=100,index=1}}}},
        ---开启宝箱{0}/{1}次
        t74={id=79,next=75,type="bx",p1=50,re={crazytank={{p1=3,index=1}}}},
        ---提升等级到{0}/{1}级
        t75={id=80,next=76,type="lv",p1=26,re={crazytank={{p2=100,index=1}}}},
        ---通关冒险第{0}关
        t76={id=81,next=77,type="cg",p1=21,re={crazytank={{p1=3,index=1}}}},
        ---穿戴{0}件{1}品质以上的装备
        t77={id=82,next=78,type="ep",p1=5,p2=4,re={crazytank={{p2=100,index=1}}}},
        ---升级宝箱{0}次
        t78={id=83,next=79,type="lb",p1=16,re={crazytank={{p1=3,index=1}}}},
        ---提升等级到{0}/{1}级
        t79={id=84,next=80,type="lv",p1=28,re={crazytank={{p2=100,index=1}}}},
        ---通关冒险第{0}关
        t80={id=85,next=81,type="cg",p1=22,re={crazytank={{p1=3,index=1}}}},
        ---开启宝箱{0}/{1}次
        t81={id=86,next=82,type="bx",p1=50,re={crazytank={{p2=100,index=1}}}},
        ---提升等级到{0}/{1}级
        t82={id=87,next=83,type="lv",p1=30,re={crazytank={{p1=3,index=1}}}},
        ---通关冒险第{0}关
        t83={id=88,next=84,type="cg",p1=23,re={crazytank={{p2=100,index=1}}}},
        ---提升等级到{0}/{1}级
        t84={id=89,next=85,type="lv",p1=32,re={crazytank={{p1=3,index=1}}}},
        ---通关冒险第{0}关
        t85={id=90,next=86,type="cg",p1=24,re={crazytank={{p2=100,index=1}}}},
        ---升级宝箱{0}次
        t86={id=91,next=87,type="lb",p1=17,re={crazytank={{p1=3,index=1}}}},
        ---通关冒险第{0}关
        t87={id=92,next=88,type="cg",p1=25,re={crazytank={{p2=100,index=1}}}},
        ---提升等级到{0}/{1}级
        t88={id=93,next=89,type="lv",p1=35,re={crazytank={{p1=3,index=1}}}},
        ---开启宝箱{0}/{1}次
        t89={id=94,next=90,type="bx",p1=60,re={crazytank={{p1=3,index=1}}}},
        ---竞技场挑战{0}次
        t90={id=95,next=91,type="p1",p1=3,re={crazytank={{p4=1,index=1}}}},
        ---开启宝箱{0}/{1}次
        t91={id=96,next=92,type="bx",p1=60,re={crazytank={{p1=3,index=1}}}},
        ---通关冒险第{0}关
        t92={id=97,next=93,type="cg",p1=26,re={crazytank={{p1=3,index=1}}}},
        ---出售装备{0}/{1}次
        t93={id=98,next=94,type="ce",p1=60,re={crazytank={{p1=3,index=1}}}},
        ---提升等级到{0}/{1}级
        t94={id=99,next=95,type="lv",p1=38,re={crazytank={{p1=3,index=1}}}},
        ---开启宝箱{0}/{1}次
        t95={id=100,next=96,type="bx",p1=60,re={crazytank={{p1=3,index=1}}}},
        ---通关冒险第{0}关
        t96={id=101,next=97,type="cg",p1=27,re={crazytank={{p1=3,index=1}}}},
        ---竞技场挑战{0}次
        t97={id=102,next=98,type="p1",p1=3,re={crazytank={{p4=1,index=1}}}},
        ---出售装备{0}/{1}次
        t98={id=103,next=99,type="ce",p1=60,re={crazytank={{p2=100,index=1}}}},
        ---通关冒险第{0}关
        t99={id=104,next=100,type="cg",p1=28,re={crazytank={{p1=3,index=1}}}},
        ---提升等级到{0}/{1}级
        t100={id=105,next=101,type="lv",p1=40,re={crazytank={{p2=100,index=1}}}},
        ---升级宝箱{0}次
        t101={id=106,next=102,type="lb",p1=18,re={crazytank={{p1=3,index=1}}}},
        ---通关冒险第{0}关
        t102={id=107,next=103,type="cg",p1=29,re={crazytank={{p2=100,index=1}}}},
        ---升级宝箱{0}次
        t103={id=108,next=104,type="lb",p1=19,re={crazytank={{p1=3,index=1}}}},
        ---宝箱等级达到{0}/{1}级
        t104={id=109,next=105,type="bl",p1=7,re={crazytank={{p2=100,index=1}}}},
        ---升级宝箱{0}次
        t105={id=110,next=106,type="lb",p1=21,re={crazytank={{p1=3,index=1}}}},
        ---通关冒险第{0}关
        t106={id=111,next=107,type="cg",p1=31,re={crazytank={{p1=3,index=1}}}},
        ---升级宝箱{0}次
        t107={id=112,next=108,type="lb",p1=22,re={crazytank={{p1=3,index=1}}}},
        ---提升等级到{0}/{1}级
        t108={id=113,next=109,type="lv",p1=45,re={crazytank={{p1=3,index=1}}}},
        ---宝箱等级达到{0}/{1}级
        t109={id=114,next=110,type="bl",p1=8,re={crazytank={{p1=3,index=1}}}},
        ---通关冒险第{0}关
        t110={id=115,next=111,type="cg",p1=33,re={crazytank={{p1=3,index=1}}}},
        ---提升等级到{0}/{1}级
        t111={id=116,next=112,type="lv",p1=50,re={crazytank={{p1=3,index=1}}}},
        ---开启宝箱{0}/{1}次
        t112={id=117,next=113,type="bx",p1=100,re={crazytank={{p1=3,index=1}}}},
        ---竞技场挑战{0}次
        t113={id=118,next=114,type="p1",p1=3,re={crazytank={{p4=1,index=1}}}},
        ---出售装备{0}/{1}次
        t114={id=119,next=115,type="ce",p1=100,re={crazytank={{p1=3,index=1}}}},
        ---通关冒险第{0}关
        t115={id=120,next=116,type="cg",p1=35,re={crazytank={{p1=3,index=1}}}},
        ---开启宝箱{0}/{1}次
        t116={id=121,next=117,type="bx",p1=100,re={crazytank={{p1=3,index=1}}}},
        ---竞技场挑战{0}次
        t117={id=122,next=118,type="p1",p1=5,re={crazytank={{p4=1,index=1}}}},
        ---出售装备{0}/{1}次
        t118={id=123,next=119,type="ce",p1=100,re={crazytank={{p1=3,index=1}}}},
        ---提升等级到{0}/{1}级
        t119={id=124,next=120,type="lv",p1=54,re={crazytank={{p1=3,index=1}}}},
        ---开启宝箱{0}/{1}次
        t120={id=125,next=121,type="bx",p1=150,re={crazytank={{p1=3,index=1}}}},
        ---竞技场挑战{0}次
        t121={id=126,next=122,type="p1",p1=3,re={crazytank={{p4=1,index=1}}}},
        ---通关冒险第{0}关
        t122={id=127,next=123,type="cg",p1=37,re={crazytank={{p1=3,index=1}}}},
        ---出售装备{0}/{1}次
        t123={id=128,next=124,type="ce",p1=150,re={crazytank={{p1=3,index=1}}}},
        ---升级宝箱{0}次
        t124={id=129,next=125,type="lb",p1=27,re={crazytank={{p1=3,index=1}}}},
        ---提升等级到{0}/{1}级
        t125={id=130,next=126,type="lv",p1=58,re={crazytank={{p1=3,index=1}}}},
        ---开启宝箱{0}/{1}次
        t126={id=131,next=127,type="bx",p1=200,re={crazytank={{p1=3,index=1}}}},
        ---通关冒险第{0}关
        t127={id=132,next=128,type="cg",p1=39,re={crazytank={{p1=3,index=1}}}},
        ---竞技场挑战{0}次
        t128={id=133,next=129,type="p1",p1=3,re={crazytank={{p4=1,index=1}}}},
        ---出售装备{0}/{1}次
        t129={id=134,next=130,type="ce",p1=200,re={crazytank={{p1=3,index=1}}}},
        ---宝箱等级达到{0}/{1}级
        t130={id=135,next=131,type="bl",p1=9,re={crazytank={{p1=3,index=1}}}},
        ---通关冒险第{0}关
        t131={id=136,next=132,type="cg",p1=41,re={crazytank={{p1=3,index=1}}}},
        ---提升等级到{0}/{1}级
        t132={id=137,next=133,type="lv",p1=65,re={crazytank={{p1=3,index=1}}}},
        ---开启宝箱{0}/{1}次
        t133={id=138,next=134,type="bx",p1=200,re={crazytank={{p1=3,index=1}}}},
        ---竞技场挑战{0}次
        t134={id=139,next=135,type="p1",p1=3,re={crazytank={{p4=1,index=1}}}},
        ---通关冒险第{0}关
        t135={id=140,next=136,type="cg",p1=43,re={crazytank={{p1=3,index=1}}}},
        ---出售装备{0}/{1}次
        t136={id=141,next=137,type="ce",p1=200,re={crazytank={{p1=3,index=1}}}},
        ---升级宝箱{0}次
        t137={id=142,next=138,type="lb",p1=32,re={crazytank={{p1=3,index=1}}}},
        ---提升等级到{0}/{1}级
        t138={id=143,next=139,type="lv",p1=70,re={crazytank={{p1=3,index=1}}}},
        ---宝箱等级达到{0}/{1}级
        t139={id=144,next=140,type="bl",p1=10,re={crazytank={{p1=3,index=1}}}},
        ---通关冒险第{0}关
        t140={id=145,next=141,type="cg",p1=45,re={crazytank={{p1=3,index=1}}}},
        ---开启宝箱{0}/{1}次
        t141={id=146,next=142,type="bx",p1=200,re={crazytank={{p1=3,index=1}}}},
        ---竞技场挑战{0}次
        t142={id=147,next=143,type="p1",p1=3,re={crazytank={{p4=1,index=1}}}},
        ---出售装备{0}/{1}次
        t143={id=148,next=144,type="ce",p1=250,re={crazytank={{p2=100,index=1}}}},
        ---提升等级到{0}/{1}级
        t144={id=149,next=145,type="lv",p1=72,re={crazytank={{p1=3,index=1}}}},
        ---获得{0}材料{1}/{2}个
        t145={id=150,next=146,type="f1",p1=5,p2="p2",re={crazytank={{p2=100,index=1}}}},
        ---开启宝箱{0}/{1}次
        t146={id=151,next=147,type="bx",p1=100,re={crazytank={{p1=3,index=1}}}},
        ---获得{0}材料{1}/{2}个
        t147={id=152,next=148,type="f1",p1=300,p2="p2",re={crazytank={{p2=100,index=1}}}},
        ---通关冒险第{0}关
        t148={id=153,next=149,type="cg",p1=47,re={crazytank={{p1=3,index=1}}}},
        ---获得{0}材料{1}/{2}个
        t149={id=154,next=150,type="f1",p1=2,p2="p3",re={crazytank={{p2=100,index=1}}}},
        ---获得{0}材料{1}/{2}个
        t150={id=155,next=151,type="f1",p1=2,p2="p4",re={crazytank={{p1=3,index=1}}}},
        ---提升等级到{0}/{1}级
        t151={id=156,next=152,type="lv",p1=80,re={crazytank={{p2=100,index=1}}}},
        ---开启宝箱{0}/{1}次
        t152={id=157,next=153,type="bx",p1=300,re={crazytank={{p1=3,index=1}}}},
        ---通关冒险第{0}关
        t153={id=158,next=154,type="cg",p1=50,re={crazytank={{p2=100,index=1}}}},
        ---宝箱等级达到{0}/{1}级
        t154={id=159,next=155,type="bl",p1=11,re={crazytank={{p1=3,index=1}}}},
        ---战斗力达到{0}
        t155={id=160,next=156,type="zl",p1=70000,re={crazytank={{p2=100,index=1}}}},
        ---提升等级到{0}/{1}级
        t156={id=161,next=157,type="lv",p1=85,re={crazytank={{p1=3,index=1}}}},
        ---开启宝箱{0}/{1}次
        t157={id=162,next=158,type="bx",p1=500,re={crazytank={{p2=100,index=1}}}},
        ---宝箱等级达到{0}/{1}级
        t158={id=163,next=159,type="bl",p1=12,re={crazytank={{p1=3,index=1}}}},
        ---通关冒险第{0}关
        t159={id=164,next=160,type="cg",p1=53,re={crazytank={{p2=100,index=1}}}},
        ---战斗力达到{0}
        t160={id=165,next=161,type="zl",p1=100000,re={crazytank={{p1=3,index=1}}}},
        ---通关冒险第{0}关
        t161={id=166,next=162,type="cg",p1=55,re={crazytank={{p2=100,index=1}}}},
        ---提升等级到{0}/{1}级
        t162={id=167,next=163,type="lv",p1=90,re={crazytank={{p1=3,index=1}}}},
        ---开启宝箱{0}/{1}次
        t163={id=168,next=164,type="bx",p1=500,re={crazytank={{p2=100,index=1}}}},
        ---通关冒险第{0}关
        t164={id=169,next=165,type="cg",p1=57,re={crazytank={{p1=3,index=1}}}},
        ---宝箱等级达到{0}/{1}级
        t165={id=170,next=166,type="bl",p1=13,re={crazytank={{p2=100,index=1}}}},
        ---通关冒险第{0}关
        t166={id=171,next=167,type="cg",p1=59,re={crazytank={{p1=3,index=1}}}},
        ---战斗力达到{0}
        t167={id=172,next=168,type="zl",p1=150000,re={crazytank={{p2=100,index=1}}}},
        ---通关冒险第{0}关
        t168={id=173,next=169,type="cg",p1=61,re={crazytank={{p1=3,index=1}}}},
        ---提升等级到{0}/{1}级
        t169={id=174,next=170,type="lv",p1=95,re={crazytank={{p2=100,index=1}}}},
        ---通关冒险第{0}关
        t170={id=175,next=171,type="cg",p1=63,re={crazytank={{p1=3,index=1}}}},
        ---开启宝箱{0}/{1}次
        t171={id=176,next=172,type="bx",p1=500,re={crazytank={{p2=100,index=1}}}},
        ---通关冒险第{0}关
        t172={id=177,next=173,type="cg",p1=65,re={crazytank={{p1=3,index=1}}}},
        ---宝箱等级达到{0}/{1}级
        t173={id=178,next=174,type="bl",p1=14,re={crazytank={{p2=100,index=1}}}},
        ---通关冒险第{0}关
        t174={id=179,next=175,type="cg",p1=70,re={crazytank={{p1=3,index=1}}}},
        ---战斗力达到{0}
        t175={id=180,next=176,type="zl",p1=200000,re={crazytank={{p2=100,index=1}}}},
        ---通关冒险第{0}关
        t176={id=181,next=177,type="cg",p1=74,re={crazytank={{p1=3,index=1}}}},
        ---提升等级到{0}/{1}级
        t177={id=182,next=178,type="lv",p1=100,re={crazytank={{p2=100,index=1}}}},
        ---通关冒险第{0}关
        t178={id=183,next=179,type="cg",p1=78,re={crazytank={{p1=3,index=1}}}},
        ---开启宝箱{0}/{1}次
        t179={id=184,next=180,type="bx",p1=500,re={crazytank={{p2=100,index=1}}}},
        ---通关冒险第{0}关
        t180={id=185,next=181,type="cg",p1=82,re={crazytank={{p1=3,index=1}}}},
        ---宝箱等级达到{0}/{1}级
        t181={id=186,next=182,type="bl",p1=16,re={crazytank={{p2=100,index=1}}}},
        ---通关冒险第{0}关
        t182={id=187,next=183,type="cg",p1=86,re={crazytank={{p1=3,index=1}}}},
        ---战斗力达到{0}
        t183={id=188,next=184,type="zl",p1=320000,re={crazytank={{p2=100,index=1}}}},
        ---通关冒险第{0}关
        t184={id=189,next=185,type="cg",p1=88,re={crazytank={{p1=3,index=1}}}},
        ---提升等级到{0}/{1}级
        t185={id=190,next=186,type="lv",p1=105,re={crazytank={{p2=100,index=1}}}},
        ---通关冒险第{0}关
        t186={id=191,next=187,type="cg",p1=90,re={crazytank={{p1=3,index=1}}}},
        ---开启宝箱{0}/{1}次
        t187={id=192,next=188,type="bx",p1=500,re={crazytank={{p2=100,index=1}}}},
        ---通关冒险第{0}关
        t188={id=193,next=189,type="cg",p1=92,re={crazytank={{p1=3,index=1}}}},
        ---宝箱等级达到{0}/{1}级
        t189={id=194,next=190,type="bl",p1=18,re={crazytank={{p2=100,index=1}}}},
        ---通关冒险第{0}关
        t190={id=195,next=191,type="cg",p1=94,re={crazytank={{p1=3,index=1}}}},
        ---战斗力达到{0}
        t191={id=196,next=192,type="zl",p1=500000,re={crazytank={{p1=3,index=1}}}},
        ---提升等级到{0}/{1}级
        t192={id=197,type="lv",p1=110,re={crazytank={{p1=3,index=1}}}},
    },
    --功能解锁：type=功能id；task=解锁任务；index=排序；
    funcopen={
        ---装备分解
        {type=1,task=1},
        ---装备涂装
        {type=2,task=-1},
        ---普通竞技场
        {type=3,task=-1},
        ---飞艇
        {type=4,task=40},
        ---关卡
        {type=5,task=10},
        ---挑战
        {type=6,task=15},
        ---礼包列表
        {type=7,task=20},
        ---新手礼包
        {type=8,task=-1},
        ---军费充值
        {type=9,task=-1},
        ---商店：金币充值道具购买
        {type=10,task=25},
        ---主线任务
        {type=11,task=1},
        ---将领
        {type=12,task=-1},
        ---军衔
        {type=13,task=-1},
        ---主界面
        {type=14,task=1},
        ---巅峰竞技场
        {type=15,task=35},
        ---寻宝
        {type=16,task=-1},
        ---坦克外观
        {type=17,task=50},
        ---自动开箱
        {type=18,task=38},
        ---佣兵
        {type=19,task=-1},
        ---演武
        {type=20,task=-1},
        ---改装
        {type=21,task=-1},
        ---每日任务
        {type=22,task=1},
        ---每周任务
        {type=23,task=-1},
        ---关卡战令
        {type=24,task=30},
        ---pvp战令
        {type=25,task=-1},
        ---任务战令
        {type=26,task=-1},
        ---战役
        {type=27,task=1},
        ---宝箱返利
        {type=28,task=-1},
        ---3回合跳过战斗
        {type=29,task=3},
        ---角色详情
        {type=30,task=1},
        ---宝箱升级引导
        {type=31,task=14},
        ---七日签到
        {type=32,task=-1},
        ---军团
        {type=33,task=-1},
        ---挖矿
        {type=34,task=-1},
        ---整成
        {type=35,task=-1},
        ---自选礼包
        {type=36,task=-1},
    },
    --pvp日排名：rank=排名范围；re=奖励；
    dfsp1={
        {rank={1},re={u={{gems=500,index=1}},crazytank={{p6=10,index=2},{p5=30,index=3},{p2=1000,index=4}}}},
        {rank={2},re={u={{gems=400,index=1}},crazytank={{p6=7,index=2},{p5=25,index=3},{p2=900,index=4}}}},
        {rank={3},re={u={{gems=300,index=1}},crazytank={{p6=5,index=2},{p5=20,index=3},{p2=800,index=4}}}},
        {rank={4},re={u={{gems=200,index=1}},crazytank={{p6=3,index=2},{p5=20,index=3},{p2=700,index=4}}}},
        {rank={5},re={u={{gems=100,index=1}},crazytank={{p6=3,index=2},{p5=15,index=3},{p2=600,index=4}}}},
        {rank={5,10},re={u={{gems=50,index=1}},crazytank={{p6=2,index=2},{p5=10,index=3},{p2=500,index=4}}}},
        {rank={11,20},re={u={{gems=30,index=1}},crazytank={{p6=1,index=2},{p5=5,index=3},{p2=400,index=4}}}},
        {rank={21,50},re={u={{gems=20,index=1}},crazytank={{p6=1,index=2},{p5=3,index=3},{p2=300,index=4}}}},
        {rank={51,100},re={u={{gems=10,index=1}},crazytank={{p6=1,index=2},{p5=1,index=3},{p2=200,index=4}}}},
        {rank={101,999999},re={u={{gems=10,index=1}},crazytank={{p6=1,index=2},{p5=1,index=3},{p2=100,index=4}}}},
    },
    --pvp机器人：lv=排名范围；jf=奖励；view=view；pole=主角；spd=速度；hp=生命；atk=攻击；def=防御；bs=吸血；ca=反击；da=连击；dg=闪避；cr=暴击；vt=击晕；abs=忽视吸血；aca=忽视反击；ada=忽视连击；adg=忽视闪避；acr=忽视暴击；avt=忽视击晕；cra=暴虐；crb=仁爱；spb=泥泞；hpb=禁疗；hpa=回复；ata=欺凌；pd=掠财；mu=角斗士；zl=机器人战力；
    pvprobot={
        {lv=10,jf=980,view={1},attr={{pole=1,spd=120,hp=1800,atk=540,def=150,bs=0.008,ca=0.01,da=0.008,dg=0.01,cr=0.01,vt=0.01,abs=0.001,aca=0.001,ada=0.001,adg=0.001,acr=0.001,avt=0.001,cra=0,crb=0,spb=0,hpb=0,hpa=0,ata=0,pd=0,mu=0},{}},zl=100},
        {lv=11,jf=984,view={1},attr={{pole=1,spd=140,hp=2160,atk=675,def=200,bs=0.013,ca=0.015,da=0.013,dg=0.015,cr=0.015,vt=0.015,abs=0.001,aca=0.001,ada=0.001,adg=0.001,acr=0.001,avt=0.001,cra=0,crb=0,spb=0,hpb=0,hpa=0,ata=0,pd=0,mu=0},{}},zl=100},
        {lv=12,jf=988,view={1},attr={{pole=1,spd=120,hp=1800,atk=540,def=150,bs=0.008,ca=0.01,da=0.008,dg=0.01,cr=0.01,vt=0.01,abs=0.001,aca=0.001,ada=0.001,adg=0.001,acr=0.001,avt=0.001,cra=0,crb=0,spb=0,hpb=0,hpa=0,ata=0,pd=0,mu=0},{}},zl=100},
        {lv=13,jf=992,view={1},attr={{pole=1,spd=140,hp=2160,atk=675,def=200,bs=0.013,ca=0.015,da=0.013,dg=0.015,cr=0.015,vt=0.015,abs=0.001,aca=0.001,ada=0.001,adg=0.001,acr=0.001,avt=0.001,cra=0,crb=0,spb=0,hpb=0,hpa=0,ata=0,pd=0,mu=0},{}},zl=100},
        {lv=14,jf=996,view={1},attr={{pole=1,spd=120,hp=1800,atk=540,def=150,bs=0.008,ca=0.01,da=0.008,dg=0.01,cr=0.01,vt=0.01,abs=0.001,aca=0.001,ada=0.001,adg=0.001,acr=0.001,avt=0.001,cra=0,crb=0,spb=0,hpb=0,hpa=0,ata=0,pd=0,mu=0},{}},zl=100},
        {lv=15,jf=1000,view={1},attr={{pole=1,spd=140,hp=2160,atk=675,def=200,bs=0.013,ca=0.015,da=0.013,dg=0.015,cr=0.015,vt=0.015,abs=0.001,aca=0.001,ada=0.001,adg=0.001,acr=0.001,avt=0.001,cra=0,crb=0,spb=0,hpb=0,hpa=0,ata=0,pd=0,mu=0},{}},zl=100},
        {lv=16,jf=1004,view={1},attr={{pole=1,spd=120,hp=1800,atk=540,def=150,bs=0.008,ca=0.01,da=0.008,dg=0.01,cr=0.01,vt=0.01,abs=0.001,aca=0.001,ada=0.001,adg=0.001,acr=0.001,avt=0.001,cra=0,crb=0,spb=0,hpb=0,hpa=0,ata=0,pd=0,mu=0},{}},zl=100},
        {lv=17,jf=1008,view={1},attr={{pole=1,spd=140,hp=2160,atk=675,def=200,bs=0.013,ca=0.015,da=0.013,dg=0.015,cr=0.015,vt=0.015,abs=0.001,aca=0.001,ada=0.001,adg=0.001,acr=0.001,avt=0.001,cra=0,crb=0,spb=0,hpb=0,hpa=0,ata=0,pd=0,mu=0},{}},zl=100},
        {lv=18,jf=1012,view={1},attr={{pole=1,spd=120,hp=1800,atk=540,def=150,bs=0.008,ca=0.01,da=0.008,dg=0.01,cr=0.01,vt=0.01,abs=0.001,aca=0.001,ada=0.001,adg=0.001,acr=0.001,avt=0.001,cra=0,crb=0,spb=0,hpb=0,hpa=0,ata=0,pd=0,mu=0},{}},zl=100},
        {lv=19,jf=1016,view={1},attr={{pole=1,spd=140,hp=2160,atk=675,def=200,bs=0.013,ca=0.015,da=0.013,dg=0.015,cr=0.015,vt=0.015,abs=0.001,aca=0.001,ada=0.001,adg=0.001,acr=0.001,avt=0.001,cra=0,crb=0,spb=0,hpb=0,hpa=0,ata=0,pd=0,mu=0},{}},zl=100},
    },
    --飞艇每级经验输出：maxlv=等级区间；exp=升级消耗；
    wingexp={
        {maxlv=5,exp=10},
        {maxlv=10,exp=20},
        {maxlv=15,exp=30},
        {maxlv=20,exp=40},
        {maxlv=25,exp=50},
        {maxlv=30,exp=60},
        {maxlv=35,exp=70},
        {maxlv=40,exp=80},
        {maxlv=45,exp=90},
        {maxlv=50,exp=100},
    },
    --飞艇每次提升获得经验值输出：
    winggetexp={
        qz={48,20,15,10,5,2},
        exp={1,2,5,10,50,100},
        qz2={0.04182,-0.015,-0.01125,-0.0075,-0.00563,-0.00244},
    },
    --飞艇阶级输出：maxlv=每阶最大等级；cost=升阶消耗；exp=升阶总经验；
    wingsj={
        {maxlv=5,cost={p6=2},exp=50},
        {maxlv=10,cost={p6=4},exp=150},
        {maxlv=15,cost={p6=8},exp=300},
        {maxlv=20,cost={p6=12},exp=500},
        {maxlv=25,cost={p6=16},exp=750},
        {maxlv=30,cost={p6=20},exp=1050},
        {maxlv=35,cost={p6=24},exp=1400},
        {maxlv=40,cost={p6=28},exp=1800},
        {maxlv=45,cost={p6=32},exp=2250},
        {maxlv=50,cost={p6=36},exp=2750},
    },
    --飞艇升级消耗输出：p2=银票数量；p5=翅膀道具数量；
    winglvup={
        {p2=200,p5=1},
        {p2=200,p5=1},
        {p2=200,p5=1},
        {p2=200,p5=1},
        {p2=200,p5=1},
        {p2=200,p5=1},
        {p2=200,p5=1},
        {p2=200,p5=1},
        {p2=200,p5=1},
        {p2=200,p5=1},
    },
    --飞艇等级属性输出：itxs=初始属性0级属性；lvsx=每级提升属性；
    winglvsx={
        hp={itxs=2710,lvsx=650},
        atk={itxs=560,lvsx=136},
        def={itxs=210,lvsx=51},
    },
    --飞艇进阶通用属性输出：sxtpye=属性；stagesx=1-10阶属性、初始阶数为0；
    wingstage={
        {sxtpye="abs",stagesx={0.06,0.12,0.18,0.24,0.3,0.36,0.42,0.48,0.54,0.6}},
        {sxtpye="aca",stagesx={0.06,0.12,0.18,0.24,0.3,0.36,0.42,0.48,0.54,0.6}},
        {sxtpye="ada",stagesx={0.06,0.12,0.18,0.24,0.3,0.36,0.42,0.48,0.54,0.6}},
        {sxtpye="adg",stagesx={0.06,0.12,0.18,0.24,0.3,0.36,0.42,0.48,0.54,0.6}},
        {sxtpye="acr",stagesx={0.06,0.12,0.18,0.24,0.3,0.36,0.42,0.48,0.54,0.6}},
        {sxtpye="avt",stagesx={0.06,0.12,0.18,0.24,0.3,0.36,0.42,0.48,0.54,0.6}},
    },
    --飞艇类型输出：cost=购买花费钻石；extra=额外属性；stagesx=0-10阶属性、初始阶数为0，0级也有属性；
    wingtype={
        {extra="atk",stagesx={100,100,100,100,100,100,100,100,100,100,100}},
        {cost={gems=100},extra="abs",stagesx={0.12,0.168,0.216,0.264,0.312,0.36,0.408,0.456,0.504,0.552,0.6}},
        {cost={gems=100},extra="aca",stagesx={0.12,0.168,0.216,0.264,0.312,0.36,0.408,0.456,0.504,0.552,0.6}},
        {cost={gems=100},extra="ada",stagesx={0.12,0.168,0.216,0.264,0.312,0.36,0.408,0.456,0.504,0.552,0.6}},
        {cost={gems=100},extra="adg",stagesx={0.12,0.168,0.216,0.264,0.312,0.36,0.408,0.456,0.504,0.552,0.6}},
        {cost={gems=100},extra="acr",stagesx={0.12,0.168,0.216,0.264,0.312,0.36,0.408,0.456,0.504,0.552,0.6}},
        {cost={gems=100},extra="avt",stagesx={0.12,0.168,0.216,0.264,0.312,0.36,0.408,0.456,0.504,0.552,0.6}},
    },
    --角色成长基金：num=角色等级；free=免费奖励；r=直购获得奖励；
    rolefdlist={
        {num=5,free={crazytank={{p1=10,index=1}}},r={crazytank={{p1=20,index=1}}}},
        {num=10,free={crazytank={{p1=15,index=1}}},r={crazytank={{p1=30,index=1}}}},
        {num=15,free={crazytank={{p1=20,index=1}}},r={crazytank={{p1=40,index=1}}}},
        {num=20,free={crazytank={{p1=25,index=1}}},r={crazytank={{p1=50,index=1}}}},
        {num=25,free={crazytank={{p1=30,index=1}}},r={crazytank={{p1=60,index=1}}}},
        {num=30,free={crazytank={{p1=35,index=1}}},r={crazytank={{p1=70,index=1}}}},
        {num=35,free={crazytank={{p1=40,index=1}}},r={crazytank={{p1=80,index=1}}}},
        {num=40,free={crazytank={{p1=45,index=1}}},r={crazytank={{p1=90,index=1}}}},
        {num=45,free={crazytank={{p1=50,index=1}}},r={crazytank={{p1=100,index=1}}}},
        {num=50,free={crazytank={{p1=60,index=1}}},r={crazytank={{p1=120,index=1}}}},
        {num=55,free={crazytank={{p1=70,index=1}}},r={crazytank={{p1=140,index=1}}}},
        {num=60,free={crazytank={{p1=80,index=1}}},r={crazytank={{p1=160,index=1}}}},
        {num=65,free={crazytank={{p1=90,index=1}}},r={crazytank={{p1=180,index=1}}}},
        {num=70,free={crazytank={{p1=100,index=1}}},r={crazytank={{p1=200,index=1}}}},
        {num=75,free={crazytank={{p1=100,index=1}}},r={crazytank={{p1=200,index=1}}}},
        {num=80,free={crazytank={{p1=100,index=1}}},r={crazytank={{p1=200,index=1}}}},
        {num=85,free={crazytank={{p1=100,index=1}}},r={crazytank={{p1=200,index=1}}}},
        {num=90,free={crazytank={{p1=100,index=1}}},r={crazytank={{p1=200,index=1}}}},
        {num=95,free={crazytank={{p1=100,index=1}}},r={crazytank={{p1=200,index=1}}}},
        {num=100,free={crazytank={{p1=100,index=1}}},r={crazytank={{p1=200,index=1}}}},
    },
    --宝箱升级基金：num=宝箱等级；free=免费奖励；r=直购获得奖励；
    boxfdlist={
        {num=1,free={crazytank={{p1=50,index=1}}},r={crazytank={{p1=280,index=1}}}},
        {num=2,free={crazytank={{p1=50,index=1}}},r={crazytank={{p1=280,index=1}}}},
        {num=3,free={crazytank={{p1=50,index=1}}},r={crazytank={{p1=280,index=1}}}},
        {num=4,free={crazytank={{p1=50,index=1}}},r={crazytank={{p1=280,index=1}}}},
        {num=5,free={crazytank={{p1=50,index=1}}},r={crazytank={{p1=280,index=1}}}},
        {num=6,free={crazytank={{p1=50,index=1}}},r={crazytank={{p1=280,index=1}}}},
        {num=7,free={crazytank={{p1=50,index=1}}},r={crazytank={{p1=280,index=1}}}},
        {num=8,free={crazytank={{p1=50,index=1}}},r={crazytank={{p1=280,index=1}}}},
        {num=9,free={crazytank={{p1=50,index=1}}},r={crazytank={{p1=280,index=1}}}},
        {num=10,free={crazytank={{p1=50,index=1}}},r={crazytank={{p1=280,index=1}}}},
        {num=11,free={crazytank={{p1=90,index=1}}},r={crazytank={{p1=280,index=1}}}},
        {num=12,free={crazytank={{p1=90,index=1}}},r={crazytank={{p1=280,index=1}}}},
        {num=13,free={crazytank={{p1=90,index=1}}},r={crazytank={{p1=280,index=1}}}},
        {num=14,free={crazytank={{p1=90,index=1}}},r={crazytank={{p1=280,index=1}}}},
        {num=15,free={crazytank={{p1=90,index=1}}},r={crazytank={{p1=280,index=1}}}},
        {num=16,free={crazytank={{p1=90,index=1}}},r={crazytank={{p1=280,index=1}}}},
        {num=17,free={crazytank={{p1=90,index=1}}},r={crazytank={{p1=280,index=1}}}},
        {num=18,free={crazytank={{p1=90,index=1}}},r={crazytank={{p1=280,index=1}}}},
        {num=19,free={crazytank={{p1=90,index=1}}},r={crazytank={{p1=280,index=1}}}},
        {num=20,free={crazytank={{p1=90,index=1}}},r={crazytank={{p1=280,index=1}}}},
    },
    --道具商店：id=商品id；free=消耗道具（如果=0，表示免费）；limit=每日限购次数（不填表示不限购）；r=奖励；
    propshop={
        {id=4,free={crazytank={{p2=50,index=1}}},limit=5,r={crazytank={{p1=5,index=1}}}},
        {id=1,free={crazytank={{p2=100,index=1}}},limit=30,r={crazytank={{p3=3,index=1}}}},
        {id=2,free={crazytank={{p2=550,index=1}}},limit=1,r={crazytank={{p4=5,index=1}}}},
        {id=3,free={crazytank={{p2=110,index=1}}},limit=5,r={crazytank={{p5=1,index=1}}}},
        {id=5,free={crazytank={{p2=2000,index=1}}},limit=1,r={crazytank={{p6=1,index=1}}}},
        {id=6,free={crazytank={{p2=1000,index=1}}},limit=1,r={p={{p7279=1,index=1}}}},
        {id=7,free={crazytank={{p2=220,index=1}}},limit=10,r={p={{p7278=10,index=1}}}},
    },
    --金币商店：id=商品id；free=消耗道具（如果=0，表示免费）；limit=每日限购次数（不填表示不限购）；r=奖励；
    r1shop={
        {id=4,free={u={{gems=0,index=1}}},limit=1,r={crazytank={{p1=5,index=1}}}},
        {id=1,free={u={{gems=100,index=1}}},r={crazytank={{p2=1000,index=1}}}},
        {id=2,free={u={{gems=3,index=1}}},limit=500,r={crazytank={{p1=1,index=1}}}},
        {id=3,free={u={{gems=75,index=1}}},r={crazytank={{p3=25,index=1}}}},
        {id=5,free={u={{gems=50,index=1}}},limit=10,r={crazytank={{p4=5,index=1}}}},
        {id=6,free={u={{gems=150,index=1}}},limit=20,r={crazytank={{p5=5,index=1}}}},
    },
    --坦克外观：id=坦克id；condition1=条件：要求装备的品质；condition2=要求装备部位的数量；condition3=指定装备；condition4=活动投放；ra=品质底框；r=奖励；
    tanklist={
        {id=20115,ra=1,r={crazytank={{p1=10,index=1}}}},
        {id=20055,condition1=2,condition2=6,ra=2,r={crazytank={{p1=10,index=1}}}},
        {id=10045,condition1=4,condition2=12,ra=3,r={crazytank={{p1=10,index=1}}}},
        {id=20065,condition1=5,condition2=12,ra=4,r={crazytank={{p1=10,index=1}}}},
        {id=10095,condition1=6,condition2=12,ra=5,r={crazytank={{p1=10,index=1}}}},
        {id=10075,condition1=7,condition2=12,ra=6,r={crazytank={{p1=10,index=1}}}},
        {id=20125,condition1=8,condition2=12,ra=7,r={crazytank={{p1=10,index=1}}}},
    },
    --开箱子引导输出：ra=装备品质；eq=装备部位；
    boxguide={
        {ra=1,eq=3},
        {ra=3,eq=4},
        {ra=1,eq=4},
        {ra=2,eq=6},
    },
    --战令直购档位输出：type=战令类型；chargeCN=直购档位（国内）；vipPointCN=对应vip点数（国内）；chargeDe=直购档位（德国）；vipPointDe=对应vip点数（德国）；
    giftCharge={
        ---通关关卡战令
        {type=1,chargeCN=12,vipPointCN=625,chargeDe=7,vipPointDe=580},
        ---角色等级战令
        {type=2,chargeCN=11,vipPointCN=268,chargeDe=2,vipPointDe=305},
        ---宝箱等级战令
        {type=3,chargeCN=14,vipPointCN=910,chargeDe=3,vipPointDe=980},
    },
}
