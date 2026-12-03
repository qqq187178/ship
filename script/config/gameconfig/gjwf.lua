local gjwf={
    --备注
    --atk：基础攻击
    --hp：基础生命
    --hpr：生命恢复 
    --crt：暴击率
    --cdmg：暴击伤害
    --as：攻击速度
    --dbl：两发
    --tpl：两发
    --vt:闪避率
    --hpa:根据最大生命没秒钟回复x%的血量
    --atkp:百分比增加基础攻击力的属性
    --hpp:百分比增加基础生命值的属性
    --atkp:百分比增加基础攻击力的属性
    --asp:百分比增加基础攻击速度的属性
    --natk：普通攻击的伤害增加x%
    --gad:主线关卡的金币获取量增加
    --skad：技能伤害增加x%
    --nad:主角额外发射一颗炮弹的概率
    --pad：宠物造成的伤害增加x%
    
    --每个赛季时长/天
    during=7,
    
    --开启等级
    openLevel=50,
    
    --新赛季开启时间/h
    opennew=10,
    
    --赛季属性
    -- 赛季属性 : 
    seasonattr={
        {"dmg"},
        {"maxhp"},
        {"tankAdd","jianjicheAdd","huopaoAdd","huojiancheAdd"},
        {"tankSub","jianjicheSub","huopaoSub","huojiancheSub"},
        {"ai_reduce","pla_reduce"},
        {"first","antifirst"},
    },
    
    --属性列表
    attrlist={"dmg","maxhp","tankAdd","jianjicheAdd","huopaoAdd","huojiancheAdd","tankSub","jianjicheSub","huopaoSub","huojiancheSub","ai_reduce","pla_reduce","first","antifirst"},
    
    --生效属性数量
    effnum=3,
    
    --切换赛季属性/金币
    changeattr=100,
    
    --每日任务
    -- type : 任务类型
    -- p1 : 参数1
    -- p2 : 参数2
    -- re : 奖励
    dadlytask={
        {type="dl2",p1=1,re={g={{p3=1,index=1},{p4=5,index=2},{r1=300,index=3}}},serverreward={gjwf_p3=1,gjwf_p4=5,gjwf_r1=300}},   --    今日登录1次,
        {type="xf",p1=100,re={g={{p3=2,index=1},{p4=10,index=2},{r1=1000,index=3}}},serverreward={gjwf_p3=2,gjwf_p4=10,gjwf_r1=1000}},   --    消费 {1}/{2} 金币,
        {type="cn",p1=30,re={g={{p3=1,index=1},{p4=5,index=2},{r1=300,index=3}}},serverreward={gjwf_p3=1,gjwf_p4=5,gjwf_r1=300}},   --    攻打 {1}/{2} 次关卡,
        {type="sc",p1=300,p2=2,re={g={{p3=1,index=1},{p4=5,index=2},{r1=300,index=3}}},serverreward={gjwf_p3=1,gjwf_p4=5,gjwf_r1=300}},   --    生产{1}辆{2}级以上坦克
        {type="bb",p1=5,re={g={{p3=1,index=1},{p4=5,index=2},{r1=300,index=3}}},serverreward={gjwf_p3=1,gjwf_p4=5,gjwf_r1=300}},   --    在火线补给中购买x次物品
        {type="cj2",p1=20000000,re={g={{p3=1,index=1},{p4=5,index=2},{r1=300,index=3}}},serverreward={gjwf_p3=1,gjwf_p4=5,gjwf_r1=300}},   --    在世界矿点中采集基础资源{1}
        {type="wq",p1=10,re={g={{p3=1,index=1},{p4=5,index=2},{r1=300,index=3}}},serverreward={gjwf_p3=1,gjwf_p4=5,gjwf_r1=300}},   --    完成x次卫星情报站任务
        {type="uu",p1=300,re={g={{p3=1,index=1},{p4=5,index=2},{r1=300,index=3}}},serverreward={gjwf_p3=1,gjwf_p4=5,gjwf_r1=300}},   --    建造、科研、生产或改造加速{1}秒
        {type="fa",p1=10,re={g={{p3=1,index=1},{p4=5,index=2},{r1=300,index=3}}},serverreward={gjwf_p3=1,gjwf_p4=5,gjwf_r1=300}},   --    攻打 {1}/{2} 次叛军,
    },
    
    --赛季任务
    -- type : 任务类型
    -- p1 : 参数1
    -- p2 : 参数2
    -- re : 奖励
    -- season1 : 属性
    -- season2 : 属性
    -- season3 : 属性
    -- season4 : 属性
    -- season5 : 属性
    -- season6 : 属性
    -- value1 : 属性积分
    -- value2 : 属性积分
    -- value3 : 属性积分
    -- value4 : 属性积分
    -- value5 : 属性积分
    -- value6 : 属性积分
    seasontask={
        {type="g1",p1={10,30,50,70,90,110,130,150,170,190,210,230,250,270,290,310,330},re={g={{p4=1,index=1},{r1=1000,index=2}}},serverreward={gjwf_p4=1,gjwf_r1=1000},season1={0.005},season2={0.008},season3={0.005,0.005,0.005,0.005},season4={0.0075,0.0075,0.0075,0.0075},season5={0.005,0.005},season6={5,5},value1=10,value2=10,value3=10,value4=10,value5=10,value6=10},   --    关卡
        {type="zl",p1={1000,100000,10000000,1000000000,100000000000,10000000000000,1000000000000000,100000000000000000,10000000000000000000,1000000000000000000000},re={g={{p4=1,index=1},{r1=1000,index=2}}},serverreward={gjwf_p4=1,gjwf_r1=1000},season1={0.005},season2={0.008},season3={0.005,0.005,0.005,0.005},season4={0.0075,0.0075,0.0075,0.0075},season5={0.005,0.005},season6={5,5},value1=10,value2=10,value3=10,value4=10,value5=10,value6=10},   --    战力
        {type="g9",p1={5,5,5,5,4,4,1},p2={1,2,3,4,5,6,7},re={g={{p3=3,index=1},{r1=1000,index=2}}},serverreward={gjwf_p3=3,gjwf_r1=1000},season1={0.005},season2={0.008},season3={0.005,0.005,0.005,0.005},season4={0.0075,0.0075,0.0075,0.0075},season5={0.005,0.005},season6={5,5},value1=10,value2=10,value3=10,value4=10,value5=10,value6=10},   --    装备品质
        {type="g10",p1={3,3,3,3,2,2,1},p2={1,2,3,4,5,6,7},re={g={{p4=3,index=1},{r1=1000,index=2}}},serverreward={gjwf_p4=3,gjwf_r1=1000},season1={0.005},season2={0.008},season3={0.005,0.005,0.005,0.005},season4={0.0075,0.0075,0.0075,0.0075},season5={0.005,0.005},season6={5,5},value1=10,value2=10,value3=10,value4=10,value5=10,value6=10},   --    佣兵品质
        {type="g11",p1={2,2,2,2,2,2,1},p2={1,2,3,4,5,6,7},re={g={{p3=3,index=1},{r1=1000,index=2}}},serverreward={gjwf_p3=3,gjwf_r1=1000},season1={0.005},season2={0.008},season3={0.005,0.005,0.005,0.005},season4={0.0075,0.0075,0.0075,0.0075},season5={0.005,0.005},season6={5,5},value1=10,value2=10,value3=10,value4=10,value5=10,value6=10},   --    技能品质
    },
    
    --坦克战斗力加成=积分*系数
    hbzl=0.0004,
    
    --主线任务
    -- type : 任务类型（）
    -- p1 : 参数1
    -- p2 : 参数2
    -- re : 奖励
    maintask={
        {type="g7",p1=20,re={g={{p4=5,index=1},{r1=100,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=100}},   --
        {type="g8",p1=10,p2="atk",re={g={{p4=5,index=1},{r1=120,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=120}},   --
        {type="g8",p1=10,p2="hp",re={g={{p4=5,index=1},{r1=140,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=140}},   --
        {type="g8",p1=10,p2="hpr",re={g={{p4=5,index=1},{r1=160,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=160}},   --
        {type="g7",p1=40,re={g={{p3=5,index=1},{r1=180,index=2}}},serverreward={gjwf_p3=5,gjwf_r1=180}},   --
        {type="g5",p1=35,re={g={{p4=5,index=1},{r1=220,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=220}},   --
        {type="g6",p1=35,re={g={{p4=5,index=1},{r1=240,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=240}},   --
        {type="g1",p1=10,re={g={{p4=5,index=1},{r1=260,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=260}},   --
        {type="g8",p1=10,p2="crt",re={g={{p4=5,index=1},{r1=300,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=300}},   --
        {type="g8",p1=20,p2="cdmg",re={g={{p3=5,index=1},{r1=320,index=2}}},serverreward={gjwf_p3=5,gjwf_r1=320}},   --
        {type="g8",p1=10,p2="as",re={g={{p4=5,index=1},{r1=340,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=340}},   --
        {type="g7",p1=60,re={g={{p4=5,index=1},{r1=360,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=360}},   --
        {type="g5",p1=35,re={g={{p4=5,index=1},{r1=400,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=400}},   --
        {type="g6",p1=35,re={g={{p4=5,index=1},{r1=420,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=420}},   --
        {type="g8",p1=300,p2="atk",re={g={{p3=5,index=1},{r1=440,index=2}}},serverreward={gjwf_p3=5,gjwf_r1=440}},   --
        {type="g8",p1=300,p2="hp",re={g={{p4=5,index=1},{r1=460,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=460}},   --
        {type="g8",p1=300,p2="hpr",re={g={{p4=5,index=1},{r1=480,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=480}},   --
        {type="g7",p1=80,re={g={{p4=5,index=1},{r1=500,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=500}},   --
        {type="g5",p1=35,re={g={{p4=5,index=1},{r1=560,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=560}},   --
        {type="g6",p1=35,re={g={{p3=5,index=1},{r1=580,index=2}}},serverreward={gjwf_p3=5,gjwf_r1=580}},   --
        {type="g7",p1=100,re={g={{p4=5,index=1},{r1=600,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=600}},   --
        {type="g8",p1=35,p2="crt",re={g={{p4=5,index=1},{r1=620,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=620}},   --
        {type="g8",p1=339,p2="cdmg",re={g={{p4=5,index=1},{r1=640,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=640}},   --
        {type="g8",p1=20,p2="as",re={g={{p4=5,index=1},{r1=660,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=660}},   --
        {type="g1",p1=35,re={g={{p3=5,index=1},{r1=680,index=2}}},serverreward={gjwf_p3=5,gjwf_r1=680}},   --
        {type="g7",p1=35,re={g={{p4=5,index=1},{r1=700,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=700}},   --
        {type="g8",p1=35,p2="atk",re={g={{p4=5,index=1},{r1=720,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=720}},   --
        {type="g8",p1=100,p2="hp",re={g={{p4=5,index=1},{r1=740,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=740}},   --
        {type="g8",p1=35,p2="hpr",re={g={{p4=5,index=1},{r1=760,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=760}},   --
        {type="g7",p1=339,re={g={{p3=5,index=1},{r1=780,index=2}}},serverreward={gjwf_p3=5,gjwf_r1=780}},   --
        {type="g5",p1=35,re={g={{p4=5,index=1},{r1=820,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=820}},   --
        {type="g6",p1=35,re={g={{p4=5,index=1},{r1=840,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=840}},   --
        {type="g1",p1=18,re={g={{p4=5,index=1},{r1=860,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=860}},   --
        {type="g8",p1=67,p2="crt",re={g={{p4=5,index=1},{r1=900,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=900}},   --
        {type="g8",p1=411,p2="cdmg",re={g={{p3=5,index=1},{r1=920,index=2}}},serverreward={gjwf_p3=5,gjwf_r1=920}},   --
        {type="g8",p1=42,p2="as",re={g={{p4=5,index=1},{r1=940,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=940}},   --
        {type="g7",p1=60,re={g={{p4=5,index=1},{r1=960,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=960}},   --
        {type="g5",p1=35,re={g={{p4=5,index=1},{r1=1000,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=1000}},   --
        {type="g6",p1=35,re={g={{p4=5,index=1},{r1=1020,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=1020}},   --
        {type="g8",p1=915,p2="atk",re={g={{p3=5,index=1},{r1=1040,index=2}}},serverreward={gjwf_p3=5,gjwf_r1=1040}},   --
        {type="g8",p1=807,p2="hp",re={g={{p4=5,index=1},{r1=1060,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=1060}},   --
        {type="g8",p1=1083,p2="hpr",re={g={{p4=5,index=1},{r1=1080,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=1080}},   --
        {type="g7",p1=80,re={g={{p4=5,index=1},{r1=1100,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=1100}},   --
        {type="g5",p1=35,re={g={{p4=5,index=1},{r1=1160,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=1160}},   --
        {type="g6",p1=35,re={g={{p3=5,index=1},{r1=1180,index=2}}},serverreward={gjwf_p3=5,gjwf_r1=1180}},   --
        {type="g7",p1=100,re={g={{p4=5,index=1},{r1=1200,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=1200}},   --
        {type="g8",p1=78,p2="crt",re={g={{p4=5,index=1},{r1=1220,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=1220}},   --
        {type="g8",p1=482,p2="cdmg",re={g={{p4=5,index=1},{r1=1240,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=1240}},   --
        {type="g8",p1=49,p2="as",re={g={{p4=5,index=1},{r1=1260,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=1260}},   --
        {type="g1",p1=35,re={g={{p3=5,index=1},{r1=1280,index=2}}},serverreward={gjwf_p3=5,gjwf_r1=1280}},   --
        {type="g7",p1=20,re={g={{p4=5,index=1},{r1=1300,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=1300}},   --
        {type="g8",p1=1019,p2="atk",re={g={{p4=5,index=1},{r1=1320,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=1320}},   --
        {type="g8",p1=899,p2="hp",re={g={{p4=5,index=1},{r1=1340,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=1340}},   --
        {type="g8",p1=1205,p2="hpr",re={g={{p4=5,index=1},{r1=1360,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=1360}},   --
        {type="g7",p1=40,re={g={{p3=5,index=1},{r1=1380,index=2}}},serverreward={gjwf_p3=5,gjwf_r1=1380}},   --
        {type="g5",p1=35,re={g={{p4=5,index=1},{r1=1420,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=1420}},   --
        {type="g6",p1=35,re={g={{p4=5,index=1},{r1=1440,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=1440}},   --
        {type="g1",p1=25,re={g={{p4=5,index=1},{r1=1460,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=1460}},   --
        {type="g8",p1=87,p2="crt",re={g={{p4=5,index=1},{r1=1500,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=1500}},   --
        {type="g8",p1=537,p2="cdmg",re={g={{p3=5,index=1},{r1=1520,index=2}}},serverreward={gjwf_p3=5,gjwf_r1=1520}},   --
        {type="g8",p1=55,p2="as",re={g={{p4=5,index=1},{r1=1540,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=1540}},   --
        {type="g7",p1=60,re={g={{p4=5,index=1},{r1=1560,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=1560}},   --
        {type="g5",p1=35,re={g={{p4=5,index=1},{r1=1600,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=1600}},   --
        {type="g6",p1=35,re={g={{p4=5,index=1},{r1=1620,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=1620}},   --
        {type="g8",p1=1123,p2="atk",re={g={{p3=5,index=1},{r1=1640,index=2}}},serverreward={gjwf_p3=5,gjwf_r1=1640}},   --
        {type="g8",p1=990,p2="hp",re={g={{p4=5,index=1},{r1=1660,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=1660}},   --
        {type="g8",p1=1327,p2="hpr",re={g={{p4=5,index=1},{r1=1680,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=1680}},   --
        {type="g7",p1=80,re={g={{p4=5,index=1},{r1=1700,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=1700}},   --
        {type="g5",p1=35,re={g={{p4=5,index=1},{r1=1760,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=1760}},   --
        {type="g6",p1=35,re={g={{p3=5,index=1},{r1=1780,index=2}}},serverreward={gjwf_p3=5,gjwf_r1=1780}},   --
        {type="g7",p1=100,re={g={{p4=5,index=1},{r1=1800,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=1800}},   --
        {type="g8",p1=96,p2="crt",re={g={{p4=5,index=1},{r1=1820,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=1820}},   --
        {type="g8",p1=591,p2="cdmg",re={g={{p4=5,index=1},{r1=1840,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=1840}},   --
        {type="g8",p1=60,p2="as",re={g={{p4=5,index=1},{r1=1860,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=1860}},   --
        {type="g1",p1=50,re={g={{p3=5,index=1},{r1=1880,index=2}}},serverreward={gjwf_p3=5,gjwf_r1=1880}},   --
        {type="g7",p1=20,re={g={{p4=5,index=1},{r1=1900,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=1900}},   --
        {type="g8",p1=1211,p2="atk",re={g={{p4=5,index=1},{r1=1920,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=1920}},   --
        {type="g8",p1=1067,p2="hp",re={g={{p4=5,index=1},{r1=1940,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=1940}},   --
        {type="g8",p1=1430,p2="hpr",re={g={{p4=5,index=1},{r1=1960,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=1960}},   --
        {type="g7",p1=40,re={g={{p3=5,index=1},{r1=1980,index=2}}},serverreward={gjwf_p3=5,gjwf_r1=1980}},   --
        {type="g5",p1=35,re={g={{p4=5,index=1},{r1=2020,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=2020}},   --
        {type="g6",p1=35,re={g={{p4=5,index=1},{r1=2040,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=2040}},   --
        {type="g1",p1=33,re={g={{p4=5,index=1},{r1=2060,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=2060}},   --
        {type="g8",p1=103,p2="crt",re={g={{p4=5,index=1},{r1=2100,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=2100}},   --
        {type="g8",p1=637,p2="cdmg",re={g={{p3=5,index=1},{r1=2120,index=2}}},serverreward={gjwf_p3=5,gjwf_r1=2120}},   --
        {type="g8",p1=65,p2="as",re={g={{p4=5,index=1},{r1=2140,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=2140}},   --
        {type="g7",p1=60,re={g={{p4=5,index=1},{r1=2160,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=2160}},   --
        {type="g5",p1=35,re={g={{p4=5,index=1},{r1=2200,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=2200}},   --
        {type="g6",p1=35,re={g={{p4=5,index=1},{r1=2220,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=2220}},   --
        {type="g8",p1=1298,p2="atk",re={g={{p3=5,index=1},{r1=2240,index=2}}},serverreward={gjwf_p3=5,gjwf_r1=2240}},   --
        {type="g8",p1=1144,p2="hp",re={g={{p4=5,index=1},{r1=2260,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=2260}},   --
        {type="g8",p1=1533,p2="hpr",re={g={{p4=5,index=1},{r1=2280,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=2280}},   --
        {type="g7",p1=80,re={g={{p4=5,index=1},{r1=2300,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=2300}},   --
        {type="g5",p1=35,re={g={{p4=5,index=1},{r1=2360,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=2360}},   --
        {type="g6",p1=35,re={g={{p3=5,index=1},{r1=2380,index=2}}},serverreward={gjwf_p3=5,gjwf_r1=2380}},   --
        {type="g7",p1=100,re={g={{p4=5,index=1},{r1=2400,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=2400}},   --
        {type="g8",p1=110,p2="crt",re={g={{p4=5,index=1},{r1=2420,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=2420}},   --
        {type="g8",p1=683,p2="cdmg",re={g={{p4=5,index=1},{r1=2440,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=2440}},   --
        {type="g8",p1=70,p2="as",re={g={{p4=5,index=1},{r1=2460,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=2460}},   --
        {type="g1",p1=65,re={g={{p3=5,index=1},{r1=2480,index=2}}},serverreward={gjwf_p3=5,gjwf_r1=2480}},   --
        {type="g7",p1=20,re={g={{p4=5,index=1},{r1=2500,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=2500}},   --
        {type="g8",p1=1376,p2="atk",re={g={{p4=5,index=1},{r1=2520,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=2520}},   --
        {type="g8",p1=1212,p2="hp",re={g={{p4=5,index=1},{r1=2540,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=2540}},   --
        {type="g8",p1=1624,p2="hpr",re={g={{p4=5,index=1},{r1=2560,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=2560}},   --
        {type="g7",p1=40,re={g={{p3=5,index=1},{r1=2580,index=2}}},serverreward={gjwf_p3=5,gjwf_r1=2580}},   --
        {type="g5",p1=35,re={g={{p4=5,index=1},{r1=2620,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=2620}},   --
        {type="g6",p1=35,re={g={{p4=5,index=1},{r1=2640,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=2640}},   --
        {type="g1",p1=40,re={g={{p4=5,index=1},{r1=2660,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=2660}},   --
        {type="g8",p1=125,p2="crt",re={g={{p4=5,index=1},{r1=2700,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=2700}},   --
        {type="g8",p1=724,p2="cdmg",re={g={{p3=5,index=1},{r1=2720,index=2}}},serverreward={gjwf_p3=5,gjwf_r1=2720}},   --
        {type="g8",p1=74,p2="as",re={g={{p4=5,index=1},{r1=2740,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=2740}},   --
        {type="g7",p1=60,re={g={{p4=5,index=1},{r1=2760,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=2760}},   --
        {type="g5",p1=35,re={g={{p4=5,index=1},{r1=2800,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=2800}},   --
        {type="g6",p1=35,re={g={{p4=5,index=1},{r1=2820,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=2820}},   --
        {type="g8",p1=1453,p2="atk",re={g={{p3=5,index=1},{r1=2840,index=2}}},serverreward={gjwf_p3=5,gjwf_r1=2840}},   --
        {type="g8",p1=1280,p2="hp",re={g={{p4=5,index=1},{r1=2860,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=2860}},   --
        {type="g8",p1=1715,p2="hpr",re={g={{p4=5,index=1},{r1=2880,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=2880}},   --
        {type="g7",p1=80,re={g={{p4=5,index=1},{r1=2900,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=2900}},   --
        {type="g5",p1=35,re={g={{p4=5,index=1},{r1=2960,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=2960}},   --
        {type="g6",p1=35,re={g={{p3=5,index=1},{r1=2980,index=2}}},serverreward={gjwf_p3=5,gjwf_r1=2980}},   --
        {type="g7",p1=100,re={g={{p4=5,index=1},{r1=3000,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=3000}},   --
        {type="g8",p1=140,p2="crt",re={g={{p4=5,index=1},{r1=3020,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=3020}},   --
        {type="g8",p1=765,p2="cdmg",re={g={{p4=5,index=1},{r1=3040,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=3040}},   --
        {type="g8",p1=78,p2="as",re={g={{p4=5,index=1},{r1=3060,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=3060}},   --
        {type="g1",p1=80,re={g={{p3=5,index=1},{r1=3080,index=2}}},serverreward={gjwf_p3=5,gjwf_r1=3080}},   --
        {type="g7",p1=20,re={g={{p4=5,index=1},{r1=3100,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=3100}},   --
        {type="g8",p1=1523,p2="atk",re={g={{p4=5,index=1},{r1=3120,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=3120}},   --
        {type="g8",p1=1342,p2="hp",re={g={{p4=5,index=1},{r1=3140,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=3140}},   --
        {type="g8",p1=1797,p2="hpr",re={g={{p4=5,index=1},{r1=3160,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=3160}},   --
        {type="g7",p1=40,re={g={{p3=5,index=1},{r1=3180,index=2}}},serverreward={gjwf_p3=5,gjwf_r1=3180}},   --
        {type="g5",p1=35,re={g={{p4=5,index=1},{r1=3220,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=3220}},   --
        {type="g6",p1=35,re={g={{p4=5,index=1},{r1=3240,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=3240}},   --
        {type="g1",p1=45,re={g={{p4=5,index=1},{r1=3260,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=3260}},   --
        {type="g8",p1=155,p2="crt",re={g={{p4=5,index=1},{r1=3300,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=3300}},   --
        {type="g8",p1=802,p2="cdmg",re={g={{p3=5,index=1},{r1=3320,index=2}}},serverreward={gjwf_p3=5,gjwf_r1=3320}},   --
        {type="g8",p1=82,p2="as",re={g={{p4=5,index=1},{r1=3340,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=3340}},   --
        {type="g7",p1=60,re={g={{p4=5,index=1},{r1=3360,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=3360}},   --
        {type="g5",p1=35,re={g={{p4=5,index=1},{r1=3400,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=3400}},   --
        {type="g6",p1=35,re={g={{p4=5,index=1},{r1=3420,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=3420}},   --
        {type="g8",p1=1592,p2="atk",re={g={{p3=5,index=1},{r1=3440,index=2}}},serverreward={gjwf_p3=5,gjwf_r1=3440}},   --
        {type="g8",p1=1403,p2="hp",re={g={{p4=5,index=1},{r1=3460,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=3460}},   --
        {type="g8",p1=1879,p2="hpr",re={g={{p4=5,index=1},{r1=3480,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=3480}},   --
        {type="g7",p1=80,re={g={{p4=5,index=1},{r1=3500,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=3500}},   --
        {type="g5",p1=35,re={g={{p4=5,index=1},{r1=3560,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=3560}},   --
        {type="g6",p1=35,re={g={{p3=5,index=1},{r1=3580,index=2}}},serverreward={gjwf_p3=5,gjwf_r1=3580}},   --
        {type="g7",p1=100,re={g={{p4=5,index=1},{r1=3600,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=3600}},   --
        {type="g8",p1=170,p2="crt",re={g={{p4=5,index=1},{r1=3620,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=3620}},   --
        {type="g8",p1=838,p2="cdmg",re={g={{p4=5,index=1},{r1=3640,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=3640}},   --
        {type="g8",p1=86,p2="as",re={g={{p4=5,index=1},{r1=3660,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=3660}},   --
        {type="g1",p1=90,re={g={{p3=5,index=1},{r1=3680,index=2}}},serverreward={gjwf_p3=5,gjwf_r1=3680}},   --
        {type="g7",p1=20,re={g={{p4=5,index=1},{r1=3700,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=3700}},   --
        {type="g8",p1=1656,p2="atk",re={g={{p4=5,index=1},{r1=3720,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=3720}},   --
        {type="g8",p1=1460,p2="hp",re={g={{p4=5,index=1},{r1=3740,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=3740}},   --
        {type="g8",p1=1955,p2="hpr",re={g={{p4=5,index=1},{r1=3760,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=3760}},   --
        {type="g7",p1=40,re={g={{p3=5,index=1},{r1=3780,index=2}}},serverreward={gjwf_p3=5,gjwf_r1=3780}},   --
        {type="g5",p1=35,re={g={{p4=5,index=1},{r1=3820,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=3820}},   --
        {type="g6",p1=35,re={g={{p4=5,index=1},{r1=3840,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=3840}},   --
        {type="g1",p1=50,re={g={{p4=5,index=1},{r1=3860,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=3860}},   --
        {type="g8",p1=185,p2="crt",re={g={{p4=5,index=1},{r1=3900,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=3900}},   --
        {type="g8",p1=872,p2="cdmg",re={g={{p3=5,index=1},{r1=3920,index=2}}},serverreward={gjwf_p3=5,gjwf_r1=3920}},   --
        {type="g8",p1=90,p2="as",re={g={{p4=5,index=1},{r1=3940,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=3940}},   --
        {type="g7",p1=60,re={g={{p4=5,index=1},{r1=3960,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=3960}},   --
        {type="g5",p1=35,re={g={{p4=5,index=1},{r1=4000,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=4000}},   --
        {type="g6",p1=35,re={g={{p4=5,index=1},{r1=4020,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=4020}},   --
        {type="g8",p1=1720,p2="atk",re={g={{p3=5,index=1},{r1=4040,index=2}}},serverreward={gjwf_p3=5,gjwf_r1=4040}},   --
        {type="g8",p1=1516,p2="hp",re={g={{p4=5,index=1},{r1=4060,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=4060}},   --
        {type="g8",p1=2030,p2="hpr",re={g={{p4=5,index=1},{r1=4080,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=4080}},   --
        {type="g7",p1=80,re={g={{p4=5,index=1},{r1=4100,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=4100}},   --
        {type="g5",p1=35,re={g={{p4=5,index=1},{r1=4160,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=4160}},   --
        {type="g6",p1=35,re={g={{p3=5,index=1},{r1=4180,index=2}}},serverreward={gjwf_p3=5,gjwf_r1=4180}},   --
        {type="g7",p1=100,re={g={{p4=5,index=1},{r1=4200,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=4200}},   --
        {type="g8",p1=200,p2="crt",re={g={{p4=5,index=1},{r1=4220,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=4220}},   --
        {type="g8",p1=906,p2="cdmg",re={g={{p4=5,index=1},{r1=4240,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=4240}},   --
        {type="g8",p1=93,p2="as",re={g={{p4=5,index=1},{r1=4260,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=4260}},   --
        {type="g1",p1=100,re={g={{p3=5,index=1},{r1=4280,index=2}}},serverreward={gjwf_p3=5,gjwf_r1=4280}},   --
        {type="g7",p1=20,re={g={{p4=5,index=1},{r1=4300,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=4300}},   --
        {type="g8",p1=1780,p2="atk",re={g={{p4=5,index=1},{r1=4320,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=4320}},   --
        {type="g8",p1=1569,p2="hp",re={g={{p4=5,index=1},{r1=4340,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=4340}},   --
        {type="g8",p1=2100,p2="hpr",re={g={{p4=5,index=1},{r1=4360,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=4360}},   --
        {type="g7",p1=40,re={g={{p3=5,index=1},{r1=4380,index=2}}},serverreward={gjwf_p3=5,gjwf_r1=4380}},   --
        {type="g5",p1=35,re={g={{p4=5,index=1},{r1=4420,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=4420}},   --
        {type="g6",p1=35,re={g={{p4=5,index=1},{r1=4440,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=4440}},   --
        {type="g1",p1=55,re={g={{p4=5,index=1},{r1=4460,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=4460}},   --
        {type="g8",p1=215,p2="crt",re={g={{p4=5,index=1},{r1=4500,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=4500}},   --
        {type="g8",p1=938,p2="cdmg",re={g={{p3=5,index=1},{r1=4520,index=2}}},serverreward={gjwf_p3=5,gjwf_r1=4520}},   --
        {type="g8",p1=96,p2="as",re={g={{p4=5,index=1},{r1=4540,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=4540}},   --
        {type="g7",p1=60,re={g={{p4=5,index=1},{r1=4560,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=4560}},   --
        {type="g5",p1=35,re={g={{p4=5,index=1},{r1=4600,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=4600}},   --
        {type="g6",p1=35,re={g={{p4=5,index=1},{r1=4620,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=4620}},   --
        {type="g8",p1=1840,p2="atk",re={g={{p3=5,index=1},{r1=4640,index=2}}},serverreward={gjwf_p3=5,gjwf_r1=4640}},   --
        {type="g8",p1=1621,p2="hp",re={g={{p4=5,index=1},{r1=4660,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=4660}},   --
        {type="g8",p1=2170,p2="hpr",re={g={{p4=5,index=1},{r1=4680,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=4680}},   --
        {type="g7",p1=80,re={g={{p4=5,index=1},{r1=4700,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=4700}},   --
        {type="g5",p1=35,re={g={{p4=5,index=1},{r1=4760,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=4760}},   --
        {type="g6",p1=35,re={g={{p3=5,index=1},{r1=4780,index=2}}},serverreward={gjwf_p3=5,gjwf_r1=4780}},   --
        {type="g7",p1=100,re={g={{p4=5,index=1},{r1=4800,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=4800}},   --
        {type="g8",p1=230,p2="crt",re={g={{p4=5,index=1},{r1=4820,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=4820}},   --
        {type="g8",p1=969,p2="cdmg",re={g={{p4=5,index=1},{r1=4840,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=4840}},   --
        {type="g8",p1=99,p2="as",re={g={{p4=5,index=1},{r1=4860,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=4860}},   --
        {type="g1",p1=110,re={g={{p3=5,index=1},{r1=4880,index=2}}},serverreward={gjwf_p3=5,gjwf_r1=4880}},   --
        {type="g7",p1=20,re={g={{p4=5,index=1},{r1=4900,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=4900}},   --
        {type="g8",p1=1896,p2="atk",re={g={{p4=5,index=1},{r1=4920,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=4920}},   --
        {type="g8",p1=1671,p2="hp",re={g={{p4=5,index=1},{r1=4940,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=4940}},   --
        {type="g8",p1=2236,p2="hpr",re={g={{p4=5,index=1},{r1=4960,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=4960}},   --
        {type="g7",p1=40,re={g={{p3=5,index=1},{r1=4980,index=2}}},serverreward={gjwf_p3=5,gjwf_r1=4980}},   --
        {type="g5",p1=35,re={g={{p4=5,index=1},{r1=5020,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=5020}},   --
        {type="g6",p1=35,re={g={{p4=5,index=1},{r1=5040,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=5040}},   --
        {type="g1",p1=60,re={g={{p4=5,index=1},{r1=5060,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=5060}},   --
        {type="g8",p1=245,p2="crt",re={g={{p4=5,index=1},{r1=5100,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=5100}},   --
        {type="g8",p1=999,p2="cdmg",re={g={{p3=5,index=1},{r1=5120,index=2}}},serverreward={gjwf_p3=5,gjwf_r1=5120}},   --
        {type="g8",p1=102,p2="as",re={g={{p4=5,index=1},{r1=5140,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=5140}},   --
        {type="g7",p1=60,re={g={{p4=5,index=1},{r1=5160,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=5160}},   --
        {type="g5",p1=35,re={g={{p4=5,index=1},{r1=5200,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=5200}},   --
        {type="g6",p1=35,re={g={{p4=5,index=1},{r1=5220,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=5220}},   --
        {type="g8",p1=1952,p2="atk",re={g={{p3=5,index=1},{r1=5240,index=2}}},serverreward={gjwf_p3=5,gjwf_r1=5240}},   --
        {type="g8",p1=1720,p2="hp",re={g={{p4=5,index=1},{r1=5260,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=5260}},   --
        {type="g8",p1=2302,p2="hpr",re={g={{p4=5,index=1},{r1=5280,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=5280}},   --
        {type="g7",p1=80,re={g={{p4=5,index=1},{r1=5300,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=5300}},   --
        {type="g5",p1=35,re={g={{p4=5,index=1},{r1=5360,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=5360}},   --
        {type="g6",p1=35,re={g={{p3=5,index=1},{r1=5380,index=2}}},serverreward={gjwf_p3=5,gjwf_r1=5380}},   --
        {type="g7",p1=100,re={g={{p4=5,index=1},{r1=5400,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=5400}},   --
        {type="g8",p1=260,p2="crt",re={g={{p4=5,index=1},{r1=5420,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=5420}},   --
        {type="g8",p1=1028,p2="cdmg",re={g={{p4=5,index=1},{r1=5440,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=5440}},   --
        {type="g8",p1=105,p2="as",re={g={{p4=5,index=1},{r1=5460,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=5460}},   --
        {type="g1",p1=120,re={g={{p3=5,index=1},{r1=5480,index=2}}},serverreward={gjwf_p3=5,gjwf_r1=5480}},   --
        {type="g7",p1=20,re={g={{p4=5,index=1},{r1=5500,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=5500}},   --
        {type="g8",p1=2006,p2="atk",re={g={{p4=5,index=1},{r1=5520,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=5520}},   --
        {type="g8",p1=1767,p2="hp",re={g={{p4=5,index=1},{r1=5540,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=5540}},   --
        {type="g8",p1=2365,p2="hpr",re={g={{p4=5,index=1},{r1=5560,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=5560}},   --
        {type="g7",p1=40,re={g={{p3=5,index=1},{r1=5580,index=2}}},serverreward={gjwf_p3=5,gjwf_r1=5580}},   --
        {type="g5",p1=35,re={g={{p4=5,index=1},{r1=5620,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=5620}},   --
        {type="g6",p1=35,re={g={{p4=5,index=1},{r1=5640,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=5640}},   --
        {type="g1",p1=65,re={g={{p4=5,index=1},{r1=5660,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=5660}},   --
        {type="g8",p1=275,p2="crt",re={g={{p4=5,index=1},{r1=5700,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=5700}},   --
        {type="g8",p1=1056,p2="cdmg",re={g={{p3=5,index=1},{r1=5720,index=2}}},serverreward={gjwf_p3=5,gjwf_r1=5720}},   --
        {type="g8",p1=108,p2="as",re={g={{p4=5,index=1},{r1=5740,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=5740}},   --
        {type="g7",p1=60,re={g={{p4=5,index=1},{r1=5760,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=5760}},   --
        {type="g5",p1=35,re={g={{p4=5,index=1},{r1=5800,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=5800}},   --
        {type="g6",p1=35,re={g={{p4=5,index=1},{r1=5820,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=5820}},   --
        {type="g8",p1=2059,p2="atk",re={g={{p3=5,index=1},{r1=5840,index=2}}},serverreward={gjwf_p3=5,gjwf_r1=5840}},   --
        {type="g8",p1=1814,p2="hp",re={g={{p4=5,index=1},{r1=5860,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=5860}},   --
        {type="g8",p1=2427,p2="hpr",re={g={{p4=5,index=1},{r1=5880,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=5880}},   --
        {type="g7",p1=80,re={g={{p4=5,index=1},{r1=5900,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=5900}},   --
        {type="g5",p1=35,re={g={{p4=5,index=1},{r1=5960,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=5960}},   --
        {type="g6",p1=35,re={g={{p3=5,index=1},{r1=5980,index=2}}},serverreward={gjwf_p3=5,gjwf_r1=5980}},   --
        {type="g7",p1=100,re={g={{p4=5,index=1},{r1=6000,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=6000}},   --
        {type="g8",p1=290,p2="crt",re={g={{p4=5,index=1},{r1=6020,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=6020}},   --
        {type="g8",p1=1084,p2="cdmg",re={g={{p4=5,index=1},{r1=6040,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=6040}},   --
        {type="g8",p1=111,p2="as",re={g={{p4=5,index=1},{r1=6060,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=6060}},   --
        {type="g1",p1=130,re={g={{p3=5,index=1},{r1=6080,index=2}}},serverreward={gjwf_p3=5,gjwf_r1=6080}},   --
        {type="g7",p1=20,re={g={{p4=5,index=1},{r1=6100,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=6100}},   --
        {type="g8",p1=2109,p2="atk",re={g={{p4=5,index=1},{r1=6120,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=6120}},   --
        {type="g8",p1=1859,p2="hp",re={g={{p4=5,index=1},{r1=6140,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=6140}},   --
        {type="g8",p1=2487,p2="hpr",re={g={{p4=5,index=1},{r1=6160,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=6160}},   --
        {type="g7",p1=40,re={g={{p3=5,index=1},{r1=6180,index=2}}},serverreward={gjwf_p3=5,gjwf_r1=6180}},   --
        {type="g5",p1=35,re={g={{p4=5,index=1},{r1=6220,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=6220}},   --
        {type="g6",p1=35,re={g={{p4=5,index=1},{r1=6240,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=6240}},   --
        {type="g1",p1=70,re={g={{p4=5,index=1},{r1=6260,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=6260}},   --
        {type="g8",p1=305,p2="crt",re={g={{p4=5,index=1},{r1=6300,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=6300}},   --
        {type="g8",p1=1111,p2="cdmg",re={g={{p3=5,index=1},{r1=6320,index=2}}},serverreward={gjwf_p3=5,gjwf_r1=6320}},   --
        {type="g8",p1=114,p2="as",re={g={{p4=5,index=1},{r1=6340,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=6340}},   --
        {type="g7",p1=60,re={g={{p4=5,index=1},{r1=6360,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=6360}},   --
        {type="g5",p1=35,re={g={{p4=5,index=1},{r1=6400,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=6400}},   --
        {type="g6",p1=35,re={g={{p4=5,index=1},{r1=6420,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=6420}},   --
        {type="g8",p1=2159,p2="atk",re={g={{p3=5,index=1},{r1=6440,index=2}}},serverreward={gjwf_p3=5,gjwf_r1=6440}},   --
        {type="g8",p1=1903,p2="hp",re={g={{p4=5,index=1},{r1=6460,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=6460}},   --
        {type="g8",p1=2546,p2="hpr",re={g={{p4=5,index=1},{r1=6480,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=6480}},   --
        {type="g7",p1=80,re={g={{p4=5,index=1},{r1=6500,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=6500}},   --
        {type="g5",p1=35,re={g={{p4=5,index=1},{r1=6560,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=6560}},   --
        {type="g6",p1=35,re={g={{p3=5,index=1},{r1=6580,index=2}}},serverreward={gjwf_p3=5,gjwf_r1=6580}},   --
        {type="g7",p1=100,re={g={{p4=5,index=1},{r1=6600,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=6600}},   --
        {type="g8",p1=320,p2="crt",re={g={{p4=5,index=1},{r1=6620,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=6620}},   --
        {type="g8",p1=1137,p2="cdmg",re={g={{p4=5,index=1},{r1=6640,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=6640}},   --
        {type="g8",p1=116,p2="as",re={g={{p4=5,index=1},{r1=6660,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=6660}},   --
        {type="g1",p1=140,re={g={{p3=5,index=1},{r1=6680,index=2}}},serverreward={gjwf_p3=5,gjwf_r1=6680}},   --
        {type="g7",p1=20,re={g={{p4=5,index=1},{r1=6700,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=6700}},   --
        {type="g8",p1=2208,p2="atk",re={g={{p4=5,index=1},{r1=6720,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=6720}},   --
        {type="g8",p1=1945,p2="hp",re={g={{p4=5,index=1},{r1=6740,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=6740}},   --
        {type="g8",p1=2603,p2="hpr",re={g={{p4=5,index=1},{r1=6760,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=6760}},   --
        {type="g7",p1=40,re={g={{p3=5,index=1},{r1=6780,index=2}}},serverreward={gjwf_p3=5,gjwf_r1=6780}},   --
        {type="g5",p1=35,re={g={{p4=5,index=1},{r1=6820,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=6820}},   --
        {type="g6",p1=35,re={g={{p4=5,index=1},{r1=6840,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=6840}},   --
        {type="g1",p1=75,re={g={{p4=5,index=1},{r1=6860,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=6860}},   --
        {type="g8",p1=335,p2="crt",re={g={{p4=5,index=1},{r1=6900,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=6900}},   --
        {type="g8",p1=1163,p2="cdmg",re={g={{p3=5,index=1},{r1=6920,index=2}}},serverreward={gjwf_p3=5,gjwf_r1=6920}},   --
        {type="g8",p1=119,p2="as",re={g={{p4=5,index=1},{r1=6940,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=6940}},   --
        {type="g7",p1=60,re={g={{p4=5,index=1},{r1=6960,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=6960}},   --
        {type="g5",p1=35,re={g={{p4=5,index=1},{r1=7000,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=7000}},   --
        {type="g6",p1=35,re={g={{p4=5,index=1},{r1=7020,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=7020}},   --
        {type="g8",p1=2256,p2="atk",re={g={{p3=5,index=1},{r1=7040,index=2}}},serverreward={gjwf_p3=5,gjwf_r1=7040}},   --
        {type="g8",p1=1987,p2="hp",re={g={{p4=5,index=1},{r1=7060,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=7060}},   --
        {type="g8",p1=2659,p2="hpr",re={g={{p4=5,index=1},{r1=7080,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=7080}},   --
        {type="g7",p1=80,re={g={{p4=5,index=1},{r1=7100,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=7100}},   --
        {type="g5",p1=35,re={g={{p4=5,index=1},{r1=7160,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=7160}},   --
        {type="g6",p1=35,re={g={{p3=5,index=1},{r1=7180,index=2}}},serverreward={gjwf_p3=5,gjwf_r1=7180}},   --
        {type="g7",p1=100,re={g={{p4=5,index=1},{r1=7200,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=7200}},   --
        {type="g8",p1=350,p2="crt",re={g={{p4=5,index=1},{r1=7220,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=7220}},   --
        {type="g8",p1=1188,p2="cdmg",re={g={{p4=5,index=1},{r1=7240,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=7240}},   --
        {type="g8",p1=121,p2="as",re={g={{p4=5,index=1},{r1=7260,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=7260}},   --
        {type="g1",p1=150,re={g={{p3=5,index=1},{r1=7280,index=2}}},serverreward={gjwf_p3=5,gjwf_r1=7280}},   --
        {type="g7",p1=20,re={g={{p4=5,index=1},{r1=7300,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=7300}},   --
        {type="g8",p1=2303,p2="atk",re={g={{p4=5,index=1},{r1=7320,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=7320}},   --
        {type="g8",p1=2109,p2="hp",re={g={{p4=5,index=1},{r1=7340,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=7340}},   --
        {type="g8",p1=2821,p2="hpr",re={g={{p4=5,index=1},{r1=7360,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=7360}},   --
        {type="g7",p1=40,re={g={{p3=5,index=1},{r1=7380,index=2}}},serverreward={gjwf_p3=5,gjwf_r1=7380}},   --
        {type="g5",p1=35,re={g={{p4=5,index=1},{r1=7420,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=7420}},   --
        {type="g6",p1=35,re={g={{p4=5,index=1},{r1=7440,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=7440}},   --
        {type="g1",p1=80,re={g={{p4=5,index=1},{r1=7460,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=7460}},   --
        {type="g8",p1=395,p2="crt",re={g={{p4=5,index=1},{r1=7500,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=7500}},   --
        {type="g8",p1=1261,p2="cdmg",re={g={{p3=5,index=1},{r1=7520,index=2}}},serverreward={gjwf_p3=5,gjwf_r1=7520}},   --
        {type="g8",p1=129,p2="as",re={g={{p4=5,index=1},{r1=7540,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=7540}},   --
        {type="g7",p1=60,re={g={{p4=5,index=1},{r1=7560,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=7560}},   --
        {type="g5",p1=35,re={g={{p4=5,index=1},{r1=7600,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=7600}},   --
        {type="g6",p1=35,re={g={{p4=5,index=1},{r1=7620,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=7620}},   --
        {type="g8",p1=2439,p2="atk",re={g={{p3=5,index=1},{r1=7640,index=2}}},serverreward={gjwf_p3=5,gjwf_r1=7640}},   --
        {type="g8",p1=2148,p2="hp",re={g={{p4=5,index=1},{r1=7660,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=7660}},   --
        {type="g8",p1=2873,p2="hpr",re={g={{p4=5,index=1},{r1=7680,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=7680}},   --
        {type="g7",p1=80,re={g={{p4=5,index=1},{r1=7700,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=7700}},   --
        {type="g5",p1=35,re={g={{p4=5,index=1},{r1=7760,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=7760}},   --
        {type="g6",p1=35,re={g={{p3=5,index=1},{r1=7780,index=2}}},serverreward={gjwf_p3=5,gjwf_r1=7780}},   --
        {type="g7",p1=100,re={g={{p4=5,index=1},{r1=7800,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=7800}},   --
        {type="g8",p1=410,p2="crt",re={g={{p4=5,index=1},{r1=7820,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=7820}},   --
        {type="g8",p1=1284,p2="cdmg",re={g={{p4=5,index=1},{r1=7840,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=7840}},   --
        {type="g8",p1=131,p2="as",re={g={{p4=5,index=1},{r1=7860,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=7860}},   --
        {type="g1",p1=160,re={g={{p3=5,index=1},{r1=7880,index=2}}},serverreward={gjwf_p3=5,gjwf_r1=7880}},   --
        {type="g7",p1=20,re={g={{p4=5,index=1},{r1=7900,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=7900}},   --
        {type="g8",p1=2394,p2="atk",re={g={{p4=5,index=1},{r1=7920,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=7920}},   --
        {type="g8",p1=2109,p2="hp",re={g={{p4=5,index=1},{r1=7940,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=7940}},   --
        {type="g8",p1=2821,p2="hpr",re={g={{p4=5,index=1},{r1=7960,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=7960}},   --
        {type="g7",p1=40,re={g={{p3=5,index=1},{r1=7980,index=2}}},serverreward={gjwf_p3=5,gjwf_r1=7980}},   --
        {type="g5",p1=35,re={g={{p4=5,index=1},{r1=8020,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=8020}},   --
        {type="g6",p1=35,re={g={{p4=5,index=1},{r1=8040,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=8040}},   --
        {type="g1",p1=90,re={g={{p4=5,index=1},{r1=8060,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=8060}},   --
        {type="g8",p1=425,p2="crt",re={g={{p4=5,index=1},{r1=8100,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=8100}},   --
        {type="g8",p1=1307,p2="cdmg",re={g={{p3=5,index=1},{r1=8120,index=2}}},serverreward={gjwf_p3=5,gjwf_r1=8120}},   --
        {type="g8",p1=134,p2="as",re={g={{p4=5,index=1},{r1=8140,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=8140}},   --
        {type="g7",p1=60,re={g={{p4=5,index=1},{r1=8160,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=8160}},   --
        {type="g5",p1=35,re={g={{p4=5,index=1},{r1=8200,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=8200}},   --
        {type="g6",p1=35,re={g={{p4=5,index=1},{r1=8220,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=8220}},   --
        {type="g8",p1=2525,p2="atk",re={g={{p3=5,index=1},{r1=8240,index=2}}},serverreward={gjwf_p3=5,gjwf_r1=8240}},   --
        {type="g8",p1=2223,p2="hp",re={g={{p4=5,index=1},{r1=8260,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=8260}},   --
        {type="g8",p1=2974,p2="hpr",re={g={{p4=5,index=1},{r1=8280,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=8280}},   --
        {type="g7",p1=80,re={g={{p4=5,index=1},{r1=8300,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=8300}},   --
        {type="g5",p1=35,re={g={{p4=5,index=1},{r1=8360,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=8360}},   --
        {type="g6",p1=35,re={g={{p3=5,index=1},{r1=8380,index=2}}},serverreward={gjwf_p3=5,gjwf_r1=8380}},   --
        {type="g7",p1=100,re={g={{p4=5,index=1},{r1=8400,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=8400}},   --
        {type="g8",p1=440,p2="crt",re={g={{p4=5,index=1},{r1=8420,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=8420}},   --
        {type="g8",p1=1329,p2="cdmg",re={g={{p4=5,index=1},{r1=8440,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=8440}},   --
        {type="g8",p1=136,p2="as",re={g={{p4=5,index=1},{r1=8460,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=8460}},   --
        {type="g1",p1=180,re={g={{p3=5,index=1},{r1=8480,index=2}}},serverreward={gjwf_p3=5,gjwf_r1=8480}},   --
        {type="g7",p1=20,re={g={{p4=5,index=1},{r1=8500,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=8500}},   --
        {type="g8",p1=2482,p2="atk",re={g={{p4=5,index=1},{r1=8520,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=8520}},   --
        {type="g8",p1=2186,p2="hp",re={g={{p4=5,index=1},{r1=8540,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=8540}},   --
        {type="g8",p1=2924,p2="hpr",re={g={{p4=5,index=1},{r1=8560,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=8560}},   --
        {type="g7",p1=40,re={g={{p3=5,index=1},{r1=8580,index=2}}},serverreward={gjwf_p3=5,gjwf_r1=8580}},   --
        {type="g5",p1=35,re={g={{p4=5,index=1},{r1=8620,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=8620}},   --
        {type="g6",p1=35,re={g={{p4=5,index=1},{r1=8640,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=8640}},   --
        {type="g1",p1=95,re={g={{p4=5,index=1},{r1=8660,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=8660}},   --
        {type="g8",p1=455,p2="crt",re={g={{p4=5,index=1},{r1=8700,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=8700}},   --
        {type="g8",p1=1351,p2="cdmg",re={g={{p3=5,index=1},{r1=8720,index=2}}},serverreward={gjwf_p3=5,gjwf_r1=8720}},   --
        {type="g8",p1=138,p2="as",re={g={{p4=5,index=1},{r1=8740,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=8740}},   --
        {type="g7",p1=60,re={g={{p4=5,index=1},{r1=8760,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=8760}},   --
        {type="g5",p1=35,re={g={{p4=5,index=1},{r1=8800,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=8800}},   --
        {type="g6",p1=35,re={g={{p4=5,index=1},{r1=8820,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=8820}},   --
        {type="g8",p1=2609,p2="atk",re={g={{p3=5,index=1},{r1=8840,index=2}}},serverreward={gjwf_p3=5,gjwf_r1=8840}},   --
        {type="g8",p1=2297,p2="hp",re={g={{p4=5,index=1},{r1=8860,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=8860}},   --
        {type="g8",p1=3072,p2="hpr",re={g={{p4=5,index=1},{r1=8880,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=8880}},   --
        {type="g7",p1=80,re={g={{p4=5,index=1},{r1=8900,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=8900}},   --
        {type="g5",p1=35,re={g={{p4=5,index=1},{r1=8960,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=8960}},   --
        {type="g6",p1=35,re={g={{p3=5,index=1},{r1=8980,index=2}}},serverreward={gjwf_p3=5,gjwf_r1=8980}},   --
        {type="g7",p1=100,re={g={{p4=5,index=1},{r1=9000,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=9000}},   --
        {type="g8",p1=470,p2="crt",re={g={{p4=5,index=1},{r1=9020,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=9020}},   --
        {type="g8",p1=1373,p2="cdmg",re={g={{p4=5,index=1},{r1=9040,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=9040}},   --
        {type="g8",p1=140,p2="as",re={g={{p4=5,index=1},{r1=9060,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=9060}},   --
        {type="g1",p1=190,re={g={{p3=5,index=1},{r1=9080,index=2}}},serverreward={gjwf_p3=5,gjwf_r1=9080}},   --
        {type="g7",p1=20,re={g={{p4=5,index=1},{r1=9100,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=9100}},   --
        {type="g8",p1=2567,p2="atk",re={g={{p4=5,index=1},{r1=9120,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=9120}},   --
        {type="g8",p1=2260,p2="hp",re={g={{p4=5,index=1},{r1=9140,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=9140}},   --
        {type="g8",p1=3023,p2="hpr",re={g={{p4=5,index=1},{r1=9160,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=9160}},   --
        {type="g7",p1=40,re={g={{p3=5,index=1},{r1=9180,index=2}}},serverreward={gjwf_p3=5,gjwf_r1=9180}},   --
        {type="g5",p1=35,re={g={{p4=5,index=1},{r1=9220,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=9220}},   --
        {type="g6",p1=35,re={g={{p4=5,index=1},{r1=9240,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=9240}},   --
        {type="g1",p1=100,re={g={{p4=5,index=1},{r1=9260,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=9260}},   --
        {type="g8",p1=485,p2="crt",re={g={{p4=5,index=1},{r1=9300,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=9300}},   --
        {type="g8",p1=1395,p2="cdmg",re={g={{p3=5,index=1},{r1=9320,index=2}}},serverreward={gjwf_p3=5,gjwf_r1=9320}},   --
        {type="g8",p1=143,p2="as",re={g={{p4=5,index=1},{r1=9340,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=9340}},   --
        {type="g7",p1=60,re={g={{p4=5,index=1},{r1=9360,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=9360}},   --
        {type="g5",p1=35,re={g={{p4=5,index=1},{r1=9400,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=9400}},   --
        {type="g6",p1=35,re={g={{p4=5,index=1},{r1=9420,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=9420}},   --
        {type="g8",p1=2689,p2="atk",re={g={{p3=5,index=1},{r1=9440,index=2}}},serverreward={gjwf_p3=5,gjwf_r1=9440}},   --
        {type="g8",p1=2367,p2="hp",re={g={{p4=5,index=1},{r1=9460,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=9460}},   --
        {type="g8",p1=3166,p2="hpr",re={g={{p4=5,index=1},{r1=9480,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=9480}},   --
        {type="g7",p1=80,re={g={{p4=5,index=1},{r1=9500,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=9500}},   --
        {type="g5",p1=35,re={g={{p4=5,index=1},{r1=9560,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=9560}},   --
        {type="g6",p1=35,re={g={{p3=5,index=1},{r1=9580,index=2}}},serverreward={gjwf_p3=5,gjwf_r1=9580}},   --
        {type="g7",p1=100,re={g={{p4=5,index=1},{r1=9600,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=9600}},   --
        {type="g8",p1=500,p2="crt",re={g={{p4=5,index=1},{r1=9620,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=9620}},   --
        {type="g8",p1=1416,p2="cdmg",re={g={{p4=5,index=1},{r1=9640,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=9640}},   --
        {type="g8",p1=145,p2="as",re={g={{p4=5,index=1},{r1=9660,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=9660}},   --
        {type="g1",p1=200,re={g={{p3=5,index=1},{r1=9680,index=2}}},serverreward={gjwf_p3=5,gjwf_r1=9680}},   --
        {type="g7",p1=20,re={g={{p4=5,index=1},{r1=9700,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=9700}},   --
        {type="g8",p1=2649,p2="atk",re={g={{p4=5,index=1},{r1=9720,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=9720}},   --
        {type="g8",p1=2332,p2="hp",re={g={{p4=5,index=1},{r1=9740,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=9740}},   --
        {type="g8",p1=3119,p2="hpr",re={g={{p4=5,index=1},{r1=9760,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=9760}},   --
        {type="g7",p1=40,re={g={{p3=5,index=1},{r1=9780,index=2}}},serverreward={gjwf_p3=5,gjwf_r1=9780}},   --
        {type="g5",p1=35,re={g={{p4=5,index=1},{r1=9820,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=9820}},   --
        {type="g6",p1=35,re={g={{p4=5,index=1},{r1=9840,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=9840}},   --
        {type="g1",p1=105,re={g={{p4=5,index=1},{r1=9860,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=9860}},   --
        {type="g8",p1=515,p2="crt",re={g={{p4=5,index=1},{r1=9900,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=9900}},   --
        {type="g8",p1=1437,p2="cdmg",re={g={{p3=5,index=1},{r1=9920,index=2}}},serverreward={gjwf_p3=5,gjwf_r1=9920}},   --
        {type="g8",p1=147,p2="as",re={g={{p4=5,index=1},{r1=9940,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=9940}},   --
        {type="g7",p1=60,re={g={{p4=5,index=1},{r1=9960,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=9960}},   --
        {type="g5",p1=35,re={g={{p4=5,index=1},{r1=10000,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=10000}},   --
        {type="g6",p1=35,re={g={{p4=5,index=1},{r1=10020,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=10020}},   --
        {type="g8",p1=2767,p2="atk",re={g={{p3=5,index=1},{r1=10040,index=2}}},serverreward={gjwf_p3=5,gjwf_r1=10040}},   --
        {type="g8",p1=2437,p2="hp",re={g={{p4=5,index=1},{r1=10060,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=10060}},   --
        {type="g8",p1=3258,p2="hpr",re={g={{p4=5,index=1},{r1=10080,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=10080}},   --
        {type="g7",p1=80,re={g={{p4=5,index=1},{r1=10100,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=10100}},   --
        {type="g5",p1=35,re={g={{p4=5,index=1},{r1=10160,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=10160}},   --
        {type="g6",p1=35,re={g={{p3=5,index=1},{r1=10180,index=2}}},serverreward={gjwf_p3=5,gjwf_r1=10180}},   --
        {type="g7",p1=100,re={g={{p4=5,index=1},{r1=10200,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=10200}},   --
        {type="g8",p1=530,p2="crt",re={g={{p4=5,index=1},{r1=10220,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=10220}},   --
        {type="g8",p1=1457,p2="cdmg",re={g={{p4=5,index=1},{r1=10240,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=10240}},   --
        {type="g8",p1=149,p2="as",re={g={{p4=5,index=1},{r1=10260,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=10260}},   --
        {type="g1",p1=210,re={g={{p3=5,index=1},{r1=10280,index=2}}},serverreward={gjwf_p3=5,gjwf_r1=10280}},   --
        {type="g7",p1=20,re={g={{p4=5,index=1},{r1=10300,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=10300}},   --
        {type="g8",p1=2728,p2="atk",re={g={{p4=5,index=1},{r1=10320,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=10320}},   --
        {type="g8",p1=2402,p2="hp",re={g={{p4=5,index=1},{r1=10340,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=10340}},   --
        {type="g8",p1=3212,p2="hpr",re={g={{p4=5,index=1},{r1=10360,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=10360}},   --
        {type="g7",p1=40,re={g={{p3=5,index=1},{r1=10380,index=2}}},serverreward={gjwf_p3=5,gjwf_r1=10380}},   --
        {type="g5",p1=35,re={g={{p4=5,index=1},{r1=10420,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=10420}},   --
        {type="g6",p1=35,re={g={{p4=5,index=1},{r1=10440,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=10440}},   --
        {type="g1",p1=105,re={g={{p4=5,index=1},{r1=10460,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=10460}},   --
        {type="g8",p1=515,p2="crt",re={g={{p4=5,index=1},{r1=10500,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=10500}},   --
        {type="g8",p1=1437,p2="cdmg",re={g={{p3=5,index=1},{r1=10520,index=2}}},serverreward={gjwf_p3=5,gjwf_r1=10520}},   --
        {type="g8",p1=151,p2="as",re={g={{p4=5,index=1},{r1=10540,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=10540}},   --
        {type="g7",p1=60,re={g={{p4=5,index=1},{r1=10560,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=10560}},   --
        {type="g5",p1=35,re={g={{p4=5,index=1},{r1=10600,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=10600}},   --
        {type="g6",p1=35,re={g={{p4=5,index=1},{r1=10620,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=10620}},   --
        {type="g8",p1=2843,p2="atk",re={g={{p3=5,index=1},{r1=10640,index=2}}},serverreward={gjwf_p3=5,gjwf_r1=10640}},   --
        {type="g8",p1=2504,p2="hp",re={g={{p4=5,index=1},{r1=10660,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=10660}},   --
        {type="g8",p1=3348,p2="hpr",re={g={{p4=5,index=1},{r1=10680,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=10680}},   --
        {type="g7",p1=80,re={g={{p4=5,index=1},{r1=10700,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=10700}},   --
        {type="g5",p1=35,re={g={{p4=5,index=1},{r1=10760,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=10760}},   --
        {type="g6",p1=35,re={g={{p3=5,index=1},{r1=10780,index=2}}},serverreward={gjwf_p3=5,gjwf_r1=10780}},   --
        {type="g7",p1=100,re={g={{p4=5,index=1},{r1=10800,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=10800}},   --
        {type="g8",p1=560,p2="crt",re={g={{p4=5,index=1},{r1=10820,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=10820}},   --
        {type="g8",p1=1497,p2="cdmg",re={g={{p4=5,index=1},{r1=10840,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=10840}},   --
        {type="g8",p1=153,p2="as",re={g={{p4=5,index=1},{r1=10860,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=10860}},   --
        {type="g1",p1=220,re={g={{p3=5,index=1},{r1=10880,index=2}}},serverreward={gjwf_p3=5,gjwf_r1=10880}},   --
        {type="g7",p1=20,re={g={{p4=5,index=1},{r1=10900,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=10900}},   --
        {type="g8",p1=2805,p2="atk",re={g={{p4=5,index=1},{r1=10920,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=10920}},   --
        {type="g8",p1=2471,p2="hp",re={g={{p4=5,index=1},{r1=10940,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=10940}},   --
        {type="g8",p1=3303,p2="hpr",re={g={{p4=5,index=1},{r1=10960,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=10960}},   --
        {type="g7",p1=40,re={g={{p3=5,index=1},{r1=10980,index=2}}},serverreward={gjwf_p3=5,gjwf_r1=10980}},   --
        {type="g5",p1=35,re={g={{p4=5,index=1},{r1=11020,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=11020}},   --
        {type="g6",p1=35,re={g={{p4=5,index=1},{r1=11040,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=11040}},   --
        {type="g1",p1=110,re={g={{p4=5,index=1},{r1=11060,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=11060}},   --
        {type="g8",p1=545,p2="crt",re={g={{p4=5,index=1},{r1=11100,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=11100}},   --
        {type="g8",p1=1477,p2="cdmg",re={g={{p3=5,index=1},{r1=11120,index=2}}},serverreward={gjwf_p3=5,gjwf_r1=11120}},   --
        {type="g8",p1=151,p2="as",re={g={{p4=5,index=1},{r1=11140,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=11140}},   --
        {type="g7",p1=60,re={g={{p4=5,index=1},{r1=11160,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=11160}},   --
        {type="g5",p1=35,re={g={{p4=5,index=1},{r1=11200,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=11200}},   --
        {type="g6",p1=35,re={g={{p4=5,index=1},{r1=11220,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=11220}},   --
        {type="g8",p1=2917,p2="atk",re={g={{p3=5,index=1},{r1=11240,index=2}}},serverreward={gjwf_p3=5,gjwf_r1=11240}},   --
        {type="g8",p1=2569,p2="hp",re={g={{p4=5,index=1},{r1=11260,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=11260}},   --
        {type="g8",p1=3435,p2="hpr",re={g={{p4=5,index=1},{r1=11280,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=11280}},   --
        {type="g7",p1=80,re={g={{p4=5,index=1},{r1=11300,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=11300}},   --
        {type="g5",p1=35,re={g={{p4=5,index=1},{r1=11360,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=11360}},   --
        {type="g6",p1=35,re={g={{p3=5,index=1},{r1=11380,index=2}}},serverreward={gjwf_p3=5,gjwf_r1=11380}},   --
        {type="g7",p1=100,re={g={{p4=5,index=1},{r1=11400,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=11400}},   --
        {type="g8",p1=590,p2="crt",re={g={{p4=5,index=1},{r1=11420,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=11420}},   --
        {type="g8",p1=1536,p2="cdmg",re={g={{p4=5,index=1},{r1=11440,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=11440}},   --
        {type="g8",p1=157,p2="as",re={g={{p4=5,index=1},{r1=11460,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=11460}},   --
        {type="g1",p1=230,re={g={{p3=5,index=1},{r1=11480,index=2}}},serverreward={gjwf_p3=5,gjwf_r1=11480}},   --
        {type="g7",p1=20,re={g={{p4=5,index=1},{r1=11500,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=11500}},   --
        {type="g8",p1=2880,p2="atk",re={g={{p4=5,index=1},{r1=11520,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=11520}},   --
        {type="g8",p1=2537,p2="hp",re={g={{p4=5,index=1},{r1=11540,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=11540}},   --
        {type="g8",p1=3392,p2="hpr",re={g={{p4=5,index=1},{r1=11560,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=11560}},   --
        {type="g7",p1=40,re={g={{p3=5,index=1},{r1=11580,index=2}}},serverreward={gjwf_p3=5,gjwf_r1=11580}},   --
        {type="g5",p1=35,re={g={{p4=5,index=1},{r1=11620,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=11620}},   --
        {type="g6",p1=35,re={g={{p4=5,index=1},{r1=11640,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=11640}},   --
        {type="g1",p1=115,re={g={{p4=5,index=1},{r1=11660,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=11660}},   --
        {type="g8",p1=575,p2="crt",re={g={{p4=5,index=1},{r1=11700,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=11700}},   --
        {type="g8",p1=1517,p2="cdmg",re={g={{p3=5,index=1},{r1=11720,index=2}}},serverreward={gjwf_p3=5,gjwf_r1=11720}},   --
        {type="g8",p1=155,p2="as",re={g={{p4=5,index=1},{r1=11740,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=11740}},   --
        {type="g7",p1=60,re={g={{p4=5,index=1},{r1=11760,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=11760}},   --
        {type="g5",p1=35,re={g={{p4=5,index=1},{r1=11800,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=11800}},   --
        {type="g6",p1=35,re={g={{p4=5,index=1},{r1=11820,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=11820}},   --
        {type="g8",p1=2990,p2="atk",re={g={{p3=5,index=1},{r1=11840,index=2}}},serverreward={gjwf_p3=5,gjwf_r1=11840}},   --
        {type="g8",p1=2633,p2="hp",re={g={{p4=5,index=1},{r1=11860,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=11860}},   --
        {type="g8",p1=3520,p2="hpr",re={g={{p4=5,index=1},{r1=11880,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=11880}},   --
        {type="g7",p1=80,re={g={{p4=5,index=1},{r1=11900,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=11900}},   --
        {type="g5",p1=35,re={g={{p4=5,index=1},{r1=11960,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=11960}},   --
        {type="g6",p1=35,re={g={{p3=5,index=1},{r1=11980,index=2}}},serverreward={gjwf_p3=5,gjwf_r1=11980}},   --
        {type="g7",p1=100,re={g={{p4=5,index=1},{r1=12000,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=12000}},   --
        {type="g8",p1=620,p2="crt",re={g={{p4=5,index=1},{r1=12020,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=12020}},   --
        {type="g8",p1=1574,p2="cdmg",re={g={{p4=5,index=1},{r1=12040,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=12040}},   --
        {type="g8",p1=161,p2="as",re={g={{p4=5,index=1},{r1=12060,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=12060}},   --
        {type="g1",p1=240,re={g={{p3=5,index=1},{r1=12080,index=2}}},serverreward={gjwf_p3=5,gjwf_r1=12080}},   --
        {type="g7",p1=20,re={g={{p4=5,index=1},{r1=12100,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=12100}},   --
        {type="g8",p1=2954,p2="atk",re={g={{p4=5,index=1},{r1=12120,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=12120}},   --
        {type="g8",p1=2601,p2="hp",re={g={{p4=5,index=1},{r1=12140,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=12140}},   --
        {type="g8",p1=3478,p2="hpr",re={g={{p4=5,index=1},{r1=12160,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=12160}},   --
        {type="g7",p1=40,re={g={{p3=5,index=1},{r1=12180,index=2}}},serverreward={gjwf_p3=5,gjwf_r1=12180}},   --
        {type="g5",p1=35,re={g={{p4=5,index=1},{r1=12220,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=12220}},   --
        {type="g6",p1=35,re={g={{p4=5,index=1},{r1=12240,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=12240}},   --
        {type="g1",p1=120,re={g={{p4=5,index=1},{r1=12260,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=12260}},   --
        {type="g8",p1=605,p2="crt",re={g={{p4=5,index=1},{r1=12300,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=12300}},   --
        {type="g8",p1=1555,p2="cdmg",re={g={{p3=5,index=1},{r1=12320,index=2}}},serverreward={gjwf_p3=5,gjwf_r1=12320}},   --
        {type="g8",p1=159,p2="as",re={g={{p4=5,index=1},{r1=12340,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=12340}},   --
        {type="g7",p1=60,re={g={{p4=5,index=1},{r1=12360,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=12360}},   --
        {type="g5",p1=35,re={g={{p4=5,index=1},{r1=12400,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=12400}},   --
        {type="g6",p1=35,re={g={{p4=5,index=1},{r1=12420,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=12420}},   --
        {type="g8",p1=2990,p2="atk",re={g={{p3=5,index=1},{r1=12440,index=2}}},serverreward={gjwf_p3=5,gjwf_r1=12440}},   --
        {type="g8",p1=2695,p2="hp",re={g={{p4=5,index=1},{r1=12460,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=12460}},   --
        {type="g8",p1=3603,p2="hpr",re={g={{p4=5,index=1},{r1=12480,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=12480}},   --
        {type="g7",p1=80,re={g={{p4=5,index=1},{r1=12500,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=12500}},   --
        {type="g5",p1=35,re={g={{p4=5,index=1},{r1=12560,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=12560}},   --
        {type="g6",p1=35,re={g={{p3=5,index=1},{r1=12580,index=2}}},serverreward={gjwf_p3=5,gjwf_r1=12580}},   --
        {type="g7",p1=100,re={g={{p4=5,index=1},{r1=12600,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=12600}},   --
        {type="g8",p1=650,p2="crt",re={g={{p4=5,index=1},{r1=12620,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=12620}},   --
        {type="g8",p1=1611,p2="cdmg",re={g={{p4=5,index=1},{r1=12640,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=12640}},   --
        {type="g8",p1=165,p2="as",re={g={{p4=5,index=1},{r1=12660,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=12660}},   --
        {type="g1",p1=250,re={g={{p3=5,index=1},{r1=12680,index=2}}},serverreward={gjwf_p3=5,gjwf_r1=12680}},   --
        {type="g7",p1=20,re={g={{p4=5,index=1},{r1=12700,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=12700}},   --
        {type="g8",p1=3025,p2="atk",re={g={{p4=5,index=1},{r1=12720,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=12720}},   --
        {type="g8",p1=2664,p2="hp",re={g={{p4=5,index=1},{r1=12740,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=12740}},   --
        {type="g8",p1=3562,p2="hpr",re={g={{p4=5,index=1},{r1=12760,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=12760}},   --
        {type="g7",p1=40,re={g={{p3=5,index=1},{r1=12780,index=2}}},serverreward={gjwf_p3=5,gjwf_r1=12780}},   --
        {type="g5",p1=35,re={g={{p4=5,index=1},{r1=12820,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=12820}},   --
        {type="g6",p1=35,re={g={{p4=5,index=1},{r1=12840,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=12840}},   --
        {type="g1",p1=125,re={g={{p4=5,index=1},{r1=12860,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=12860}},   --
        {type="g8",p1=635,p2="crt",re={g={{p4=5,index=1},{r1=12900,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=12900}},   --
        {type="g8",p1=1593,p2="cdmg",re={g={{p3=5,index=1},{r1=12920,index=2}}},serverreward={gjwf_p3=5,gjwf_r1=12920}},   --
        {type="g8",p1=163,p2="as",re={g={{p4=5,index=1},{r1=12940,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=12940}},   --
        {type="g7",p1=60,re={g={{p4=5,index=1},{r1=12960,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=12960}},   --
        {type="g5",p1=35,re={g={{p4=5,index=1},{r1=13000,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=13000}},   --
        {type="g6",p1=35,re={g={{p4=5,index=1},{r1=13020,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=13020}},   --
        {type="g8",p1=3060,p2="atk",re={g={{p3=5,index=1},{r1=13040,index=2}}},serverreward={gjwf_p3=5,gjwf_r1=13040}},   --
        {type="g8",p1=2695,p2="hp",re={g={{p4=5,index=1},{r1=13060,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=13060}},   --
        {type="g8",p1=3603,p2="hpr",re={g={{p4=5,index=1},{r1=13080,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=13080}},   --
        {type="g7",p1=80,re={g={{p4=5,index=1},{r1=13100,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=13100}},   --
        {type="g5",p1=35,re={g={{p4=5,index=1},{r1=13160,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=13160}},   --
        {type="g6",p1=35,re={g={{p3=5,index=1},{r1=13180,index=2}}},serverreward={gjwf_p3=5,gjwf_r1=13180}},   --
        {type="g7",p1=100,re={g={{p4=5,index=1},{r1=13200,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=13200}},   --
        {type="g8",p1=680,p2="crt",re={g={{p4=5,index=1},{r1=13220,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=13220}},   --
        {type="g8",p1=1647,p2="cdmg",re={g={{p4=5,index=1},{r1=13240,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=13240}},   --
        {type="g8",p1=169,p2="as",re={g={{p4=5,index=1},{r1=13260,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=13260}},   --
        {type="g1",p1=260,re={g={{p3=5,index=1},{r1=13280,index=2}}},serverreward={gjwf_p3=5,gjwf_r1=13280}},   --
        {type="g7",p1=20,re={g={{p4=5,index=1},{r1=13300,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=13300}},   --
        {type="g8",p1=3095,p2="atk",re={g={{p4=5,index=1},{r1=13320,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=13320}},   --
        {type="g8",p1=2726,p2="hp",re={g={{p4=5,index=1},{r1=13340,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=13340}},   --
        {type="g8",p1=3644,p2="hpr",re={g={{p4=5,index=1},{r1=13360,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=13360}},   --
        {type="g7",p1=40,re={g={{p3=5,index=1},{r1=13380,index=2}}},serverreward={gjwf_p3=5,gjwf_r1=13380}},   --
        {type="g5",p1=35,re={g={{p4=5,index=1},{r1=13420,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=13420}},   --
        {type="g6",p1=35,re={g={{p4=5,index=1},{r1=13440,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=13440}},   --
        {type="g1",p1=130,re={g={{p4=5,index=1},{r1=13460,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=13460}},   --
        {type="g8",p1=665,p2="crt",re={g={{p4=5,index=1},{r1=13500,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=13500}},   --
        {type="g8",p1=1629,p2="cdmg",re={g={{p3=5,index=1},{r1=13520,index=2}}},serverreward={gjwf_p3=5,gjwf_r1=13520}},   --
        {type="g8",p1=167,p2="as",re={g={{p4=5,index=1},{r1=13540,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=13540}},   --
        {type="g7",p1=60,re={g={{p4=5,index=1},{r1=13560,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=13560}},   --
        {type="g5",p1=35,re={g={{p4=5,index=1},{r1=13600,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=13600}},   --
        {type="g6",p1=35,re={g={{p4=5,index=1},{r1=13620,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=13620}},   --
        {type="g8",p1=3129,p2="atk",re={g={{p3=5,index=1},{r1=13640,index=2}}},serverreward={gjwf_p3=5,gjwf_r1=13640}},   --
        {type="g8",p1=2756,p2="hp",re={g={{p4=5,index=1},{r1=13660,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=13660}},   --
        {type="g8",p1=3684,p2="hpr",re={g={{p4=5,index=1},{r1=13680,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=13680}},   --
        {type="g7",p1=80,re={g={{p4=5,index=1},{r1=13700,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=13700}},   --
        {type="g5",p1=35,re={g={{p4=5,index=1},{r1=13760,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=13760}},   --
        {type="g6",p1=35,re={g={{p3=5,index=1},{r1=13780,index=2}}},serverreward={gjwf_p3=5,gjwf_r1=13780}},   --
        {type="g7",p1=100,re={g={{p4=5,index=1},{r1=13800,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=13800}},   --
        {type="g8",p1=710,p2="crt",re={g={{p4=5,index=1},{r1=13820,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=13820}},   --
        {type="g8",p1=1683,p2="cdmg",re={g={{p4=5,index=1},{r1=13840,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=13840}},   --
        {type="g8",p1=173,p2="as",re={g={{p4=5,index=1},{r1=13860,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=13860}},   --
        {type="g1",p1=270,re={g={{p3=5,index=1},{r1=13880,index=2}}},serverreward={gjwf_p3=5,gjwf_r1=13880}},   --
        {type="g7",p1=20,re={g={{p4=5,index=1},{r1=13900,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=13900}},   --
        {type="g8",p1=3163,p2="atk",re={g={{p4=5,index=1},{r1=13920,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=13920}},   --
        {type="g8",p1=2786,p2="hp",re={g={{p4=5,index=1},{r1=13940,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=13940}},   --
        {type="g8",p1=3724,p2="hpr",re={g={{p4=5,index=1},{r1=13960,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=13960}},   --
        {type="g7",p1=40,re={g={{p3=5,index=1},{r1=13980,index=2}}},serverreward={gjwf_p3=5,gjwf_r1=13980}},   --
        {type="g5",p1=35,re={g={{p4=5,index=1},{r1=14020,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=14020}},   --
        {type="g6",p1=35,re={g={{p4=5,index=1},{r1=14040,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=14040}},   --
        {type="g1",p1=135,re={g={{p4=5,index=1},{r1=14060,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=14060}},   --
        {type="g8",p1=695,p2="crt",re={g={{p4=5,index=1},{r1=14100,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=14100}},   --
        {type="g8",p1=1665,p2="cdmg",re={g={{p3=5,index=1},{r1=14120,index=2}}},serverreward={gjwf_p3=5,gjwf_r1=14120}},   --
        {type="g8",p1=171,p2="as",re={g={{p4=5,index=1},{r1=14140,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=14140}},   --
        {type="g7",p1=60,re={g={{p4=5,index=1},{r1=14160,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=14160}},   --
        {type="g5",p1=35,re={g={{p4=5,index=1},{r1=14200,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=14200}},   --
        {type="g6",p1=35,re={g={{p4=5,index=1},{r1=14220,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=14220}},   --
        {type="g8",p1=3197,p2="atk",re={g={{p3=5,index=1},{r1=14240,index=2}}},serverreward={gjwf_p3=5,gjwf_r1=14240}},   --
        {type="g8",p1=2815,p2="hp",re={g={{p4=5,index=1},{r1=14260,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=14260}},   --
        {type="g8",p1=3763,p2="hpr",re={g={{p4=5,index=1},{r1=14280,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=14280}},   --
        {type="g7",p1=80,re={g={{p4=5,index=1},{r1=14300,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=14300}},   --
        {type="g5",p1=35,re={g={{p4=5,index=1},{r1=14360,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=14360}},   --
        {type="g6",p1=35,re={g={{p3=5,index=1},{r1=14380,index=2}}},serverreward={gjwf_p3=5,gjwf_r1=14380}},   --
        {type="g7",p1=100,re={g={{p4=5,index=1},{r1=14400,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=14400}},   --
        {type="g8",p1=740,p2="crt",re={g={{p4=5,index=1},{r1=14420,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=14420}},   --
        {type="g8",p1=1718,p2="cdmg",re={g={{p4=5,index=1},{r1=14440,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=14440}},   --
        {type="g8",p1=176,p2="as",re={g={{p4=5,index=1},{r1=14460,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=14460}},   --
        {type="g1",p1=280,re={g={{p3=5,index=1},{r1=14480,index=2}}},serverreward={gjwf_p3=5,gjwf_r1=14480}},   --
        {type="g7",p1=20,re={g={{p4=5,index=1},{r1=14500,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=14500}},   --
        {type="g8",p1=3230,p2="atk",re={g={{p4=5,index=1},{r1=14520,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=14520}},   --
        {type="g8",p1=2845,p2="hp",re={g={{p4=5,index=1},{r1=14540,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=14540}},   --
        {type="g8",p1=3802,p2="hpr",re={g={{p4=5,index=1},{r1=14560,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=14560}},   --
        {type="g7",p1=40,re={g={{p3=5,index=1},{r1=14580,index=2}}},serverreward={gjwf_p3=5,gjwf_r1=14580}},   --
        {type="g5",p1=35,re={g={{p4=5,index=1},{r1=14620,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=14620}},   --
        {type="g6",p1=35,re={g={{p4=5,index=1},{r1=14640,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=14640}},   --
        {type="g1",p1=140,re={g={{p4=5,index=1},{r1=14660,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=14660}},   --
        {type="g8",p1=725,p2="crt",re={g={{p4=5,index=1},{r1=14700,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=14700}},   --
        {type="g8",p1=1701,p2="cdmg",re={g={{p3=5,index=1},{r1=14720,index=2}}},serverreward={gjwf_p3=5,gjwf_r1=14720}},   --
        {type="g8",p1=175,p2="as",re={g={{p4=5,index=1},{r1=14740,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=14740}},   --
        {type="g7",p1=60,re={g={{p4=5,index=1},{r1=14760,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=14760}},   --
        {type="g5",p1=35,re={g={{p4=5,index=1},{r1=14800,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=14800}},   --
        {type="g6",p1=35,re={g={{p4=5,index=1},{r1=14820,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=14820}},   --
        {type="g8",p1=3263,p2="atk",re={g={{p3=5,index=1},{r1=14840,index=2}}},serverreward={gjwf_p3=5,gjwf_r1=14840}},   --
        {type="g8",p1=2874,p2="hp",re={g={{p4=5,index=1},{r1=14860,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=14860}},   --
        {type="g8",p1=3841,p2="hpr",re={g={{p4=5,index=1},{r1=14880,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=14880}},   --
        {type="g7",p1=80,re={g={{p4=5,index=1},{r1=14900,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=14900}},   --
        {type="g5",p1=35,re={g={{p4=5,index=1},{r1=14960,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=14960}},   --
        {type="g6",p1=35,re={g={{p3=5,index=1},{r1=14980,index=2}}},serverreward={gjwf_p3=5,gjwf_r1=14980}},   --
        {type="g7",p1=100,re={g={{p4=5,index=1},{r1=15000,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=15000}},   --
        {type="g8",p1=770,p2="crt",re={g={{p4=5,index=1},{r1=15020,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=15020}},   --
        {type="g8",p1=1752,p2="cdmg",re={g={{p4=5,index=1},{r1=15040,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=15040}},   --
        {type="g8",p1=180,p2="as",re={g={{p4=5,index=1},{r1=15060,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=15060}},   --
        {type="g1",p1=290,re={g={{p3=5,index=1},{r1=15080,index=2}}},serverreward={gjwf_p3=5,gjwf_r1=15080}},   --
        {type="g7",p1=20,re={g={{p4=5,index=1},{r1=15100,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=15100}},   --
        {type="g8",p1=3296,p2="atk",re={g={{p4=5,index=1},{r1=15120,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=15120}},   --
        {type="g8",p1=2903,p2="hp",re={g={{p4=5,index=1},{r1=15140,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=15140}},   --
        {type="g8",p1=3879,p2="hpr",re={g={{p4=5,index=1},{r1=15160,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=15160}},   --
        {type="g7",p1=40,re={g={{p3=5,index=1},{r1=15180,index=2}}},serverreward={gjwf_p3=5,gjwf_r1=15180}},   --
        {type="g5",p1=35,re={g={{p4=5,index=1},{r1=15220,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=15220}},   --
        {type="g6",p1=35,re={g={{p4=5,index=1},{r1=15240,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=15240}},   --
        {type="g1",p1=145,re={g={{p4=5,index=1},{r1=15260,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=15260}},   --
        {type="g8",p1=755,p2="crt",re={g={{p4=5,index=1},{r1=15300,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=15300}},   --
        {type="g8",p1=1735,p2="cdmg",re={g={{p3=5,index=1},{r1=15320,index=2}}},serverreward={gjwf_p3=5,gjwf_r1=15320}},   --
        {type="g8",p1=178,p2="as",re={g={{p4=5,index=1},{r1=15340,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=15340}},   --
        {type="g7",p1=60,re={g={{p4=5,index=1},{r1=15360,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=15360}},   --
        {type="g5",p1=35,re={g={{p4=5,index=1},{r1=15400,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=15400}},   --
        {type="g6",p1=35,re={g={{p4=5,index=1},{r1=15420,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=15420}},   --
        {type="g8",p1=3328,p2="atk",re={g={{p3=5,index=1},{r1=15440,index=2}}},serverreward={gjwf_p3=5,gjwf_r1=15440}},   --
        {type="g8",p1=2931,p2="hp",re={g={{p4=5,index=1},{r1=15460,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=15460}},   --
        {type="g8",p1=3917,p2="hpr",re={g={{p4=5,index=1},{r1=15480,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=15480}},   --
        {type="g7",p1=80,re={g={{p4=5,index=1},{r1=15500,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=15500}},   --
        {type="g5",p1=35,re={g={{p4=5,index=1},{r1=15560,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=15560}},   --
        {type="g6",p1=35,re={g={{p3=5,index=1},{r1=15580,index=2}}},serverreward={gjwf_p3=5,gjwf_r1=15580}},   --
        {type="g7",p1=100,re={g={{p4=5,index=1},{r1=15600,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=15600}},   --
        {type="g8",p1=770,p2="crt",re={g={{p4=5,index=1},{r1=15620,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=15620}},   --
        {type="g8",p1=1752,p2="cdmg",re={g={{p4=5,index=1},{r1=15640,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=15640}},   --
        {type="g8",p1=183,p2="as",re={g={{p4=5,index=1},{r1=15660,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=15660}},   --
        {type="g1",p1=300,re={g={{p3=5,index=1},{r1=15680,index=2}}},serverreward={gjwf_p3=5,gjwf_r1=15680}},   --
        {type="g7",p1=20,re={g={{p4=5,index=1},{r1=15700,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=15700}},   --
        {type="g8",p1=3360,p2="atk",re={g={{p4=5,index=1},{r1=15720,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=15720}},   --
        {type="g8",p1=2959,p2="hp",re={g={{p4=5,index=1},{r1=15740,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=15740}},   --
        {type="g8",p1=3955,p2="hpr",re={g={{p4=5,index=1},{r1=15760,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=15760}},   --
        {type="g7",p1=40,re={g={{p3=5,index=1},{r1=15780,index=2}}},serverreward={gjwf_p3=5,gjwf_r1=15780}},   --
        {type="g5",p1=35,re={g={{p4=5,index=1},{r1=15820,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=15820}},   --
        {type="g6",p1=35,re={g={{p4=5,index=1},{r1=15840,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=15840}},   --
        {type="g1",p1=150,re={g={{p4=5,index=1},{r1=15860,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=15860}},   --
        {type="g8",p1=785,p2="crt",re={g={{p4=5,index=1},{r1=15900,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=15900}},   --
        {type="g8",p1=1769,p2="cdmg",re={g={{p3=5,index=1},{r1=15920,index=2}}},serverreward={gjwf_p3=5,gjwf_r1=15920}},   --
        {type="g8",p1=182,p2="as",re={g={{p4=5,index=1},{r1=15940,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=15940}},   --
        {type="g7",p1=60,re={g={{p4=5,index=1},{r1=15960,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=15960}},   --
        {type="g5",p1=35,re={g={{p4=5,index=1},{r1=16000,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=16000}},   --
        {type="g6",p1=35,re={g={{p4=5,index=1},{r1=16020,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=16020}},   --
        {type="g8",p1=3392,p2="atk",re={g={{p3=5,index=1},{r1=16040,index=2}}},serverreward={gjwf_p3=5,gjwf_r1=16040}},   --
        {type="g8",p1=2987,p2="hp",re={g={{p4=5,index=1},{r1=16060,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=16060}},   --
        {type="g8",p1=3992,p2="hpr",re={g={{p4=5,index=1},{r1=16080,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=16080}},   --
        {type="g7",p1=80,re={g={{p4=5,index=1},{r1=16100,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=16100}},   --
        {type="g5",p1=35,re={g={{p4=5,index=1},{r1=16160,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=16160}},   --
        {type="g6",p1=35,re={g={{p3=5,index=1},{r1=16180,index=2}}},serverreward={gjwf_p3=5,gjwf_r1=16180}},   --
        {type="g7",p1=100,re={g={{p4=5,index=1},{r1=16200,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=16200}},   --
        {type="g8",p1=800,p2="crt",re={g={{p4=5,index=1},{r1=16220,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=16220}},   --
        {type="g8",p1=1785,p2="cdmg",re={g={{p4=5,index=1},{r1=16240,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=16240}},   --
        {type="g8",p1=183,p2="as",re={g={{p4=5,index=1},{r1=16260,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=16260}},   --
        {type="g1",p1=310,re={g={{p3=5,index=1},{r1=16280,index=2}}},serverreward={gjwf_p3=5,gjwf_r1=16280}},   --
        {type="g7",p1=20,re={g={{p4=5,index=1},{r1=16300,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=16300}},   --
        {type="g8",p1=3423,p2="atk",re={g={{p4=5,index=1},{r1=16320,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=16320}},   --
        {type="g8",p1=3015,p2="hp",re={g={{p4=5,index=1},{r1=16340,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=16340}},   --
        {type="g8",p1=4029,p2="hpr",re={g={{p4=5,index=1},{r1=16360,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=16360}},   --
        {type="g7",p1=40,re={g={{p3=5,index=1},{r1=16380,index=2}}},serverreward={gjwf_p3=5,gjwf_r1=16380}},   --
        {type="g5",p1=35,re={g={{p4=5,index=1},{r1=16420,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=16420}},   --
        {type="g6",p1=35,re={g={{p4=5,index=1},{r1=16440,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=16440}},   --
        {type="g1",p1=155,re={g={{p4=5,index=1},{r1=16460,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=16460}},   --
        {type="g8",p1=815,p2="crt",re={g={{p4=5,index=1},{r1=16500,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=16500}},   --
        {type="g8",p1=1802,p2="cdmg",re={g={{p3=5,index=1},{r1=16520,index=2}}},serverreward={gjwf_p3=5,gjwf_r1=16520}},   --
        {type="g8",p1=185,p2="as",re={g={{p4=5,index=1},{r1=16540,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=16540}},   --
        {type="g7",p1=60,re={g={{p4=5,index=1},{r1=16560,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=16560}},   --
        {type="g5",p1=35,re={g={{p4=5,index=1},{r1=16600,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=16600}},   --
        {type="g6",p1=35,re={g={{p4=5,index=1},{r1=16620,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=16620}},   --
        {type="g8",p1=3454,p2="atk",re={g={{p3=5,index=1},{r1=16640,index=2}}},serverreward={gjwf_p3=5,gjwf_r1=16640}},   --
        {type="g8",p1=3042,p2="hp",re={g={{p4=5,index=1},{r1=16660,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=16660}},   --
        {type="g8",p1=4066,p2="hpr",re={g={{p4=5,index=1},{r1=16680,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=16680}},   --
        {type="g7",p1=80,re={g={{p4=5,index=1},{r1=16700,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=16700}},   --
        {type="g5",p1=35,re={g={{p4=5,index=1},{r1=16760,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=16760}},   --
        {type="g6",p1=35,re={g={{p3=5,index=1},{r1=16780,index=2}}},serverreward={gjwf_p3=5,gjwf_r1=16780}},   --
        {type="g7",p1=100,re={g={{p4=5,index=1},{r1=16800,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=16800}},   --
        {type="g8",p1=830,p2="crt",re={g={{p4=5,index=1},{r1=16820,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=16820}},   --
        {type="g8",p1=1818,p2="cdmg",re={g={{p4=5,index=1},{r1=16840,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=16840}},   --
        {type="g8",p1=187,p2="as",re={g={{p4=5,index=1},{r1=16860,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=16860}},   --
        {type="g1",p1=310,re={g={{p3=5,index=1},{r1=16880,index=2}}},serverreward={gjwf_p3=5,gjwf_r1=16880}},   --
        {type="g7",p1=20,re={g={{p4=5,index=1},{r1=16900,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=16900}},   --
        {type="g8",p1=3423,p2="atk",re={g={{p4=5,index=1},{r1=16920,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=16920}},   --
        {type="g8",p1=3069,p2="hp",re={g={{p4=5,index=1},{r1=16940,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=16940}},   --
        {type="g8",p1=4102,p2="hpr",re={g={{p4=5,index=1},{r1=16960,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=16960}},   --
        {type="g7",p1=40,re={g={{p3=5,index=1},{r1=16980,index=2}}},serverreward={gjwf_p3=5,gjwf_r1=16980}},   --
        {type="g5",p1=35,re={g={{p4=5,index=1},{r1=17020,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=17020}},   --
        {type="g6",p1=35,re={g={{p4=5,index=1},{r1=17040,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=17040}},   --
        {type="g1",p1=160,re={g={{p4=5,index=1},{r1=17060,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=17060}},   --
        {type="g8",p1=845,p2="crt",re={g={{p4=5,index=1},{r1=17100,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=17100}},   --
        {type="g8",p1=1835,p2="cdmg",re={g={{p3=5,index=1},{r1=17120,index=2}}},serverreward={gjwf_p3=5,gjwf_r1=17120}},   --
        {type="g8",p1=189,p2="as",re={g={{p4=5,index=1},{r1=17140,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=17140}},   --
        {type="g7",p1=60,re={g={{p4=5,index=1},{r1=17160,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=17160}},   --
        {type="g5",p1=35,re={g={{p4=5,index=1},{r1=17200,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=17200}},   --
        {type="g6",p1=35,re={g={{p4=5,index=1},{r1=17220,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=17220}},   --
        {type="g8",p1=3516,p2="atk",re={g={{p3=5,index=1},{r1=17240,index=2}}},serverreward={gjwf_p3=5,gjwf_r1=17240}},   --
        {type="g8",p1=3096,p2="hp",re={g={{p4=5,index=1},{r1=17260,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=17260}},   --
        {type="g8",p1=4138,p2="hpr",re={g={{p4=5,index=1},{r1=17280,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=17280}},   --
        {type="g7",p1=80,re={g={{p4=5,index=1},{r1=17300,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=17300}},   --
        {type="g5",p1=35,re={g={{p4=5,index=1},{r1=17360,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=17360}},   --
        {type="g6",p1=35,re={g={{p3=5,index=1},{r1=17380,index=2}}},serverreward={gjwf_p3=5,gjwf_r1=17380}},   --
        {type="g7",p1=100,re={g={{p4=5,index=1},{r1=17400,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=17400}},   --
        {type="g8",p1=860,p2="crt",re={g={{p4=5,index=1},{r1=17420,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=17420}},   --
        {type="g8",p1=1851,p2="cdmg",re={g={{p4=5,index=1},{r1=17440,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=17440}},   --
        {type="g8",p1=190,p2="as",re={g={{p4=5,index=1},{r1=17460,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=17460}},   --
        {type="g1",p1=320,re={g={{p3=5,index=1},{r1=17480,index=2}}},serverreward={gjwf_p3=5,gjwf_r1=17480}},   --
        {type="g7",p1=20,re={g={{p4=5,index=1},{r1=17500,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=17500}},   --
        {type="g8",p1=3485,p2="atk",re={g={{p4=5,index=1},{r1=17520,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=17520}},   --
        {type="g8",p1=3069,p2="hp",re={g={{p4=5,index=1},{r1=17540,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=17540}},   --
        {type="g8",p1=4102,p2="hpr",re={g={{p4=5,index=1},{r1=17560,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=17560}},   --
        {type="g7",p1=40,re={g={{p3=5,index=1},{r1=17580,index=2}}},serverreward={gjwf_p3=5,gjwf_r1=17580}},   --
        {type="g5",p1=35,re={g={{p4=5,index=1},{r1=17620,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=17620}},   --
        {type="g6",p1=35,re={g={{p4=5,index=1},{r1=17640,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=17640}},   --
        {type="g1",p1=165,re={g={{p4=5,index=1},{r1=17660,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=17660}},   --
        {type="g8",p1=875,p2="crt",re={g={{p4=5,index=1},{r1=17700,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=17700}},   --
        {type="g8",p1=1867,p2="cdmg",re={g={{p3=5,index=1},{r1=17720,index=2}}},serverreward={gjwf_p3=5,gjwf_r1=17720}},   --
        {type="g8",p1=192,p2="as",re={g={{p4=5,index=1},{r1=17740,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=17740}},   --
        {type="g7",p1=60,re={g={{p4=5,index=1},{r1=17760,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=17760}},   --
        {type="g5",p1=35,re={g={{p4=5,index=1},{r1=17800,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=17800}},   --
        {type="g6",p1=35,re={g={{p4=5,index=1},{r1=17820,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=17820}},   --
        {type="g8",p1=3577,p2="atk",re={g={{p3=5,index=1},{r1=17840,index=2}}},serverreward={gjwf_p3=5,gjwf_r1=17840}},   --
        {type="g8",p1=3149,p2="hp",re={g={{p4=5,index=1},{r1=17860,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=17860}},   --
        {type="g8",p1=4209,p2="hpr",re={g={{p4=5,index=1},{r1=17880,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=17880}},   --
        {type="g7",p1=80,re={g={{p4=5,index=1},{r1=17900,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=17900}},   --
        {type="g5",p1=35,re={g={{p4=5,index=1},{r1=17960,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=17960}},   --
        {type="g6",p1=35,re={g={{p3=5,index=1},{r1=17980,index=2}}},serverreward={gjwf_p3=5,gjwf_r1=17980}},   --
        {type="g7",p1=100,re={g={{p4=5,index=1},{r1=18000,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=18000}},   --
        {type="g8",p1=890,p2="crt",re={g={{p4=5,index=1},{r1=18020,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=18020}},   --
        {type="g8",p1=1883,p2="cdmg",re={g={{p4=5,index=1},{r1=18040,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=18040}},   --
        {type="g8",p1=194,p2="as",re={g={{p4=5,index=1},{r1=18060,index=2}}},serverreward={gjwf_p4=5,gjwf_r1=18060}},   --
        {type="g1",p1=330,re={g={{p3=5,index=1},{r1=18080,index=2}}},serverreward={gjwf_p3=5,gjwf_r1=18080}},   --
    },
    
    --角色基础属性
    -- r : 属性类型
    -- initialValue : 初始属性
    -- levelUpper : 强化等级上限
    -- upgrade : 每级属性
    -- initiacost : 升级花费
    -- upcost : 升级花费
    roleproperties={
        {r="atk",initialValue=10,levelUpper=10000,upgrade=10,initiacost=10,upcost=1},   --    基础攻击
        {r="hp",initialValue=110,levelUpper=10000,upgrade=10,initiacost=7,upcost=0.7},   --    基础生命
        {r="hpr",initialValue=9,levelUpper=10000,upgrade=2,initiacost=2,upcost=0.2},   --    生命恢复 
        {r="crt",initialValue=0,levelUpper=1000,upgrade=0.001,initiacost=10,upcost=50},   --    暴击率
        {r="cdmg",initialValue=1.2,levelUpper=10000,upgrade=0.01,initiacost=10,upcost=1},   --    暴击伤害
        {r="as",initialValue=1,levelUpper=200,upgrade=0.01,initiacost=100,upcost=100},   --    攻击速度
        {r="dbl",initialValue=0,levelUpper=1000,upgrade=0.001,initiacost=1000,upcost=100},   --    两发
        {r="tpl",initialValue=0,levelUpper=1000,upgrade=0.001,initiacost=10000,upcost=100},   --    三发
    },
    
    --角色列表
    -- bulletID : 普通攻击id
    rolelist={
        role1={bulletID=1},   --    初始角色
        role2={bulletID=1},   --    角色2
        role3={bulletID=1},   --    角色3
    },
    
    --宠物列表
    -- id : id
    -- ra : 品质
    -- bulletID : 普通攻击id
    -- atkrate : 攻击倍率
    -- atkrateUP : 升级提升倍率
    -- as : 攻击速度
    -- sx : 加成属性
    -- iys : 拥有攻击力加成
    -- lvys : 拥有攻击力升级
    petslist={
        {id=3,ra=1,bulletID=12,atkrate=4.64,atkrateUP=0.93,as=0.53,sx="atk",iys=0.0562,lvys=0.01124},   --    宠物3
        {id=4,ra=1,bulletID=10,atkrate=5.4,atkrateUP=1.08,as=0.49,sx="atk",iys=0.0562,lvys=0.01124},   --    宠物4
        {id=5,ra=1,bulletID=11,atkrate=6.19,atkrateUP=1.24,as=0.46,sx="atk",iys=0.0562,lvys=0.01124},   --    宠物5
        {id=8,ra=2,bulletID=11,atkrate=22.84,atkrateUP=4.57,as=0.53,sx="atk",iys=0.2529,lvys=0.05058},   --    宠物8
        {id=9,ra=2,bulletID=12,atkrate=26.58,atkrateUP=5.32,as=0.49,sx="atk",iys=0.2529,lvys=0.05058},   --    宠物9
        {id=10,ra=2,bulletID=10,atkrate=30.47,atkrateUP=6.09,as=0.46,sx="atk",iys=0.2529,lvys=0.05058},   --    宠物10
        {id=13,ra=3,bulletID=10,atkrate=58.04,atkrateUP=11.61,as=0.53,sx="atk",iys=1.13807,lvys=0.22761},   --    宠物13
        {id=14,ra=3,bulletID=11,atkrate=67.54,atkrateUP=13.51,as=0.49,sx="atk",iys=1.13807,lvys=0.22761},   --    宠物14
        {id=15,ra=3,bulletID=12,atkrate=77.42,atkrateUP=15.48,as=0.46,sx="atk",iys=1.13807,lvys=0.22761},   --    宠物15
        {id=16,ra=4,bulletID=10,atkrate=85.81,atkrateUP=17.16,as=0.6,sx="atk",iys=5.12131,lvys=1.02426},   --    宠物16
        {id=18,ra=4,bulletID=12,atkrate=112.47,atkrateUP=22.49,as=0.53,sx="atk",iys=5.12131,lvys=1.02426},   --    宠物18
        {id=20,ra=4,bulletID=11,atkrate=150.04,atkrateUP=30.01,as=0.46,sx="atk",iys=5.12131,lvys=1.02426},   --    宠物20
        {id=22,ra=5,bulletID=10,atkrate=162.38,atkrateUP=32.48,as=0.57,sx="atk",iys=23.04588,lvys=4.60918},   --    宠物22
        {id=25,ra=5,bulletID=10,atkrate=250.66,atkrateUP=50.13,as=0.46,sx="atk",iys=23.04588,lvys=4.60918},   --    宠物25
        {id=27,ra=6,bulletID=12,atkrate=246.97,atkrateUP=49.39,as=0.57,sx="atk",iys=103.70648,lvys=20.7413},   --    宠物27
        {id=30,ra=6,bulletID=12,atkrate=381.25,atkrateUP=76.25,as=0.46,sx="atk",iys=103.70648,lvys=20.7413},   --    宠物30
        {id=32,ra=7,bulletID=11,atkrate=352.07,atkrateUP=70.41,as=0.57,sx="atk",iys=466.67916,lvys=93.33583},   --    宠物32
        {id=35,ra=7,bulletID=11,atkrate=543.48,atkrateUP=108.7,as=0.46,sx="atk",iys=466.67916,lvys=93.33583},   --    宠物35
    },
    
    --怪物数据
    -- id : 怪物id
    -- move : 移动速度
    -- range : 攻击距离
    -- atk : 基础攻击力
    -- hp : 基础生命值
    -- bulletID : 普通攻击id
    -- as : 攻击速度
    monsters={
        {id=1,move=2,range=4,atk=1,hp=1,bulletID=101,as=0.5},   --    敌人1
        {id=2,move=3,range=4,atk=1,hp=1,bulletID=101,as=0.5},   --    敌人2
        {id=3,move=4,range=4,atk=1,hp=1,bulletID=102,as=0.5},   --    敌人3
        {id=4,move=2,range=4,atk=1,hp=1,bulletID=101,as=0.3},   --    敌人4
        {id=5,move=2,range=4,atk=1,hp=1,bulletID=101,as=0.3},   --    敌人5
        {id=6,move=4,range=4,atk=1,hp=1,bulletID=104,as=1.5},   --    敌人6
    },
    
    --主线关卡最大数
    maxlevel=400,
    
    --主线关卡
    -- level : 关卡（格式：难度,章节,关卡数）
    -- monsterspool : 小怪随机池（格式：{{怪物1的id，攻击系数，生命}，{怪物2的id，攻击系数，生命}}。随机生成怪物（权重都为1））
    -- waves : 波次（攻击小怪的波次）
    -- refreshTime : 波次刷新间隔
    -- refreshNum : 刷新怪物数量（每次刷新小怪的数量）
    -- boss : 关底boss
    -- re : 奖励
    fuben0={
        {level="1,1,1",monsterspool={{1,1,5},{2,1,4},{3,1,10}},waves=4,refreshTime=2,refreshNum=5,boss={6,1,42},re={g={{r1=15,index=1}}},serverreward={gjwf_r1=15}},   --
        {level="1,1,2",monsterspool={{1,1,10},{2,1,8},{3,1,21}},waves=4,refreshTime=2,refreshNum=5,boss={6,2,83},re={g={{r1=16,index=1}}},serverreward={gjwf_r1=16}},   --
        {level="1,1,3",monsterspool={{1,1,21},{2,1,17},{3,1,42}},waves=4,refreshTime=2,refreshNum=5,boss={6,3,166},re={g={{r1=17,index=1}}},serverreward={gjwf_r1=17}},   --
        {level="1,1,4",monsterspool={{1,1,42},{2,1,33},{3,1,83}},waves=4,refreshTime=2,refreshNum=5,boss={6,5,333},re={g={{r1=18,index=1}}},serverreward={gjwf_r1=18}},   --
        {level="1,1,5",monsterspool={{1,2,83},{2,1,67},{3,1,166}},waves=4,refreshTime=2,refreshNum=5,boss={6,10,666},re={g={{r1=19,index=1}}},serverreward={gjwf_r1=19}},   --
        {level="1,1,6",monsterspool={{1,2,166},{2,1,133},{3,1,333}},waves=4,refreshTime=2,refreshNum=5,boss={6,14,1331},re={g={{r1=20,index=1}}},serverreward={gjwf_r1=20}},   --
        {level="1,1,7",monsterspool={{1,5,333},{2,3,266},{3,2,666}},waves=4,refreshTime=2,refreshNum=5,boss={6,30,2662},re={g={{r1=21,index=1}}},serverreward={gjwf_r1=21}},   --
        {level="1,1,8",monsterspool={{1,9,666},{2,5,532},{3,3,1331}},waves=4,refreshTime=2,refreshNum=5,boss={6,58,5325},re={g={{r1=22,index=1}}},serverreward={gjwf_r1=22}},   --
        {level="1,1,9",monsterspool={{1,15,1331},{2,8,1065},{3,5,2662}},waves=4,refreshTime=2,refreshNum=5,boss={6,100,10650},re={g={{r1=23,index=1}}},serverreward={gjwf_r1=23}},   --
        {level="1,1,10",monsterspool={{1,26,2662},{2,13,2130},{3,9,5325}},waves=4,refreshTime=2,refreshNum=5,boss={6,180,21299},re={g={{r1=24,index=1}}},serverreward={gjwf_r1=24}},   --
        {level="1,2,1",monsterspool={{1,42,5325},{2,21,4260},{3,15,10650}},waves=4,refreshTime=2,refreshNum=5,boss={6,290,42598},re={g={{r1=25,index=1}}},serverreward={gjwf_r1=25}},   --
        {level="1,2,2",monsterspool={{1,63,10650},{2,32,8520},{3,22,21299}},waves=4,refreshTime=2,refreshNum=5,boss={6,440,85197},re={g={{r1=26,index=1}}},serverreward={gjwf_r1=26}},   --
        {level="1,2,3",monsterspool={{1,95,21299},{2,48,17039},{3,33,42598}},waves=4,refreshTime=2,refreshNum=5,boss={6,660,170394},re={g={{r1=27,index=1}}},serverreward={gjwf_r1=27}},   --
        {level="1,2,4",monsterspool={{1,136,42598},{2,68,34079},{3,48,85197}},waves=4,refreshTime=2,refreshNum=5,boss={6,950,340787},re={g={{r1=28,index=1}}},serverreward={gjwf_r1=28}},   --
        {level="1,2,5",monsterspool={{1,186,85197},{2,93,68157},{3,65,170394}},waves=4,refreshTime=2,refreshNum=5,boss={6,1300,681574},re={g={{r1=28,index=1}}},serverreward={gjwf_r1=28}},   --
        {level="1,2,6",monsterspool={{1,272,170394},{2,136,136315},{3,95,340787}},waves=4,refreshTime=2,refreshNum=5,boss={6,1900,1363149},re={g={{r1=27,index=1}}},serverreward={gjwf_r1=27}},   --
        {level="1,2,7",monsterspool={{1,358,340787},{2,179,272630},{3,125,681574}},waves=4,refreshTime=2,refreshNum=5,boss={6,2500,2726298},re={g={{r1=29,index=1}}},serverreward={gjwf_r1=29}},   --
        {level="1,2,8",monsterspool={{1,486,681574},{2,243,545260},{3,170,1363149}},waves=4,refreshTime=2,refreshNum=5,boss={6,3400,5452595},re={g={{r1=31,index=1}}},serverreward={gjwf_r1=31}},   --
        {level="1,2,9",monsterspool={{1,629,1363149},{2,315,1090519},{3,220,2726298}},waves=4,refreshTime=2,refreshNum=5,boss={6,4400,10905190},re={g={{r1=32,index=1}}},serverreward={gjwf_r1=32}},   --
        {level="1,2,10",monsterspool={{1,815,2726298},{2,408,2181038},{3,285,5452595}},waves=4,refreshTime=2,refreshNum=5,boss={6,5700,21810381},re={g={{r1=34,index=1}}},serverreward={gjwf_r1=34}},   --
        {level="1,3,1",monsterspool={{1,843,5452595},{2,422,4362076},{3,295,10905190}},waves=4,refreshTime=2,refreshNum=5,boss={6,5900,43620762},re={g={{r1=39,index=1}}},serverreward={gjwf_r1=39}},   --
        {level="1,3,2",monsterspool={{1,858,6100000},{2,429,4880000},{3,300,12200000}},waves=4,refreshTime=2,refreshNum=5,boss={6,6000,48800000},re={g={{r1=45,index=1}}},serverreward={gjwf_r1=45}},   --
        {level="1,3,3",monsterspool={{1,886,6900000},{2,443,5520000},{3,310,13800000}},waves=4,refreshTime=2,refreshNum=5,boss={6,6200,55200000},re={g={{r1=50,index=1}}},serverreward={gjwf_r1=50}},   --
        {level="1,3,4",monsterspool={{1,915,7700000},{2,458,6160000},{3,320,15400000}},waves=4,refreshTime=2,refreshNum=5,boss={6,6400,61600000},re={g={{r1=56,index=1}}},serverreward={gjwf_r1=56}},   --
        {level="1,3,5",monsterspool={{1,943,8500000},{2,472,6800000},{3,330,17000000}},waves=4,refreshTime=2,refreshNum=5,boss={6,6600,68000000},re={g={{r1=61,index=1}}},serverreward={gjwf_r1=61}},   --
        {level="1,3,6",monsterspool={{1,972,9200000},{2,486,7360000},{3,340,18400000}},waves=4,refreshTime=2,refreshNum=5,boss={6,6800,73600000},re={g={{r1=67,index=1}}},serverreward={gjwf_r1=67}},   --
        {level="1,3,7",monsterspool={{1,1000,10000000},{2,500,8000000},{3,350,20000000}},waves=4,refreshTime=2,refreshNum=5,boss={6,7000,80000000},re={g={{r1=72,index=1}}},serverreward={gjwf_r1=72}},   --
        {level="1,3,8",monsterspool={{1,1015,11000000},{2,508,8800000},{3,355,22000000}},waves=4,refreshTime=2,refreshNum=5,boss={6,7100,88000000},re={g={{r1=78,index=1}}},serverreward={gjwf_r1=78}},   --
        {level="1,3,9",monsterspool={{1,1043,12000000},{2,522,9600000},{3,365,24000000}},waves=4,refreshTime=2,refreshNum=5,boss={6,7300,96000000},re={g={{r1=83,index=1}}},serverreward={gjwf_r1=83}},   --
        {level="1,3,10",monsterspool={{1,1072,12000000},{2,536,9600000},{3,375,24000000}},waves=4,refreshTime=2,refreshNum=5,boss={6,7500,96000000},re={g={{r1=89,index=1}}},serverreward={gjwf_r1=89}},   --
        {level="1,4,1",monsterspool={{1,1100,13000000},{2,550,10400000},{3,385,26000000}},waves=4,refreshTime=2,refreshNum=5,boss={6,7700,104000000},re={g={{r1=94,index=1}}},serverreward={gjwf_r1=94}},   --
        {level="1,4,2",monsterspool={{1,1129,14000000},{2,565,11200000},{3,395,28000000}},waves=4,refreshTime=2,refreshNum=5,boss={6,7900,112000000},re={g={{r1=100,index=1}}},serverreward={gjwf_r1=100}},   --
        {level="1,4,3",monsterspool={{1,1143,42000000},{2,572,33600000},{3,400,84000000}},waves=4,refreshTime=2,refreshNum=5,boss={6,8000,336000000},re={g={{r1=105,index=1}}},serverreward={gjwf_r1=105}},   --
        {level="1,4,4",monsterspool={{1,1172,44000000},{2,586,35200000},{3,410,88000000}},waves=4,refreshTime=2,refreshNum=5,boss={6,8200,352000000},re={g={{r1=111,index=1}}},serverreward={gjwf_r1=111}},   --
        {level="1,4,5",monsterspool={{1,1200,46000000},{2,600,36800000},{3,420,92000000}},waves=4,refreshTime=2,refreshNum=5,boss={6,8400,368000000},re={g={{r1=116,index=1}}},serverreward={gjwf_r1=116}},   --
        {level="1,4,6",monsterspool={{1,1400,280000000},{2,700,224000000},{3,490,560000000}},waves=4,refreshTime=2,refreshNum=5,boss={6,9800,2240000000},re={g={{r1=124,index=1}}},serverreward={gjwf_r1=124}},   --
        {level="1,4,7",monsterspool={{1,1572,520000000},{2,786,416000000},{3,550,1040000000}},waves=4,refreshTime=2,refreshNum=5,boss={6,11000,4160000000},re={g={{r1=133,index=1}}},serverreward={gjwf_r1=133}},   --
        {level="1,4,8",monsterspool={{1,1858,760000000},{2,929,608000000},{3,650,1520000000}},waves=4,refreshTime=2,refreshNum=5,boss={6,13000,6080000000},re={g={{r1=141,index=1}}},serverreward={gjwf_r1=141}},   --
        {level="1,4,9",monsterspool={{1,2000,990000000},{2,1000,792000000},{3,700,1980000000}},waves=4,refreshTime=2,refreshNum=5,boss={6,14000,7920000000},re={g={{r1=149,index=1}}},serverreward={gjwf_r1=149}},   --
        {level="1,4,10",monsterspool={{1,2143,1200000000},{2,1072,960000000},{3,750,2400000000}},waves=4,refreshTime=2,refreshNum=5,boss={6,15000,9600000000},re={g={{r1=157,index=1}}},serverreward={gjwf_r1=157}},   --
        {level="1,5,1",monsterspool={{1,2429,1500000000},{2,1215,1200000000},{3,850,3000000000}},waves=4,refreshTime=2,refreshNum=5,boss={6,17000,12000000000},re={g={{r1=166,index=1}}},serverreward={gjwf_r1=166}},   --
        {level="1,5,2",monsterspool={{1,2572,1700000000},{2,1286,1360000000},{3,900,3400000000}},waves=4,refreshTime=2,refreshNum=5,boss={6,18000,13600000000},re={g={{r1=174,index=1}}},serverreward={gjwf_r1=174}},   --
        {level="1,5,3",monsterspool={{1,2858,1900000000},{2,1429,1520000000},{3,1000,3800000000}},waves=4,refreshTime=2,refreshNum=5,boss={6,20000,15200000000},re={g={{r1=182,index=1}}},serverreward={gjwf_r1=182}},   --
        {level="1,5,4",monsterspool={{1,3000,2200000000},{2,1500,1760000000},{3,1050,4400000000}},waves=4,refreshTime=2,refreshNum=5,boss={6,21000,17600000000},re={g={{r1=190,index=1}}},serverreward={gjwf_r1=190}},   --
        {level="1,5,5",monsterspool={{1,3143,2400000000},{2,1572,1920000000},{3,1100,4800000000}},waves=4,refreshTime=2,refreshNum=5,boss={6,22000,19200000000},re={g={{r1=199,index=1}}},serverreward={gjwf_r1=199}},   --
        {level="1,5,6",monsterspool={{1,3429,2700000000},{2,1715,2160000000},{3,1200,5400000000}},waves=4,refreshTime=2,refreshNum=5,boss={6,24000,21600000000},re={g={{r1=207,index=1}}},serverreward={gjwf_r1=207}},   --
        {level="1,5,7",monsterspool={{1,3572,2900000000},{2,1786,2320000000},{3,1250,5800000000}},waves=4,refreshTime=2,refreshNum=5,boss={6,25000,23200000000},re={g={{r1=215,index=1}}},serverreward={gjwf_r1=215}},   --
        {level="1,5,8",monsterspool={{1,3858,3100000000},{2,1929,2480000000},{3,1350,6200000000}},waves=4,refreshTime=2,refreshNum=5,boss={6,27000,24800000000},re={g={{r1=223,index=1}}},serverreward={gjwf_r1=223}},   --
        {level="1,5,9",monsterspool={{1,4000,3400000000},{2,2000,2720000000},{3,1400,6800000000}},waves=4,refreshTime=2,refreshNum=5,boss={6,28000,27200000000},re={g={{r1=232,index=1}}},serverreward={gjwf_r1=232}},   --
        {level="1,5,10",monsterspool={{1,4143,3600000000},{2,2072,2880000000},{3,1450,7200000000}},waves=4,refreshTime=2,refreshNum=5,boss={6,29000,28800000000},re={g={{r1=240,index=1}}},serverreward={gjwf_r1=240}},   --
        {level="1,6,1",monsterspool={{1,4286,3900000000},{2,2143,3120000000},{3,1500,7800000000}},waves=4,refreshTime=2,refreshNum=5,boss={6,30000,31200000000},re={g={{r1=251,index=1}}},serverreward={gjwf_r1=251}},   --
        {level="1,6,2",monsterspool={{1,4286,4200000000},{2,2143,3360000000},{3,1500,8400000000}},waves=4,refreshTime=2,refreshNum=5,boss={6,30000,33600000000},re={g={{r1=262,index=1}}},serverreward={gjwf_r1=262}},   --
        {level="1,6,3",monsterspool={{1,4429,4500000000},{2,2215,3600000000},{3,1550,9000000000}},waves=4,refreshTime=2,refreshNum=5,boss={6,31000,36000000000},re={g={{r1=273,index=1}}},serverreward={gjwf_r1=273}},   --
        {level="1,6,4",monsterspool={{1,4429,4700000000},{2,2215,3760000000},{3,1550,9400000000}},waves=4,refreshTime=2,refreshNum=5,boss={6,31000,37600000000},re={g={{r1=284,index=1}}},serverreward={gjwf_r1=284}},   --
        {level="1,6,5",monsterspool={{1,4572,5000000000},{2,2286,4000000000},{3,1600,10000000000}},waves=4,refreshTime=2,refreshNum=5,boss={6,32000,40000000000},re={g={{r1=295,index=1}}},serverreward={gjwf_r1=295}},   --
        {level="1,6,6",monsterspool={{1,4572,5300000000},{2,2286,4240000000},{3,1600,10600000000}},waves=4,refreshTime=2,refreshNum=5,boss={6,32000,42400000000},re={g={{r1=306,index=1}}},serverreward={gjwf_r1=306}},   --
        {level="1,6,7",monsterspool={{1,4572,5600000000},{2,2286,4480000000},{3,1600,11200000000}},waves=4,refreshTime=2,refreshNum=5,boss={6,32000,44800000000},re={g={{r1=317,index=1}}},serverreward={gjwf_r1=317}},   --
        {level="1,6,8",monsterspool={{1,4715,5900000000},{2,2358,4720000000},{3,1650,11800000000}},waves=4,refreshTime=2,refreshNum=5,boss={6,33000,47200000000},re={g={{r1=327,index=1}}},serverreward={gjwf_r1=327}},   --
        {level="1,6,9",monsterspool={{1,4715,6200000000},{2,2358,4960000000},{3,1650,12400000000}},waves=4,refreshTime=2,refreshNum=5,boss={6,33000,49600000000},re={g={{r1=338,index=1}}},serverreward={gjwf_r1=338}},   --
        {level="1,6,10",monsterspool={{1,4858,6500000000},{2,2429,5200000000},{3,1700,13000000000}},waves=4,refreshTime=2,refreshNum=5,boss={6,34000,52000000000},re={g={{r1=349,index=1}}},serverreward={gjwf_r1=349}},   --
        {level="1,7,1",monsterspool={{1,4858,6700000000},{2,2429,5360000000},{3,1700,13400000000}},waves=4,refreshTime=2,refreshNum=5,boss={6,34000,53600000000},re={g={{r1=360,index=1}}},serverreward={gjwf_r1=360}},   --
        {level="1,7,2",monsterspool={{1,4858,7000000000},{2,2429,5600000000},{3,1700,14000000000}},waves=4,refreshTime=2,refreshNum=5,boss={6,34000,56000000000},re={g={{r1=371,index=1}}},serverreward={gjwf_r1=371}},   --
        {level="1,7,3",monsterspool={{1,5000,7300000000},{2,2500,5840000000},{3,1750,14600000000}},waves=4,refreshTime=2,refreshNum=5,boss={6,35000,58400000000},re={g={{r1=382,index=1}}},serverreward={gjwf_r1=382}},   --
        {level="1,7,4",monsterspool={{1,5000,7600000000},{2,2500,6080000000},{3,1750,15200000000}},waves=4,refreshTime=2,refreshNum=5,boss={6,35000,60800000000},re={g={{r1=393,index=1}}},serverreward={gjwf_r1=393}},   --
        {level="1,7,5",monsterspool={{1,5143,7900000000},{2,2572,6320000000},{3,1800,15800000000}},waves=4,refreshTime=2,refreshNum=5,boss={6,36000,63200000000},re={g={{r1=404,index=1}}},serverreward={gjwf_r1=404}},   --
        {level="1,7,6",monsterspool={{1,6286,51000000000},{2,3143,40800000000},{3,2200,102000000000}},waves=4,refreshTime=2,refreshNum=5,boss={6,44000,408000000000},re={g={{r1=417,index=1}}},serverreward={gjwf_r1=417}},   --
        {level="1,7,7",monsterspool={{1,7429,94000000000},{2,3715,75200000000},{3,2600,188000000000}},waves=4,refreshTime=2,refreshNum=5,boss={6,52000,752000000000},re={g={{r1=430,index=1}}},serverreward={gjwf_r1=430}},   --
        {level="1,7,8",monsterspool={{1,8572,140000000000},{2,4286,112000000000},{3,3000,280000000000}},waves=4,refreshTime=2,refreshNum=5,boss={6,60000,1120000000000},re={g={{r1=444,index=1}}},serverreward={gjwf_r1=444}},   --
        {level="1,7,9",monsterspool={{1,9715,180000000000},{2,4858,144000000000},{3,3400,360000000000}},waves=4,refreshTime=2,refreshNum=5,boss={6,68000,1440000000000},re={g={{r1=457,index=1}}},serverreward={gjwf_r1=457}},   --
        {level="1,7,10",monsterspool={{1,10858,220000000000},{2,5429,176000000000},{3,3800,440000000000}},waves=4,refreshTime=2,refreshNum=5,boss={6,76000,1760000000000},re={g={{r1=470,index=1}}},serverreward={gjwf_r1=470}},   --
        {level="1,8,1",monsterspool={{1,12000,270000000000},{2,6000,216000000000},{3,4200,540000000000}},waves=4,refreshTime=2,refreshNum=5,boss={6,84000,2160000000000},re={g={{r1=483,index=1}}},serverreward={gjwf_r1=483}},   --
        {level="1,8,2",monsterspool={{1,13143,310000000000},{2,6572,248000000000},{3,4600,620000000000}},waves=4,refreshTime=2,refreshNum=5,boss={6,92000,2480000000000},re={g={{r1=496,index=1}}},serverreward={gjwf_r1=496}},   --
        {level="1,8,3",monsterspool={{1,14286,350000000000},{2,7143,280000000000},{3,5000,700000000000}},waves=4,refreshTime=2,refreshNum=5,boss={6,100000,2800000000000},re={g={{r1=510,index=1}}},serverreward={gjwf_r1=510}},   --
        {level="1,8,4",monsterspool={{1,15715,400000000000},{2,7858,320000000000},{3,5500,800000000000}},waves=4,refreshTime=2,refreshNum=5,boss={6,110000,3200000000000},re={g={{r1=523,index=1}}},serverreward={gjwf_r1=523}},   --
        {level="1,8,5",monsterspool={{1,17143,440000000000},{2,8572,352000000000},{3,6000,880000000000}},waves=4,refreshTime=2,refreshNum=5,boss={6,120000,3520000000000},re={g={{r1=536,index=1}}},serverreward={gjwf_r1=536}},   --
        {level="1,8,6",monsterspool={{1,17143,480000000000},{2,8572,384000000000},{3,6000,960000000000}},waves=4,refreshTime=2,refreshNum=5,boss={6,120000,3840000000000},re={g={{r1=549,index=1}}},serverreward={gjwf_r1=549}},   --
        {level="1,8,7",monsterspool={{1,18572,530000000000},{2,9286,424000000000},{3,6500,1060000000000}},waves=4,refreshTime=2,refreshNum=5,boss={6,130000,4240000000000},re={g={{r1=562,index=1}}},serverreward={gjwf_r1=562}},   --
        {level="1,8,8",monsterspool={{1,20000,570000000000},{2,10000,456000000000},{3,7000,1140000000000}},waves=4,refreshTime=2,refreshNum=5,boss={6,140000,4560000000000},re={g={{r1=576,index=1}}},serverreward={gjwf_r1=576}},   --
        {level="1,8,9",monsterspool={{1,21429,610000000000},{2,10715,488000000000},{3,7500,1220000000000}},waves=4,refreshTime=2,refreshNum=5,boss={6,150000,4880000000000},re={g={{r1=589,index=1}}},serverreward={gjwf_r1=589}},   --
        {level="1,8,10",monsterspool={{1,22858,650000000000},{2,11429,520000000000},{3,8000,1300000000000}},waves=4,refreshTime=2,refreshNum=5,boss={6,160000,5200000000000},re={g={{r1=602,index=1}}},serverreward={gjwf_r1=602}},   --
        {level="1,9,1",monsterspool={{1,22858,690000000000},{2,11429,552000000000},{3,8000,1380000000000}},waves=4,refreshTime=2,refreshNum=5,boss={6,160000,5520000000000},re={g={{r1=625,index=1}}},serverreward={gjwf_r1=625}},   --
        {level="1,9,2",monsterspool={{1,22858,720000000000},{2,11429,576000000000},{3,8000,1440000000000}},waves=4,refreshTime=2,refreshNum=5,boss={6,160000,5760000000000},re={g={{r1=649,index=1}}},serverreward={gjwf_r1=649}},   --
        {level="1,9,3",monsterspool={{1,22858,760000000000},{2,11429,608000000000},{3,8000,1520000000000}},waves=4,refreshTime=2,refreshNum=5,boss={6,160000,6080000000000},re={g={{r1=672,index=1}}},serverreward={gjwf_r1=672}},   --
        {level="1,9,4",monsterspool={{1,22858,800000000000},{2,11429,640000000000},{3,8000,1600000000000}},waves=4,refreshTime=2,refreshNum=5,boss={6,160000,6400000000000},re={g={{r1=696,index=1}}},serverreward={gjwf_r1=696}},   --
        {level="1,9,5",monsterspool={{1,22858,830000000000},{2,11429,664000000000},{3,8000,1660000000000}},waves=4,refreshTime=2,refreshNum=5,boss={6,160000,6640000000000},re={g={{r1=719,index=1}}},serverreward={gjwf_r1=719}},   --
        {level="1,9,6",monsterspool={{1,24286,870000000000},{2,12143,696000000000},{3,8500,1740000000000}},waves=4,refreshTime=2,refreshNum=5,boss={6,170000,6960000000000},re={g={{r1=742,index=1}}},serverreward={gjwf_r1=742}},   --
        {level="1,9,7",monsterspool={{1,24286,900000000000},{2,12143,720000000000},{3,8500,1800000000000}},waves=4,refreshTime=2,refreshNum=5,boss={6,170000,7200000000000},re={g={{r1=766,index=1}}},serverreward={gjwf_r1=766}},   --
        {level="1,9,8",monsterspool={{1,24286,940000000000},{2,12143,752000000000},{3,8500,1880000000000}},waves=4,refreshTime=2,refreshNum=5,boss={6,170000,7520000000000},re={g={{r1=789,index=1}}},serverreward={gjwf_r1=789}},   --
        {level="1,9,9",monsterspool={{1,24286,970000000000},{2,12143,776000000000},{3,8500,1940000000000}},waves=4,refreshTime=2,refreshNum=5,boss={6,170000,7760000000000},re={g={{r1=813,index=1}}},serverreward={gjwf_r1=813}},   --
        {level="1,9,10",monsterspool={{1,24286,1000000000000},{2,12143,800000000000},{3,8500,2000000000000}},waves=4,refreshTime=2,refreshNum=5,boss={6,170000,8000000000000},re={g={{r1=836,index=1}}},serverreward={gjwf_r1=836}},   --
        {level="1,10,1",monsterspool={{1,24286,1100000000000},{2,12143,880000000000},{3,8500,2200000000000}},waves=4,refreshTime=2,refreshNum=5,boss={6,170000,8800000000000},re={g={{r1=863,index=1}}},serverreward={gjwf_r1=863}},   --
        {level="1,10,2",monsterspool={{1,25715,1100000000000},{2,12858,880000000000},{3,9000,2200000000000}},waves=4,refreshTime=2,refreshNum=5,boss={6,180000,8800000000000},re={g={{r1=890,index=1}}},serverreward={gjwf_r1=890}},   --
        {level="1,10,3",monsterspool={{1,25715,1100000000000},{2,12858,880000000000},{3,9000,2200000000000}},waves=4,refreshTime=2,refreshNum=5,boss={6,180000,8800000000000},re={g={{r1=916,index=1}}},serverreward={gjwf_r1=916}},   --
        {level="1,10,4",monsterspool={{1,25715,1200000000000},{2,12858,960000000000},{3,9000,2400000000000}},waves=4,refreshTime=2,refreshNum=5,boss={6,180000,9600000000000},re={g={{r1=943,index=1}}},serverreward={gjwf_r1=943}},   --
        {level="1,10,5",monsterspool={{1,25715,1200000000000},{2,12858,960000000000},{3,9000,2400000000000}},waves=4,refreshTime=2,refreshNum=5,boss={6,180000,9600000000000},re={g={{r1=970,index=1}}},serverreward={gjwf_r1=970}},   --
        {level="1,10,6",monsterspool={{1,25715,1300000000000},{2,12858,1040000000000},{3,9000,2600000000000}},waves=4,refreshTime=2,refreshNum=5,boss={6,180000,10400000000000},re={g={{r1=997,index=1}}},serverreward={gjwf_r1=997}},   --
        {level="1,10,7",monsterspool={{1,25715,1300000000000},{2,12858,1040000000000},{3,9000,2600000000000}},waves=4,refreshTime=2,refreshNum=5,boss={6,180000,10400000000000},re={g={{r1=1024,index=1}}},serverreward={gjwf_r1=1024}},   --
        {level="1,10,8",monsterspool={{1,25715,1400000000000},{2,12858,1120000000000},{3,9000,2800000000000}},waves=4,refreshTime=2,refreshNum=5,boss={6,180000,11200000000000},re={g={{r1=1050,index=1}}},serverreward={gjwf_r1=1050}},   --
        {level="1,10,9",monsterspool={{1,25715,1400000000000},{2,12858,1120000000000},{3,9000,2800000000000}},waves=4,refreshTime=2,refreshNum=5,boss={6,180000,11200000000000},re={g={{r1=1077,index=1}}},serverreward={gjwf_r1=1077}},   --
        {level="1,10,10",monsterspool={{1,27143,1500000000000},{2,13572,1200000000000},{3,9500,3000000000000}},waves=4,refreshTime=2,refreshNum=5,boss={6,190000,12000000000000},re={g={{r1=1104,index=1}}},serverreward={gjwf_r1=1104}},   --
        {level="2,1,1",monsterspool={{1,27143,1500000000000},{2,13572,1200000000000},{3,9500,3000000000000}},waves=4,refreshTime=2,refreshNum=5,boss={6,190000,12000000000000},re={g={{r1=1134,index=1}}},serverreward={gjwf_r1=1134}},   --
        {level="2,1,2",monsterspool={{1,27143,1600000000000},{2,13572,1280000000000},{3,9500,3200000000000}},waves=4,refreshTime=2,refreshNum=5,boss={6,190000,12800000000000},re={g={{r1=1164,index=1}}},serverreward={gjwf_r1=1164}},   --
        {level="2,1,3",monsterspool={{1,27143,1700000000000},{2,13572,1360000000000},{3,9500,3400000000000}},waves=4,refreshTime=2,refreshNum=5,boss={6,190000,13600000000000},re={g={{r1=1194,index=1}}},serverreward={gjwf_r1=1194}},   --
        {level="2,1,4",monsterspool={{1,28572,1700000000000},{2,14286,1360000000000},{3,10000,3400000000000}},waves=4,refreshTime=2,refreshNum=5,boss={6,200000,13600000000000},re={g={{r1=1224,index=1}}},serverreward={gjwf_r1=1224}},   --
        {level="2,1,5",monsterspool={{1,28572,1800000000000},{2,14286,1440000000000},{3,10000,3600000000000}},waves=4,refreshTime=2,refreshNum=5,boss={6,200000,14400000000000},re={g={{r1=1254,index=1}}},serverreward={gjwf_r1=1254}},   --
        {level="2,1,6",monsterspool={{1,28572,1900000000000},{2,14286,1520000000000},{3,10000,3800000000000}},waves=4,refreshTime=2,refreshNum=5,boss={6,200000,15200000000000},re={g={{r1=1284,index=1}}},serverreward={gjwf_r1=1284}},   --
        {level="2,1,7",monsterspool={{1,28572,2000000000000},{2,14286,1600000000000},{3,10000,4000000000000}},waves=4,refreshTime=2,refreshNum=5,boss={6,200000,16000000000000},re={g={{r1=1314,index=1}}},serverreward={gjwf_r1=1314}},   --
        {level="2,1,8",monsterspool={{1,28572,2000000000000},{2,14286,1600000000000},{3,10000,4000000000000}},waves=4,refreshTime=2,refreshNum=5,boss={6,200000,16000000000000},re={g={{r1=1344,index=1}}},serverreward={gjwf_r1=1344}},   --
        {level="2,1,9",monsterspool={{1,30000,2100000000000},{2,15000,1680000000000},{3,10500,4200000000000}},waves=4,refreshTime=2,refreshNum=5,boss={6,210000,16800000000000},re={g={{r1=1374,index=1}}},serverreward={gjwf_r1=1374}},   --
        {level="2,1,10",monsterspool={{1,30000,2200000000000},{2,15000,1760000000000},{3,10500,4400000000000}},waves=4,refreshTime=2,refreshNum=5,boss={6,210000,17600000000000},re={g={{r1=1404,index=1}}},serverreward={gjwf_r1=1404}},   --
        {level="2,2,1",monsterspool={{1,30000,2300000000000},{2,15000,1840000000000},{3,10500,4600000000000}},waves=4,refreshTime=2,refreshNum=5,boss={6,210000,18400000000000},re={g={{r1=1437,index=1}}},serverreward={gjwf_r1=1437}},   --
        {level="2,2,2",monsterspool={{1,30000,2400000000000},{2,15000,1920000000000},{3,10500,4800000000000}},waves=4,refreshTime=2,refreshNum=5,boss={6,210000,19200000000000},re={g={{r1=1470,index=1}}},serverreward={gjwf_r1=1470}},   --
        {level="2,2,3",monsterspool={{1,30000,2500000000000},{2,15000,2000000000000},{3,10500,5000000000000}},waves=4,refreshTime=2,refreshNum=5,boss={6,210000,20000000000000},re={g={{r1=1503,index=1}}},serverreward={gjwf_r1=1503}},   --
        {level="2,2,4",monsterspool={{1,30000,2600000000000},{2,15000,2080000000000},{3,10500,5200000000000}},waves=4,refreshTime=2,refreshNum=5,boss={6,210000,20800000000000},re={g={{r1=1536,index=1}}},serverreward={gjwf_r1=1536}},   --
        {level="2,2,5",monsterspool={{1,31429,2700000000000},{2,15715,2160000000000},{3,11000,5400000000000}},waves=4,refreshTime=2,refreshNum=5,boss={6,220000,21600000000000},re={g={{r1=1569,index=1}}},serverreward={gjwf_r1=1569}},   --
        {level="2,2,6",monsterspool={{1,31429,2800000000000},{2,15715,2240000000000},{3,11000,5600000000000}},waves=4,refreshTime=2,refreshNum=5,boss={6,220000,22400000000000},re={g={{r1=1602,index=1}}},serverreward={gjwf_r1=1602}},   --
        {level="2,2,7",monsterspool={{1,31429,2900000000000},{2,15715,2320000000000},{3,11000,5800000000000}},waves=4,refreshTime=2,refreshNum=5,boss={6,220000,23200000000000},re={g={{r1=1635,index=1}}},serverreward={gjwf_r1=1635}},   --
        {level="2,2,8",monsterspool={{1,31429,3000000000000},{2,15715,2400000000000},{3,11000,6000000000000}},waves=4,refreshTime=2,refreshNum=5,boss={6,220000,24000000000000},re={g={{r1=1668,index=1}}},serverreward={gjwf_r1=1668}},   --
        {level="2,2,9",monsterspool={{1,31429,3100000000000},{2,15715,2480000000000},{3,11000,6200000000000}},waves=4,refreshTime=2,refreshNum=5,boss={6,220000,24800000000000},re={g={{r1=1701,index=1}}},serverreward={gjwf_r1=1701}},   --
        {level="2,2,10",monsterspool={{1,31429,3200000000000},{2,15715,2560000000000},{3,11000,6400000000000}},waves=4,refreshTime=2,refreshNum=5,boss={6,220000,25600000000000},re={g={{r1=1734,index=1}}},serverreward={gjwf_r1=1734}},   --
        {level="2,3,1",monsterspool={{1,31429,4000000000000},{2,15715,3200000000000},{3,11000,8000000000000}},waves=4,refreshTime=2,refreshNum=5,boss={6,220000,32000000000000},re={g={{r1=1770,index=1}}},serverreward={gjwf_r1=1770}},   --
        {level="2,3,2",monsterspool={{1,31429,4800000000000},{2,15715,3840000000000},{3,11000,9600000000000}},waves=4,refreshTime=2,refreshNum=5,boss={6,220000,38400000000000},re={g={{r1=1807,index=1}}},serverreward={gjwf_r1=1807}},   --
        {level="2,3,3",monsterspool={{1,32858,5600000000000},{2,16429,4480000000000},{3,11500,11200000000000}},waves=4,refreshTime=2,refreshNum=5,boss={6,230000,44800000000000},re={g={{r1=1843,index=1}}},serverreward={gjwf_r1=1843}},   --
        {level="2,3,4",monsterspool={{1,32858,6300000000000},{2,16429,5040000000000},{3,11500,12600000000000}},waves=4,refreshTime=2,refreshNum=5,boss={6,230000,50400000000000},re={g={{r1=1880,index=1}}},serverreward={gjwf_r1=1880}},   --
        {level="2,3,5",monsterspool={{1,32858,7100000000000},{2,16429,5680000000000},{3,11500,14200000000000}},waves=4,refreshTime=2,refreshNum=5,boss={6,230000,56800000000000},re={g={{r1=1916,index=1}}},serverreward={gjwf_r1=1916}},   --
        {level="2,3,6",monsterspool={{1,32858,7900000000000},{2,16429,6320000000000},{3,11500,15800000000000}},waves=4,refreshTime=2,refreshNum=5,boss={6,230000,63200000000000},re={g={{r1=1952,index=1}}},serverreward={gjwf_r1=1952}},   --
        {level="2,3,7",monsterspool={{1,32858,8700000000000},{2,16429,6960000000000},{3,11500,17400000000000}},waves=4,refreshTime=2,refreshNum=5,boss={6,230000,69600000000000},re={g={{r1=1989,index=1}}},serverreward={gjwf_r1=1989}},   --
        {level="2,3,8",monsterspool={{1,32858,9400000000000},{2,16429,7520000000000},{3,11500,18800000000000}},waves=4,refreshTime=2,refreshNum=5,boss={6,230000,75200000000000},re={g={{r1=2025,index=1}}},serverreward={gjwf_r1=2025}},   --
        {level="2,3,9",monsterspool={{1,32858,10000000000000},{2,16429,8000000000000},{3,11500,20000000000000}},waves=4,refreshTime=2,refreshNum=5,boss={6,230000,80000000000000},re={g={{r1=2062,index=1}}},serverreward={gjwf_r1=2062}},   --
        {level="2,3,10",monsterspool={{1,32858,11000000000000},{2,16429,8800000000000},{3,11500,22000000000000}},waves=4,refreshTime=2,refreshNum=5,boss={6,230000,88000000000000},re={g={{r1=2098,index=1}}},serverreward={gjwf_r1=2098}},   --
        {level="2,4,1",monsterspool={{1,34286,16000000000000},{2,17143,12800000000000},{3,12000,32000000000000}},waves=4,refreshTime=2,refreshNum=5,boss={6,240000,128000000000000},re={g={{r1=2137,index=1}}},serverreward={gjwf_r1=2137}},   --
        {level="2,4,2",monsterspool={{1,34286,22000000000000},{2,17143,17600000000000},{3,12000,44000000000000}},waves=4,refreshTime=2,refreshNum=5,boss={6,240000,176000000000000},re={g={{r1=2176,index=1}}},serverreward={gjwf_r1=2176}},   --
        {level="2,4,3",monsterspool={{1,34286,27000000000000},{2,17143,21600000000000},{3,12000,54000000000000}},waves=4,refreshTime=2,refreshNum=5,boss={6,240000,216000000000000},re={g={{r1=2216,index=1}}},serverreward={gjwf_r1=2216}},   --
        {level="2,4,4",monsterspool={{1,34286,32000000000000},{2,17143,25600000000000},{3,12000,64000000000000}},waves=4,refreshTime=2,refreshNum=5,boss={6,240000,256000000000000},re={g={{r1=2255,index=1}}},serverreward={gjwf_r1=2255}},   --
        {level="2,4,5",monsterspool={{1,35715,38000000000000},{2,17858,30400000000000},{3,12500,76000000000000}},waves=4,refreshTime=2,refreshNum=5,boss={6,250000,304000000000000},re={g={{r1=2294,index=1}}},serverreward={gjwf_r1=2294}},   --
        {level="2,4,6",monsterspool={{1,35715,43000000000000},{2,17858,34400000000000},{3,12500,86000000000000}},waves=4,refreshTime=2,refreshNum=5,boss={6,250000,344000000000000},re={g={{r1=2333,index=1}}},serverreward={gjwf_r1=2333}},   --
        {level="2,4,7",monsterspool={{1,35715,49000000000000},{2,17858,39200000000000},{3,12500,98000000000000}},waves=4,refreshTime=2,refreshNum=5,boss={6,250000,392000000000000},re={g={{r1=2372,index=1}}},serverreward={gjwf_r1=2372}},   --
        {level="2,4,8",monsterspool={{1,35715,54000000000000},{2,17858,43200000000000},{3,12500,108000000000000}},waves=4,refreshTime=2,refreshNum=5,boss={6,250000,432000000000000},re={g={{r1=2412,index=1}}},serverreward={gjwf_r1=2412}},   --
        {level="2,4,9",monsterspool={{1,35715,59000000000000},{2,17858,47200000000000},{3,12500,118000000000000}},waves=4,refreshTime=2,refreshNum=5,boss={6,250000,472000000000000},re={g={{r1=2451,index=1}}},serverreward={gjwf_r1=2451}},   --
        {level="2,4,10",monsterspool={{1,37143,65000000000000},{2,18572,52000000000000},{3,13000,130000000000000}},waves=4,refreshTime=2,refreshNum=5,boss={6,260000,520000000000000},re={g={{r1=2490,index=1}}},serverreward={gjwf_r1=2490}},   --
        {level="2,5,1",monsterspool={{1,37143,66000000000000},{2,18572,52800000000000},{3,13000,132000000000000}},waves=4,refreshTime=2,refreshNum=5,boss={6,260000,528000000000000},re={g={{r1=2532,index=1}}},serverreward={gjwf_r1=2532}},   --
        {level="2,5,2",monsterspool={{1,37143,67000000000000},{2,18572,53600000000000},{3,13000,134000000000000}},waves=4,refreshTime=2,refreshNum=5,boss={6,260000,536000000000000},re={g={{r1=2574,index=1}}},serverreward={gjwf_r1=2574}},   --
        {level="2,5,3",monsterspool={{1,37143,68000000000000},{2,18572,54400000000000},{3,13000,136000000000000}},waves=4,refreshTime=2,refreshNum=5,boss={6,260000,544000000000000},re={g={{r1=2617,index=1}}},serverreward={gjwf_r1=2617}},   --
        {level="2,5,4",monsterspool={{1,37143,69000000000000},{2,18572,55200000000000},{3,13000,138000000000000}},waves=4,refreshTime=2,refreshNum=5,boss={6,260000,552000000000000},re={g={{r1=2659,index=1}}},serverreward={gjwf_r1=2659}},   --
        {level="2,5,5",monsterspool={{1,37143,70000000000000},{2,18572,56000000000000},{3,13000,140000000000000}},waves=4,refreshTime=2,refreshNum=5,boss={6,260000,560000000000000},re={g={{r1=2701,index=1}}},serverreward={gjwf_r1=2701}},   --
        {level="2,5,6",monsterspool={{1,37143,72000000000000},{2,18572,57600000000000},{3,13000,144000000000000}},waves=4,refreshTime=2,refreshNum=5,boss={6,260000,576000000000000},re={g={{r1=2743,index=1}}},serverreward={gjwf_r1=2743}},   --
        {level="2,5,7",monsterspool={{1,38572,73000000000000},{2,19286,58400000000000},{3,13500,146000000000000}},waves=4,refreshTime=2,refreshNum=5,boss={6,270000,584000000000000},re={g={{r1=2785,index=1}}},serverreward={gjwf_r1=2785}},   --
        {level="2,5,8",monsterspool={{1,38572,74000000000000},{2,19286,59200000000000},{3,13500,148000000000000}},waves=4,refreshTime=2,refreshNum=5,boss={6,270000,592000000000000},re={g={{r1=2828,index=1}}},serverreward={gjwf_r1=2828}},   --
        {level="2,5,9",monsterspool={{1,38572,75000000000000},{2,19286,60000000000000},{3,13500,150000000000000}},waves=4,refreshTime=2,refreshNum=5,boss={6,270000,600000000000000},re={g={{r1=2870,index=1}}},serverreward={gjwf_r1=2870}},   --
        {level="2,5,10",monsterspool={{1,38572,76000000000000},{2,19286,60800000000000},{3,13500,152000000000000}},waves=4,refreshTime=2,refreshNum=5,boss={6,270000,608000000000000},re={g={{r1=2912,index=1}}},serverreward={gjwf_r1=2912}},   --
        {level="2,6,1",monsterspool={{1,50000,100000000000000},{2,25000,80000000000000},{3,17500,200000000000000}},waves=4,refreshTime=2,refreshNum=5,boss={6,350000,800000000000000},re={g={{r1=2957,index=1}}},serverreward={gjwf_r1=2957}},   --
        {level="2,6,2",monsterspool={{1,62858,130000000000000},{2,31429,104000000000000},{3,22000,260000000000000}},waves=4,refreshTime=2,refreshNum=5,boss={6,440000,1040000000000000},re={g={{r1=3002,index=1}}},serverreward={gjwf_r1=3002}},   --
        {level="2,6,3",monsterspool={{1,74286,160000000000000},{2,37143,128000000000000},{3,26000,320000000000000}},waves=4,refreshTime=2,refreshNum=5,boss={6,520000,1280000000000000},re={g={{r1=3048,index=1}}},serverreward={gjwf_r1=3048}},   --
        {level="2,6,4",monsterspool={{1,87143,180000000000000},{2,43572,144000000000000},{3,30500,360000000000000}},waves=4,refreshTime=2,refreshNum=5,boss={6,610000,1440000000000000},re={g={{r1=3093,index=1}}},serverreward={gjwf_r1=3093}},   --
        {level="2,6,5",monsterspool={{1,98572,210000000000000},{2,49286,168000000000000},{3,34500,420000000000000}},waves=4,refreshTime=2,refreshNum=5,boss={6,690000,1680000000000000},re={g={{r1=3138,index=1}}},serverreward={gjwf_r1=3138}},   --
        {level="2,6,6",monsterspool={{1,111429,240000000000000},{2,55715,192000000000000},{3,39000,480000000000000}},waves=4,refreshTime=2,refreshNum=5,boss={6,780000,1920000000000000},re={g={{r1=3183,index=1}}},serverreward={gjwf_r1=3183}},   --
        {level="2,6,7",monsterspool={{1,122858,270000000000000},{2,61429,216000000000000},{3,43000,540000000000000}},waves=4,refreshTime=2,refreshNum=5,boss={6,860000,2160000000000000},re={g={{r1=3228,index=1}}},serverreward={gjwf_r1=3228}},   --
        {level="2,6,8",monsterspool={{1,134286,290000000000000},{2,67143,232000000000000},{3,47000,580000000000000}},waves=4,refreshTime=2,refreshNum=5,boss={6,940000,2320000000000000},re={g={{r1=3274,index=1}}},serverreward={gjwf_r1=3274}},   --
        {level="2,6,9",monsterspool={{1,142858,320000000000000},{2,71429,256000000000000},{3,50000,640000000000000}},waves=4,refreshTime=2,refreshNum=5,boss={6,1000000,2560000000000000},re={g={{r1=3319,index=1}}},serverreward={gjwf_r1=3319}},   --
        {level="2,6,10",monsterspool={{1,157143,350000000000000},{2,78572,280000000000000},{3,55000,700000000000000}},waves=4,refreshTime=2,refreshNum=5,boss={6,1100000,2800000000000000},re={g={{r1=3364,index=1}}},serverreward={gjwf_r1=3364}},   --
        {level="2,7,1",monsterspool={{1,157143,350000000000000},{2,78572,280000000000000},{3,55000,700000000000000}},waves=4,refreshTime=2,refreshNum=5,boss={6,1100000,2800000000000000},re={g={{r1=3412,index=1}}},serverreward={gjwf_r1=3412}},   --
        {level="2,7,2",monsterspool={{1,157143,360000000000000},{2,78572,288000000000000},{3,55000,720000000000000}},waves=4,refreshTime=2,refreshNum=5,boss={6,1100000,2880000000000000},re={g={{r1=3460,index=1}}},serverreward={gjwf_r1=3460}},   --
        {level="2,7,3",monsterspool={{1,157143,370000000000000},{2,78572,296000000000000},{3,55000,740000000000000}},waves=4,refreshTime=2,refreshNum=5,boss={6,1100000,2960000000000000},re={g={{r1=3508,index=1}}},serverreward={gjwf_r1=3508}},   --
        {level="2,7,4",monsterspool={{1,157143,380000000000000},{2,78572,304000000000000},{3,55000,760000000000000}},waves=4,refreshTime=2,refreshNum=5,boss={6,1100000,3040000000000000},re={g={{r1=3556,index=1}}},serverreward={gjwf_r1=3556}},   --
        {level="2,7,5",monsterspool={{1,157143,390000000000000},{2,78572,312000000000000},{3,55000,780000000000000}},waves=4,refreshTime=2,refreshNum=5,boss={6,1100000,3120000000000000},re={g={{r1=3604,index=1}}},serverreward={gjwf_r1=3604}},   --
        {level="2,7,6",monsterspool={{1,157143,390000000000000},{2,78572,312000000000000},{3,55000,780000000000000}},waves=4,refreshTime=2,refreshNum=5,boss={6,1100000,3120000000000000},re={g={{r1=3652,index=1}}},serverreward={gjwf_r1=3652}},   --
        {level="2,7,7",monsterspool={{1,157143,400000000000000},{2,78572,320000000000000},{3,55000,800000000000000}},waves=4,refreshTime=2,refreshNum=5,boss={6,1100000,3200000000000000},re={g={{r1=3700,index=1}}},serverreward={gjwf_r1=3700}},   --
        {level="2,7,8",monsterspool={{1,171429,410000000000000},{2,85715,328000000000000},{3,60000,820000000000000}},waves=4,refreshTime=2,refreshNum=5,boss={6,1200000,3280000000000000},re={g={{r1=3748,index=1}}},serverreward={gjwf_r1=3748}},   --
        {level="2,7,9",monsterspool={{1,171429,420000000000000},{2,85715,336000000000000},{3,60000,840000000000000}},waves=4,refreshTime=2,refreshNum=5,boss={6,1200000,3360000000000000},re={g={{r1=3796,index=1}}},serverreward={gjwf_r1=3796}},   --
        {level="2,7,10",monsterspool={{1,171429,420000000000000},{2,85715,336000000000000},{3,60000,840000000000000}},waves=4,refreshTime=2,refreshNum=5,boss={6,1200000,3360000000000000},re={g={{r1=3844,index=1}}},serverreward={gjwf_r1=3844}},   --
        {level="2,8,1",monsterspool={{1,171429,430000000000000},{2,85715,344000000000000},{3,60000,860000000000000}},waves=4,refreshTime=2,refreshNum=5,boss={6,1200000,3440000000000000},re={g={{r1=3895,index=1}}},serverreward={gjwf_r1=3895}},   --
        {level="2,8,2",monsterspool={{1,171429,440000000000000},{2,85715,352000000000000},{3,60000,880000000000000}},waves=4,refreshTime=2,refreshNum=5,boss={6,1200000,3520000000000000},re={g={{r1=3946,index=1}}},serverreward={gjwf_r1=3946}},   --
        {level="2,8,3",monsterspool={{1,171429,450000000000000},{2,85715,360000000000000},{3,60000,900000000000000}},waves=4,refreshTime=2,refreshNum=5,boss={6,1200000,3600000000000000},re={g={{r1=3996,index=1}}},serverreward={gjwf_r1=3996}},   --
        {level="2,8,4",monsterspool={{1,171429,470000000000000},{2,85715,376000000000000},{3,60000,940000000000000}},waves=4,refreshTime=2,refreshNum=5,boss={6,1200000,3760000000000000},re={g={{r1=4047,index=1}}},serverreward={gjwf_r1=4047}},   --
        {level="2,8,5",monsterspool={{1,171429,480000000000000},{2,85715,384000000000000},{3,60000,960000000000000}},waves=4,refreshTime=2,refreshNum=5,boss={6,1200000,3840000000000000},re={g={{r1=4098,index=1}}},serverreward={gjwf_r1=4098}},   --
        {level="2,8,6",monsterspool={{1,171429,490000000000000},{2,85715,392000000000000},{3,60000,980000000000000}},waves=4,refreshTime=2,refreshNum=5,boss={6,1200000,3920000000000000},re={g={{r1=4149,index=1}}},serverreward={gjwf_r1=4149}},   --
        {level="2,8,7",monsterspool={{1,171429,500000000000000},{2,85715,400000000000000},{3,60000,1000000000000000}},waves=4,refreshTime=2,refreshNum=5,boss={6,1200000,4000000000000000},re={g={{r1=4200,index=1}}},serverreward={gjwf_r1=4200}},   --
        {level="2,8,8",monsterspool={{1,171429,510000000000000},{2,85715,408000000000000},{3,60000,1020000000000000}},waves=4,refreshTime=2,refreshNum=5,boss={6,1200000,4080000000000000},re={g={{r1=4250,index=1}}},serverreward={gjwf_r1=4250}},   --
        {level="2,8,9",monsterspool={{1,171429,520000000000000},{2,85715,416000000000000},{3,60000,1040000000000000}},waves=4,refreshTime=2,refreshNum=5,boss={6,1200000,4160000000000000},re={g={{r1=4301,index=1}}},serverreward={gjwf_r1=4301}},   --
        {level="2,8,10",monsterspool={{1,171429,530000000000000},{2,85715,424000000000000},{3,60000,1060000000000000}},waves=4,refreshTime=2,refreshNum=5,boss={6,1200000,4240000000000000},re={g={{r1=4352,index=1}}},serverreward={gjwf_r1=4352}},   --
        {level="2,9,1",monsterspool={{1,171429,540000000000000},{2,85715,432000000000000},{3,60000,1080000000000000}},waves=4,refreshTime=2,refreshNum=5,boss={6,1200000,4320000000000000},re={g={{r1=4406,index=1}}},serverreward={gjwf_r1=4406}},   --
        {level="2,9,2",monsterspool={{1,171429,550000000000000},{2,85715,440000000000000},{3,60000,1100000000000000}},waves=4,refreshTime=2,refreshNum=5,boss={6,1200000,4400000000000000},re={g={{r1=4459,index=1}}},serverreward={gjwf_r1=4459}},   --
        {level="2,9,3",monsterspool={{1,171429,550000000000000},{2,85715,440000000000000},{3,60000,1100000000000000}},waves=4,refreshTime=2,refreshNum=5,boss={6,1200000,4400000000000000},re={g={{r1=4513,index=1}}},serverreward={gjwf_r1=4513}},   --
        {level="2,9,4",monsterspool={{1,171429,560000000000000},{2,85715,448000000000000},{3,60000,1120000000000000}},waves=4,refreshTime=2,refreshNum=5,boss={6,1200000,4480000000000000},re={g={{r1=4566,index=1}}},serverreward={gjwf_r1=4566}},   --
        {level="2,9,5",monsterspool={{1,171429,570000000000000},{2,85715,456000000000000},{3,60000,1140000000000000}},waves=4,refreshTime=2,refreshNum=5,boss={6,1200000,4560000000000000},re={g={{r1=4620,index=1}}},serverreward={gjwf_r1=4620}},   --
        {level="2,9,6",monsterspool={{1,171429,580000000000000},{2,85715,464000000000000},{3,60000,1160000000000000}},waves=4,refreshTime=2,refreshNum=5,boss={6,1200000,4640000000000000},re={g={{r1=4674,index=1}}},serverreward={gjwf_r1=4674}},   --
        {level="2,9,7",monsterspool={{1,171429,590000000000000},{2,85715,472000000000000},{3,60000,1180000000000000}},waves=4,refreshTime=2,refreshNum=5,boss={6,1200000,4720000000000000},re={g={{r1=4727,index=1}}},serverreward={gjwf_r1=4727}},   --
        {level="2,9,8",monsterspool={{1,171429,600000000000000},{2,85715,480000000000000},{3,60000,1200000000000000}},waves=4,refreshTime=2,refreshNum=5,boss={6,1200000,4800000000000000},re={g={{r1=4781,index=1}}},serverreward={gjwf_r1=4781}},   --
        {level="2,9,9",monsterspool={{1,171429,600000000000000},{2,85715,480000000000000},{3,60000,1200000000000000}},waves=4,refreshTime=2,refreshNum=5,boss={6,1200000,4800000000000000},re={g={{r1=4834,index=1}}},serverreward={gjwf_r1=4834}},   --
        {level="2,9,10",monsterspool={{1,171429,610000000000000},{2,85715,488000000000000},{3,60000,1220000000000000}},waves=4,refreshTime=2,refreshNum=5,boss={6,1200000,4880000000000000},re={g={{r1=4888,index=1}}},serverreward={gjwf_r1=4888}},   --
        {level="2,10,1",monsterspool={{1,171429,820000000000000},{2,85715,656000000000000},{3,60000,1640000000000000}},waves=4,refreshTime=2,refreshNum=5,boss={6,1200000,6560000000000000},re={g={{r1=4944,index=1}}},serverreward={gjwf_r1=4944}},   --
        {level="2,10,2",monsterspool={{1,185715,1000000000000000},{2,92858,800000000000000},{3,65000,2000000000000000}},waves=4,refreshTime=2,refreshNum=5,boss={6,1300000,8000000000000000},re={g={{r1=5000,index=1}}},serverreward={gjwf_r1=5000}},   --
        {level="2,10,3",monsterspool={{1,185715,1200000000000000},{2,92858,960000000000000},{3,65000,2400000000000000}},waves=4,refreshTime=2,refreshNum=5,boss={6,1300000,9600000000000000},re={g={{r1=5057,index=1}}},serverreward={gjwf_r1=5057}},   --
        {level="2,10,4",monsterspool={{1,185715,1400000000000000},{2,92858,1120000000000000},{3,65000,2800000000000000}},waves=4,refreshTime=2,refreshNum=5,boss={6,1300000,11200000000000000},re={g={{r1=5113,index=1}}},serverreward={gjwf_r1=5113}},   --
        {level="2,10,5",monsterspool={{1,185715,1700000000000000},{2,92858,1360000000000000},{3,65000,3400000000000000}},waves=4,refreshTime=2,refreshNum=5,boss={6,1300000,13600000000000000},re={g={{r1=5169,index=1}}},serverreward={gjwf_r1=5169}},   --
        {level="2,10,6",monsterspool={{1,185715,1900000000000000},{2,92858,1520000000000000},{3,65000,3800000000000000}},waves=4,refreshTime=2,refreshNum=5,boss={6,1300000,15200000000000000},re={g={{r1=5225,index=1}}},serverreward={gjwf_r1=5225}},   --
        {level="2,10,7",monsterspool={{1,185715,2100000000000000},{2,92858,1680000000000000},{3,65000,4200000000000000}},waves=4,refreshTime=2,refreshNum=5,boss={6,1300000,16800000000000000},re={g={{r1=5281,index=1}}},serverreward={gjwf_r1=5281}},   --
        {level="2,10,8",monsterspool={{1,185715,2300000000000000},{2,92858,1840000000000000},{3,65000,4600000000000000}},waves=4,refreshTime=2,refreshNum=5,boss={6,1300000,18400000000000000},re={g={{r1=5338,index=1}}},serverreward={gjwf_r1=5338}},   --
        {level="2,10,9",monsterspool={{1,185715,2500000000000000},{2,92858,2000000000000000},{3,65000,5000000000000000}},waves=4,refreshTime=2,refreshNum=5,boss={6,1300000,20000000000000000},re={g={{r1=5394,index=1}}},serverreward={gjwf_r1=5394}},   --
        {level="2,10,10",monsterspool={{1,185715,2700000000000000},{2,92858,2160000000000000},{3,65000,5400000000000000}},waves=4,refreshTime=2,refreshNum=5,boss={6,1300000,21600000000000000},re={g={{r1=5450,index=1}}},serverreward={gjwf_r1=5450}},   --
        {level="3,1,1",monsterspool={{1,185715,2800000000000000},{2,92858,2240000000000000},{3,65000,5600000000000000}},waves=4,refreshTime=2,refreshNum=5,boss={6,1300000,22400000000000000},re={g={{r1=5509,index=1}}},serverreward={gjwf_r1=5509}},   --
        {level="3,1,2",monsterspool={{1,185715,2800000000000000},{2,92858,2240000000000000},{3,65000,5600000000000000}},waves=4,refreshTime=2,refreshNum=5,boss={6,1300000,22400000000000000},re={g={{r1=5568,index=1}}},serverreward={gjwf_r1=5568}},   --
        {level="3,1,3",monsterspool={{1,185715,2900000000000000},{2,92858,2320000000000000},{3,65000,5800000000000000}},waves=4,refreshTime=2,refreshNum=5,boss={6,1300000,23200000000000000},re={g={{r1=5628,index=1}}},serverreward={gjwf_r1=5628}},   --
        {level="3,1,4",monsterspool={{1,185715,2900000000000000},{2,92858,2320000000000000},{3,65000,5800000000000000}},waves=4,refreshTime=2,refreshNum=5,boss={6,1300000,23200000000000000},re={g={{r1=5687,index=1}}},serverreward={gjwf_r1=5687}},   --
        {level="3,1,5",monsterspool={{1,185715,3000000000000000},{2,92858,2400000000000000},{3,65000,6000000000000000}},waves=4,refreshTime=2,refreshNum=5,boss={6,1300000,24000000000000000},re={g={{r1=5746,index=1}}},serverreward={gjwf_r1=5746}},   --
        {level="3,1,6",monsterspool={{1,185715,3000000000000000},{2,92858,2400000000000000},{3,65000,6000000000000000}},waves=4,refreshTime=2,refreshNum=5,boss={6,1300000,24000000000000000},re={g={{r1=5805,index=1}}},serverreward={gjwf_r1=5805}},   --
        {level="3,1,7",monsterspool={{1,185715,3100000000000000},{2,92858,2480000000000000},{3,65000,6200000000000000}},waves=4,refreshTime=2,refreshNum=5,boss={6,1300000,24800000000000000},re={g={{r1=5864,index=1}}},serverreward={gjwf_r1=5864}},   --
        {level="3,1,8",monsterspool={{1,185715,3100000000000000},{2,92858,2480000000000000},{3,65000,6200000000000000}},waves=4,refreshTime=2,refreshNum=5,boss={6,1300000,24800000000000000},re={g={{r1=5924,index=1}}},serverreward={gjwf_r1=5924}},   --
        {level="3,1,9",monsterspool={{1,185715,3200000000000000},{2,92858,2560000000000000},{3,65000,6400000000000000}},waves=4,refreshTime=2,refreshNum=5,boss={6,1300000,25600000000000000},re={g={{r1=5983,index=1}}},serverreward={gjwf_r1=5983}},   --
        {level="3,1,10",monsterspool={{1,185715,3200000000000000},{2,92858,2560000000000000},{3,65000,6400000000000000}},waves=4,refreshTime=2,refreshNum=5,boss={6,1300000,25600000000000000},re={g={{r1=6042,index=1}}},serverreward={gjwf_r1=6042}},   --
        {level="3,2,1",monsterspool={{1,185715,4700000000000000},{2,92858,3760000000000000},{3,65000,9400000000000000}},waves=4,refreshTime=2,refreshNum=5,boss={6,1300000,37600000000000000},re={g={{r1=6104,index=1}}},serverreward={gjwf_r1=6104}},   --
        {level="3,2,2",monsterspool={{1,185715,6200000000000000},{2,92858,4960000000000000},{3,65000,12400000000000000}},waves=4,refreshTime=2,refreshNum=5,boss={6,1300000,49600000000000000},re={g={{r1=6165,index=1}}},serverreward={gjwf_r1=6165}},   --
        {level="3,2,3",monsterspool={{1,185715,7700000000000000},{2,92858,6160000000000000},{3,65000,15400000000000000}},waves=4,refreshTime=2,refreshNum=5,boss={6,1300000,61600000000000000},re={g={{r1=6227,index=1}}},serverreward={gjwf_r1=6227}},   --
        {level="3,2,4",monsterspool={{1,185715,9200000000000000},{2,92858,7360000000000000},{3,65000,18400000000000000}},waves=4,refreshTime=2,refreshNum=5,boss={6,1300000,73600000000000000},re={g={{r1=6288,index=1}}},serverreward={gjwf_r1=6288}},   --
        {level="3,2,5",monsterspool={{1,185715,11000000000000000},{2,92858,8800000000000000},{3,65000,22000000000000000}},waves=4,refreshTime=2,refreshNum=5,boss={6,1300000,88000000000000000},re={g={{r1=6350,index=1}}},serverreward={gjwf_r1=6350}},   --
        {level="3,2,6",monsterspool={{1,200000,12000000000000000},{2,100000,9600000000000000},{3,70000,24000000000000000}},waves=4,refreshTime=2,refreshNum=5,boss={6,1400000,96000000000000000},re={g={{r1=6412,index=1}}},serverreward={gjwf_r1=6412}},   --
        {level="3,2,7",monsterspool={{1,200000,14000000000000000},{2,100000,11200000000000000},{3,70000,28000000000000000}},waves=4,refreshTime=2,refreshNum=5,boss={6,1400000,112000000000000000},re={g={{r1=6473,index=1}}},serverreward={gjwf_r1=6473}},   --
        {level="3,2,8",monsterspool={{1,200000,15000000000000000},{2,100000,12000000000000000},{3,70000,30000000000000000}},waves=4,refreshTime=2,refreshNum=5,boss={6,1400000,120000000000000000},re={g={{r1=6535,index=1}}},serverreward={gjwf_r1=6535}},   --
        {level="3,2,9",monsterspool={{1,200000,17000000000000000},{2,100000,13600000000000000},{3,70000,34000000000000000}},waves=4,refreshTime=2,refreshNum=5,boss={6,1400000,136000000000000000},re={g={{r1=6596,index=1}}},serverreward={gjwf_r1=6596}},   --
        {level="3,2,10",monsterspool={{1,200000,18000000000000000},{2,100000,14400000000000000},{3,70000,36000000000000000}},waves=4,refreshTime=2,refreshNum=5,boss={6,1400000,144000000000000000},re={g={{r1=6658,index=1}}},serverreward={gjwf_r1=6658}},   --
        {level="3,3,1",monsterspool={{1,200000,19000000000000000},{2,100000,15200000000000000},{3,70000,38000000000000000}},waves=4,refreshTime=2,refreshNum=5,boss={6,1400000,152000000000000000},re={g={{r1=6722,index=1}}},serverreward={gjwf_r1=6722}},   --
        {level="3,3,2",monsterspool={{1,200000,19000000000000000},{2,100000,15200000000000000},{3,70000,38000000000000000}},waves=4,refreshTime=2,refreshNum=5,boss={6,1400000,152000000000000000},re={g={{r1=6787,index=1}}},serverreward={gjwf_r1=6787}},   --
        {level="3,3,3",monsterspool={{1,200000,19000000000000000},{2,100000,15200000000000000},{3,70000,38000000000000000}},waves=4,refreshTime=2,refreshNum=5,boss={6,1400000,152000000000000000},re={g={{r1=6851,index=1}}},serverreward={gjwf_r1=6851}},   --
        {level="3,3,4",monsterspool={{1,200000,19000000000000000},{2,100000,15200000000000000},{3,70000,38000000000000000}},waves=4,refreshTime=2,refreshNum=5,boss={6,1400000,152000000000000000},re={g={{r1=6916,index=1}}},serverreward={gjwf_r1=6916}},   --
        {level="3,3,5",monsterspool={{1,200000,20000000000000000},{2,100000,16000000000000000},{3,70000,40000000000000000}},waves=4,refreshTime=2,refreshNum=5,boss={6,1400000,160000000000000000},re={g={{r1=6980,index=1}}},serverreward={gjwf_r1=6980}},   --
        {level="3,3,6",monsterspool={{1,200000,20000000000000000},{2,100000,16000000000000000},{3,70000,40000000000000000}},waves=4,refreshTime=2,refreshNum=5,boss={6,1400000,160000000000000000},re={g={{r1=7044,index=1}}},serverreward={gjwf_r1=7044}},   --
        {level="3,3,7",monsterspool={{1,200000,20000000000000000},{2,100000,16000000000000000},{3,70000,40000000000000000}},waves=4,refreshTime=2,refreshNum=5,boss={6,1400000,160000000000000000},re={g={{r1=7109,index=1}}},serverreward={gjwf_r1=7109}},   --
        {level="3,3,8",monsterspool={{1,200000,20000000000000000},{2,100000,16000000000000000},{3,70000,40000000000000000}},waves=4,refreshTime=2,refreshNum=5,boss={6,1400000,160000000000000000},re={g={{r1=7173,index=1}}},serverreward={gjwf_r1=7173}},   --
        {level="3,3,9",monsterspool={{1,200000,21000000000000000},{2,100000,16800000000000000},{3,70000,42000000000000000}},waves=4,refreshTime=2,refreshNum=5,boss={6,1400000,168000000000000000},re={g={{r1=7238,index=1}}},serverreward={gjwf_r1=7238}},   --
        {level="3,3,10",monsterspool={{1,200000,21000000000000000},{2,100000,16800000000000000},{3,70000,42000000000000000}},waves=4,refreshTime=2,refreshNum=5,boss={6,1400000,168000000000000000},re={g={{r1=7302,index=1}}},serverreward={gjwf_r1=7302}},   --
        {level="3,4,1",monsterspool={{1,200000,21000000000000000},{2,100000,16800000000000000},{3,70000,42000000000000000}},waves=4,refreshTime=2,refreshNum=5,boss={6,1400000,168000000000000000},re={g={{r1=7369,index=1}}},serverreward={gjwf_r1=7369}},   --
        {level="3,4,2",monsterspool={{1,200000,21000000000000000},{2,100000,16800000000000000},{3,70000,42000000000000000}},waves=4,refreshTime=2,refreshNum=5,boss={6,1400000,168000000000000000},re={g={{r1=7436,index=1}}},serverreward={gjwf_r1=7436}},   --
        {level="3,4,3",monsterspool={{1,200000,22000000000000000},{2,100000,17600000000000000},{3,70000,44000000000000000}},waves=4,refreshTime=2,refreshNum=5,boss={6,1400000,176000000000000000},re={g={{r1=7504,index=1}}},serverreward={gjwf_r1=7504}},   --
        {level="3,4,4",monsterspool={{1,200000,22000000000000000},{2,100000,17600000000000000},{3,70000,44000000000000000}},waves=4,refreshTime=2,refreshNum=5,boss={6,1400000,176000000000000000},re={g={{r1=7571,index=1}}},serverreward={gjwf_r1=7571}},   --
        {level="3,4,5",monsterspool={{1,200000,22000000000000000},{2,100000,17600000000000000},{3,70000,44000000000000000}},waves=4,refreshTime=2,refreshNum=5,boss={6,1400000,176000000000000000},re={g={{r1=7638,index=1}}},serverreward={gjwf_r1=7638}},   --
        {level="3,4,6",monsterspool={{1,200000,23000000000000000},{2,100000,18400000000000000},{3,70000,46000000000000000}},waves=4,refreshTime=2,refreshNum=5,boss={6,1400000,184000000000000000},re={g={{r1=7705,index=1}}},serverreward={gjwf_r1=7705}},   --
        {level="3,4,7",monsterspool={{1,200000,23000000000000000},{2,100000,18400000000000000},{3,70000,46000000000000000}},waves=4,refreshTime=2,refreshNum=5,boss={6,1400000,184000000000000000},re={g={{r1=7772,index=1}}},serverreward={gjwf_r1=7772}},   --
        {level="3,4,8",monsterspool={{1,200000,23000000000000000},{2,100000,18400000000000000},{3,70000,46000000000000000}},waves=4,refreshTime=2,refreshNum=5,boss={6,1400000,184000000000000000},re={g={{r1=7840,index=1}}},serverreward={gjwf_r1=7840}},   --
        {level="3,4,9",monsterspool={{1,200000,23000000000000000},{2,100000,18400000000000000},{3,70000,46000000000000000}},waves=4,refreshTime=2,refreshNum=5,boss={6,1400000,184000000000000000},re={g={{r1=7907,index=1}}},serverreward={gjwf_r1=7907}},   --
        {level="3,4,10",monsterspool={{1,214286,24000000000000000},{2,107143,19200000000000000},{3,75000,48000000000000000}},waves=4,refreshTime=2,refreshNum=5,boss={6,1500000,192000000000000000},re={g={{r1=7974,index=1}}},serverreward={gjwf_r1=7974}},   --
        {level="3,5,1",monsterspool={{1,214286,24000000000000000},{2,107143,19200000000000000},{3,75000,48000000000000000}},waves=4,refreshTime=2,refreshNum=5,boss={6,1500000,192000000000000000},re={g={{r1=8044,index=1}}},serverreward={gjwf_r1=8044}},   --
        {level="3,5,2",monsterspool={{1,214286,24000000000000000},{2,107143,19200000000000000},{3,75000,48000000000000000}},waves=4,refreshTime=2,refreshNum=5,boss={6,1500000,192000000000000000},re={g={{r1=8113,index=1}}},serverreward={gjwf_r1=8113}},   --
        {level="3,5,3",monsterspool={{1,214286,25000000000000000},{2,107143,20000000000000000},{3,75000,50000000000000000}},waves=4,refreshTime=2,refreshNum=5,boss={6,1500000,200000000000000000},re={g={{r1=8183,index=1}}},serverreward={gjwf_r1=8183}},   --
        {level="3,5,4",monsterspool={{1,214286,25000000000000000},{2,107143,20000000000000000},{3,75000,50000000000000000}},waves=4,refreshTime=2,refreshNum=5,boss={6,1500000,200000000000000000},re={g={{r1=8252,index=1}}},serverreward={gjwf_r1=8252}},   --
        {level="3,5,5",monsterspool={{1,214286,25000000000000000},{2,107143,20000000000000000},{3,75000,50000000000000000}},waves=4,refreshTime=2,refreshNum=5,boss={6,1500000,200000000000000000},re={g={{r1=8322,index=1}}},serverreward={gjwf_r1=8322}},   --
        {level="3,5,6",monsterspool={{1,214286,26000000000000000},{2,107143,20800000000000000},{3,75000,52000000000000000}},waves=4,refreshTime=2,refreshNum=5,boss={6,1500000,208000000000000000},re={g={{r1=8392,index=1}}},serverreward={gjwf_r1=8392}},   --
        {level="3,5,7",monsterspool={{1,214286,26000000000000000},{2,107143,20800000000000000},{3,75000,52000000000000000}},waves=4,refreshTime=2,refreshNum=5,boss={6,1500000,208000000000000000},re={g={{r1=8461,index=1}}},serverreward={gjwf_r1=8461}},   --
        {level="3,5,8",monsterspool={{1,214286,26000000000000000},{2,107143,20800000000000000},{3,75000,52000000000000000}},waves=4,refreshTime=2,refreshNum=5,boss={6,1500000,208000000000000000},re={g={{r1=8531,index=1}}},serverreward={gjwf_r1=8531}},   --
        {level="3,5,9",monsterspool={{1,214286,27000000000000000},{2,107143,21600000000000000},{3,75000,54000000000000000}},waves=4,refreshTime=2,refreshNum=5,boss={6,1500000,216000000000000000},re={g={{r1=8600,index=1}}},serverreward={gjwf_r1=8600}},   --
        {level="3,5,10",monsterspool={{1,214286,27000000000000000},{2,107143,21600000000000000},{3,75000,54000000000000000}},waves=4,refreshTime=2,refreshNum=5,boss={6,1500000,216000000000000000},re={g={{r1=8670,index=1}}},serverreward={gjwf_r1=8670}},   --
        {level="3,6,1",monsterspool={{1,214286,40000000000000000},{2,107143,32000000000000000},{3,75000,80000000000000000}},waves=4,refreshTime=2,refreshNum=5,boss={6,1500000,320000000000000000},re={g={{r1=8742,index=1}}},serverreward={gjwf_r1=8742}},   --
        {level="3,6,2",monsterspool={{1,214286,54000000000000000},{2,107143,43200000000000000},{3,75000,108000000000000000}},waves=4,refreshTime=2,refreshNum=5,boss={6,1500000,432000000000000000},re={g={{r1=8814,index=1}}},serverreward={gjwf_r1=8814}},   --
        {level="3,6,3",monsterspool={{1,214286,67000000000000000},{2,107143,53600000000000000},{3,75000,134000000000000000}},waves=4,refreshTime=2,refreshNum=5,boss={6,1500000,536000000000000000},re={g={{r1=8887,index=1}}},serverreward={gjwf_r1=8887}},   --
        {level="3,6,4",monsterspool={{1,214286,81000000000000000},{2,107143,64800000000000000},{3,75000,162000000000000000}},waves=4,refreshTime=2,refreshNum=5,boss={6,1500000,648000000000000000},re={g={{r1=8959,index=1}}},serverreward={gjwf_r1=8959}},   --
        {level="3,6,5",monsterspool={{1,214286,94000000000000000},{2,107143,75200000000000000},{3,75000,188000000000000000}},waves=4,refreshTime=2,refreshNum=5,boss={6,1500000,752000000000000000},re={g={{r1=9031,index=1}}},serverreward={gjwf_r1=9031}},   --
        {level="3,6,6",monsterspool={{1,214286,110000000000000000},{2,107143,88000000000000000},{3,75000,220000000000000000}},waves=4,refreshTime=2,refreshNum=5,boss={6,1500000,880000000000000000},re={g={{r1=9103,index=1}}},serverreward={gjwf_r1=9103}},   --
        {level="3,6,7",monsterspool={{1,214286,120000000000000000},{2,107143,96000000000000000},{3,75000,240000000000000000}},waves=4,refreshTime=2,refreshNum=5,boss={6,1500000,960000000000000000},re={g={{r1=9175,index=1}}},serverreward={gjwf_r1=9175}},   --
        {level="3,6,8",monsterspool={{1,214286,130000000000000000},{2,107143,104000000000000000},{3,75000,260000000000000000}},waves=4,refreshTime=2,refreshNum=5,boss={6,1500000,1040000000000000000},re={g={{r1=9248,index=1}}},serverreward={gjwf_r1=9248}},   --
        {level="3,6,9",monsterspool={{1,214286,150000000000000000},{2,107143,120000000000000000},{3,75000,300000000000000000}},waves=4,refreshTime=2,refreshNum=5,boss={6,1500000,1200000000000000000},re={g={{r1=9320,index=1}}},serverreward={gjwf_r1=9320}},   --
        {level="3,6,10",monsterspool={{1,214286,160000000000000000},{2,107143,128000000000000000},{3,75000,320000000000000000}},waves=4,refreshTime=2,refreshNum=5,boss={6,1500000,1280000000000000000},re={g={{r1=9392,index=1}}},serverreward={gjwf_r1=9392}},   --
        {level="3,7,1",monsterspool={{1,285715,170000000000000000},{2,142858,136000000000000000},{3,100000,340000000000000000}},waves=4,refreshTime=2,refreshNum=5,boss={6,2000000,1360000000000000000},re={g={{r1=9467,index=1}}},serverreward={gjwf_r1=9467}},   --
        {level="3,7,2",monsterspool={{1,371429,170000000000000000},{2,185715,136000000000000000},{3,130000,340000000000000000}},waves=4,refreshTime=2,refreshNum=5,boss={6,2600000,1360000000000000000},re={g={{r1=9542,index=1}}},serverreward={gjwf_r1=9542}},   --
        {level="3,7,3",monsterspool={{1,442858,180000000000000000},{2,221429,144000000000000000},{3,155000,360000000000000000}},waves=4,refreshTime=2,refreshNum=5,boss={6,3100000,1440000000000000000},re={g={{r1=9616,index=1}}},serverreward={gjwf_r1=9616}},   --
        {level="3,7,4",monsterspool={{1,514286,180000000000000000},{2,257143,144000000000000000},{3,180000,360000000000000000}},waves=4,refreshTime=2,refreshNum=5,boss={6,3600000,1440000000000000000},re={g={{r1=9691,index=1}}},serverreward={gjwf_r1=9691}},   --
        {level="3,7,5",monsterspool={{1,585715,190000000000000000},{2,292858,152000000000000000},{3,205000,380000000000000000}},waves=4,refreshTime=2,refreshNum=5,boss={6,4100000,1520000000000000000},re={g={{r1=9766,index=1}}},serverreward={gjwf_r1=9766}},   --
        {level="3,7,6",monsterspool={{1,657143,190000000000000000},{2,328572,152000000000000000},{3,230000,380000000000000000}},waves=4,refreshTime=2,refreshNum=5,boss={6,4600000,1520000000000000000},re={g={{r1=9841,index=1}}},serverreward={gjwf_r1=9841}},   --
        {level="3,7,7",monsterspool={{1,728572,200000000000000000},{2,364286,160000000000000000},{3,255000,400000000000000000}},waves=4,refreshTime=2,refreshNum=5,boss={6,5100000,1600000000000000000},re={g={{r1=9916,index=1}}},serverreward={gjwf_r1=9916}},   --
        {level="3,7,8",monsterspool={{1,814286,200000000000000000},{2,407143,160000000000000000},{3,285000,400000000000000000}},waves=4,refreshTime=2,refreshNum=5,boss={6,5700000,1600000000000000000},re={g={{r1=9990,index=1}}},serverreward={gjwf_r1=9990}},   --
        {level="3,7,9",monsterspool={{1,885715,210000000000000000},{2,442858,168000000000000000},{3,310000,420000000000000000}},waves=4,refreshTime=2,refreshNum=5,boss={6,6200000,1680000000000000000},re={g={{r1=10065,index=1}}},serverreward={gjwf_r1=10065}},   --
        {level="3,7,10",monsterspool={{1,957143,210000000000000000},{2,478572,168000000000000000},{3,335000,420000000000000000}},waves=4,refreshTime=2,refreshNum=5,boss={6,6700000,1680000000000000000},re={g={{r1=10140,index=1}}},serverreward={gjwf_r1=10140}},   --
        {level="3,8,1",monsterspool={{1,957143,220000000000000000},{2,478572,176000000000000000},{3,335000,440000000000000000}},waves=4,refreshTime=2,refreshNum=5,boss={6,6700000,1760000000000000000},re={g={{r1=10217,index=1}}},serverreward={gjwf_r1=10217}},   --
        {level="3,8,2",monsterspool={{1,957143,230000000000000000},{2,478572,184000000000000000},{3,335000,460000000000000000}},waves=4,refreshTime=2,refreshNum=5,boss={6,6700000,1840000000000000000},re={g={{r1=10294,index=1}}},serverreward={gjwf_r1=10294}},   --
        {level="3,8,3",monsterspool={{1,957143,230000000000000000},{2,478572,184000000000000000},{3,335000,460000000000000000}},waves=4,refreshTime=2,refreshNum=5,boss={6,6700000,1840000000000000000},re={g={{r1=10372,index=1}}},serverreward={gjwf_r1=10372}},   --
        {level="3,8,4",monsterspool={{1,971429,240000000000000000},{2,485715,192000000000000000},{3,340000,480000000000000000}},waves=4,refreshTime=2,refreshNum=5,boss={6,6800000,1920000000000000000},re={g={{r1=10449,index=1}}},serverreward={gjwf_r1=10449}},   --
        {level="3,8,5",monsterspool={{1,971429,250000000000000000},{2,485715,200000000000000000},{3,340000,500000000000000000}},waves=4,refreshTime=2,refreshNum=5,boss={6,6800000,2000000000000000000},re={g={{r1=10526,index=1}}},serverreward={gjwf_r1=10526}},   --
        {level="3,8,6",monsterspool={{1,971429,260000000000000000},{2,485715,208000000000000000},{3,340000,520000000000000000}},waves=4,refreshTime=2,refreshNum=5,boss={6,6800000,2080000000000000000},re={g={{r1=10603,index=1}}},serverreward={gjwf_r1=10603}},   --
        {level="3,8,7",monsterspool={{1,971429,260000000000000000},{2,485715,208000000000000000},{3,340000,520000000000000000}},waves=4,refreshTime=2,refreshNum=5,boss={6,6800000,2080000000000000000},re={g={{r1=10680,index=1}}},serverreward={gjwf_r1=10680}},   --
        {level="3,8,8",monsterspool={{1,971429,270000000000000000},{2,485715,216000000000000000},{3,340000,540000000000000000}},waves=4,refreshTime=2,refreshNum=5,boss={6,6800000,2160000000000000000},re={g={{r1=10758,index=1}}},serverreward={gjwf_r1=10758}},   --
        {level="3,8,9",monsterspool={{1,971429,280000000000000000},{2,485715,224000000000000000},{3,340000,560000000000000000}},waves=4,refreshTime=2,refreshNum=5,boss={6,6800000,2240000000000000000},re={g={{r1=10835,index=1}}},serverreward={gjwf_r1=10835}},   --
        {level="3,8,10",monsterspool={{1,971429,280000000000000000},{2,485715,224000000000000000},{3,340000,560000000000000000}},waves=4,refreshTime=2,refreshNum=5,boss={6,6800000,2240000000000000000},re={g={{r1=10912,index=1}}},serverreward={gjwf_r1=10912}},   --
        {level="3,9,1",monsterspool={{1,985715,290000000000000000},{2,492858,232000000000000000},{3,345000,580000000000000000}},waves=4,refreshTime=2,refreshNum=5,boss={6,6900000,2320000000000000000},re={g={{r1=10992,index=1}}},serverreward={gjwf_r1=10992}},   --
        {level="3,9,2",monsterspool={{1,985715,300000000000000000},{2,492858,240000000000000000},{3,345000,600000000000000000}},waves=4,refreshTime=2,refreshNum=5,boss={6,6900000,2400000000000000000},re={g={{r1=11072,index=1}}},serverreward={gjwf_r1=11072}},   --
        {level="3,9,3",monsterspool={{1,985715,310000000000000000},{2,492858,248000000000000000},{3,345000,620000000000000000}},waves=4,refreshTime=2,refreshNum=5,boss={6,6900000,2480000000000000000},re={g={{r1=11152,index=1}}},serverreward={gjwf_r1=11152}},   --
        {level="3,9,4",monsterspool={{1,985715,320000000000000000},{2,492858,256000000000000000},{3,345000,640000000000000000}},waves=4,refreshTime=2,refreshNum=5,boss={6,6900000,2560000000000000000},re={g={{r1=11232,index=1}}},serverreward={gjwf_r1=11232}},   --
        {level="3,9,5",monsterspool={{1,985715,320000000000000000},{2,492858,256000000000000000},{3,345000,640000000000000000}},waves=4,refreshTime=2,refreshNum=5,boss={6,6900000,2560000000000000000},re={g={{r1=11312,index=1}}},serverreward={gjwf_r1=11312}},   --
        {level="3,9,6",monsterspool={{1,985715,330000000000000000},{2,492858,264000000000000000},{3,345000,660000000000000000}},waves=4,refreshTime=2,refreshNum=5,boss={6,6900000,2640000000000000000},re={g={{r1=11392,index=1}}},serverreward={gjwf_r1=11392}},   --
        {level="3,9,7",monsterspool={{1,985715,340000000000000000},{2,492858,272000000000000000},{3,345000,680000000000000000}},waves=4,refreshTime=2,refreshNum=5,boss={6,6900000,2720000000000000000},re={g={{r1=11472,index=1}}},serverreward={gjwf_r1=11472}},   --
        {level="3,9,8",monsterspool={{1,1000000,350000000000000000},{2,500000,280000000000000000},{3,350000,700000000000000000}},waves=4,refreshTime=2,refreshNum=5,boss={6,7000000,2800000000000000000},re={g={{r1=11552,index=1}}},serverreward={gjwf_r1=11552}},   --
        {level="3,9,9",monsterspool={{1,1000000,360000000000000000},{2,500000,288000000000000000},{3,350000,720000000000000000}},waves=4,refreshTime=2,refreshNum=5,boss={6,7000000,2880000000000000000},re={g={{r1=11632,index=1}}},serverreward={gjwf_r1=11632}},   --
        {level="3,9,10",monsterspool={{1,1000000,360000000000000000},{2,500000,288000000000000000},{3,350000,720000000000000000}},waves=4,refreshTime=2,refreshNum=5,boss={6,7000000,2880000000000000000},re={g={{r1=11712,index=1}}},serverreward={gjwf_r1=11712}},   --
        {level="3,10,1",monsterspool={{1,1000000,380000000000000000},{2,500000,304000000000000000},{3,350000,760000000000000000}},waves=4,refreshTime=2,refreshNum=5,boss={6,7000000,3040000000000000000},re={g={{r1=11794,index=1}}},serverreward={gjwf_r1=11794}},   --
        {level="3,10,2",monsterspool={{1,1000000,390000000000000000},{2,500000,312000000000000000},{3,350000,780000000000000000}},waves=4,refreshTime=2,refreshNum=5,boss={6,7000000,3120000000000000000},re={g={{r1=11876,index=1}}},serverreward={gjwf_r1=11876}},   --
        {level="3,10,3",monsterspool={{1,1000000,400000000000000000},{2,500000,320000000000000000},{3,350000,800000000000000000}},waves=4,refreshTime=2,refreshNum=5,boss={6,7000000,3200000000000000000},re={g={{r1=11959,index=1}}},serverreward={gjwf_r1=11959}},   --
        {level="3,10,4",monsterspool={{1,1000000,410000000000000000},{2,500000,328000000000000000},{3,350000,820000000000000000}},waves=4,refreshTime=2,refreshNum=5,boss={6,7000000,3280000000000000000},re={g={{r1=12041,index=1}}},serverreward={gjwf_r1=12041}},   --
        {level="3,10,5",monsterspool={{1,1014286,420000000000000000},{2,507143,336000000000000000},{3,355000,840000000000000000}},waves=4,refreshTime=2,refreshNum=5,boss={6,7100000,3360000000000000000},re={g={{r1=12123,index=1}}},serverreward={gjwf_r1=12123}},   --
        {level="3,10,6",monsterspool={{1,1014286,430000000000000000},{2,507143,344000000000000000},{3,355000,860000000000000000}},waves=4,refreshTime=2,refreshNum=5,boss={6,7100000,3440000000000000000},re={g={{r1=12205,index=1}}},serverreward={gjwf_r1=12205}},   --
        {level="3,10,7",monsterspool={{1,1014286,440000000000000000},{2,507143,352000000000000000},{3,355000,880000000000000000}},waves=4,refreshTime=2,refreshNum=5,boss={6,7100000,3520000000000000000},re={g={{r1=12287,index=1}}},serverreward={gjwf_r1=12287}},   --
        {level="3,10,8",monsterspool={{1,1014286,450000000000000000},{2,507143,360000000000000000},{3,355000,900000000000000000}},waves=4,refreshTime=2,refreshNum=5,boss={6,7100000,3600000000000000000},re={g={{r1=12370,index=1}}},serverreward={gjwf_r1=12370}},   --
        {level="3,10,9",monsterspool={{1,1014286,470000000000000000},{2,507143,376000000000000000},{3,355000,940000000000000000}},waves=4,refreshTime=2,refreshNum=5,boss={6,7100000,3760000000000000000},re={g={{r1=12452,index=1}}},serverreward={gjwf_r1=12452}},   --
        {level="3,10,10",monsterspool={{1,1014286,480000000000000000},{2,507143,384000000000000000},{3,355000,960000000000000000}},waves=4,refreshTime=2,refreshNum=5,boss={6,7100000,3840000000000000000},re={g={{r1=12534,index=1}}},serverreward={gjwf_r1=12534}},   --
        {level="4,1,1",monsterspool={{1,1014286,710000000000000000},{2,507143,568000000000000000},{3,355000,1420000000000000000}},waves=4,refreshTime=2,refreshNum=5,boss={6,7100000,5680000000000000000},re={g={{r1=12619,index=1}}},serverreward={gjwf_r1=12619}},   --
        {level="4,1,2",monsterspool={{1,1028572,940000000000000000},{2,514286,752000000000000000},{3,360000,1880000000000000000}},waves=4,refreshTime=2,refreshNum=5,boss={6,7200000,7520000000000000000},re={g={{r1=12704,index=1}}},serverreward={gjwf_r1=12704}},   --
        {level="4,1,3",monsterspool={{1,1028572,1200000000000000000},{2,514286,960000000000000000},{3,360000,2400000000000000000}},waves=4,refreshTime=2,refreshNum=5,boss={6,7200000,9600000000000000000},re={g={{r1=12788,index=1}}},serverreward={gjwf_r1=12788}},   --
        {level="4,1,4",monsterspool={{1,1028572,1400000000000000000},{2,514286,1120000000000000000},{3,360000,2800000000000000000}},waves=4,refreshTime=2,refreshNum=5,boss={6,7200000,11200000000000000000},re={g={{r1=12873,index=1}}},serverreward={gjwf_r1=12873}},   --
        {level="4,1,5",monsterspool={{1,1028572,1600000000000000000},{2,514286,1280000000000000000},{3,360000,3200000000000000000}},waves=4,refreshTime=2,refreshNum=5,boss={6,7200000,12800000000000000000},re={g={{r1=12958,index=1}}},serverreward={gjwf_r1=12958}},   --
        {level="4,1,6",monsterspool={{1,1028572,1900000000000000000},{2,514286,1520000000000000000},{3,360000,3800000000000000000}},waves=4,refreshTime=2,refreshNum=5,boss={6,7200000,15200000000000000000},re={g={{r1=13043,index=1}}},serverreward={gjwf_r1=13043}},   --
        {level="4,1,7",monsterspool={{1,1028572,2100000000000000000},{2,514286,1680000000000000000},{3,360000,4200000000000000000}},waves=4,refreshTime=2,refreshNum=5,boss={6,7200000,16800000000000000000},re={g={{r1=13128,index=1}}},serverreward={gjwf_r1=13128}},   --
        {level="4,1,8",monsterspool={{1,1028572,2300000000000000000},{2,514286,1840000000000000000},{3,360000,4600000000000000000}},waves=4,refreshTime=2,refreshNum=5,boss={6,7200000,18400000000000000000},re={g={{r1=13212,index=1}}},serverreward={gjwf_r1=13212}},   --
        {level="4,1,9",monsterspool={{1,1028572,2600000000000000000},{2,514286,2080000000000000000},{3,360000,5200000000000000000}},waves=4,refreshTime=2,refreshNum=5,boss={6,7200000,20800000000000000000},re={g={{r1=13297,index=1}}},serverreward={gjwf_r1=13297}},   --
        {level="4,1,10",monsterspool={{1,1042858,2800000000000000000},{2,521429,2240000000000000000},{3,365000,5600000000000000000}},waves=4,refreshTime=2,refreshNum=5,boss={6,7300000,22400000000000000000},re={g={{r1=13382,index=1}}},serverreward={gjwf_r1=13382}},   --
        {level="4,2,1",monsterspool={{1,1042858,4200000000000000000},{2,521429,3360000000000000000},{3,365000,8400000000000000000}},waves=4,refreshTime=2,refreshNum=5,boss={6,7300000,33600000000000000000},re={g={{r1=13469,index=1}}},serverreward={gjwf_r1=13469}},   --
        {level="4,2,2",monsterspool={{1,1042858,5500000000000000000},{2,521429,4400000000000000000},{3,365000,11000000000000000000}},waves=4,refreshTime=2,refreshNum=5,boss={6,7300000,44000000000000000000},re={g={{r1=13556,index=1}}},serverreward={gjwf_r1=13556}},   --
        {level="4,2,3",monsterspool={{1,1042858,6900000000000000000},{2,521429,5520000000000000000},{3,365000,13800000000000000000}},waves=4,refreshTime=2,refreshNum=5,boss={6,7300000,55200000000000000000},re={g={{r1=13644,index=1}}},serverreward={gjwf_r1=13644}},   --
        {level="4,2,4",monsterspool={{1,1042858,8200000000000000000},{2,521429,6560000000000000000},{3,365000,16400000000000000000}},waves=4,refreshTime=2,refreshNum=5,boss={6,7300000,65600000000000000000},re={g={{r1=13731,index=1}}},serverreward={gjwf_r1=13731}},   --
        {level="4,2,5",monsterspool={{1,1042858,9600000000000000000},{2,521429,7680000000000000000},{3,365000,19200000000000000000}},waves=4,refreshTime=2,refreshNum=5,boss={6,7300000,76800000000000000000},re={g={{r1=13818,index=1}}},serverreward={gjwf_r1=13818}},   --
        {level="4,2,6",monsterspool={{1,1042858,10960000000000000000},{2,521429,8768000000000000000},{3,365000,21920000000000000000}},waves=4,refreshTime=2,refreshNum=5,boss={6,7300000,87680000000000000000},re={g={{r1=13905,index=1}}},serverreward={gjwf_r1=13905}},   --
        {level="4,2,7",monsterspool={{1,1057143,12300000000000000000},{2,528572,9840000000000000000},{3,370000,24600000000000000000}},waves=4,refreshTime=2,refreshNum=5,boss={6,7400000,98400000000000000000},re={g={{r1=13992,index=1}}},serverreward={gjwf_r1=13992}},   --
        {level="4,2,8",monsterspool={{1,1057143,13700000000000000000},{2,528572,10960000000000000000},{3,370000,27400000000000000000}},waves=4,refreshTime=2,refreshNum=5,boss={6,7400000,109600000000000000000},re={g={{r1=14080,index=1}}},serverreward={gjwf_r1=14080}},   --
        {level="4,2,9",monsterspool={{1,1057143,15000000000000000000},{2,528572,12000000000000000000},{3,370000,30000000000000000000}},waves=4,refreshTime=2,refreshNum=5,boss={6,7400000,120000000000000000000},re={g={{r1=14167,index=1}}},serverreward={gjwf_r1=14167}},   --
        {level="4,2,10",monsterspool={{1,1057143,16400000000000000000},{2,528572,13120000000000000000},{3,370000,32800000000000000000}},waves=4,refreshTime=2,refreshNum=5,boss={6,7400000,131200000000000000000},re={g={{r1=14254,index=1}}},serverreward={gjwf_r1=14254}},   --
        {level="4,3,1",monsterspool={{1,1057143,24100000000000000000},{2,528572,19280000000000000000},{3,370000,48200000000000000000}},waves=4,refreshTime=2,refreshNum=5,boss={6,7400000,192800000000000000000},re={g={{r1=14344,index=1}}},serverreward={gjwf_r1=14344}},   --
        {level="4,3,2",monsterspool={{1,1057143,31900000000000000000},{2,528572,25520000000000000000},{3,370000,63800000000000000000}},waves=4,refreshTime=2,refreshNum=5,boss={6,7400000,255200000000000000000},re={g={{r1=14434,index=1}}},serverreward={gjwf_r1=14434}},   --
        {level="4,3,3",monsterspool={{1,1057143,39600000000000000000},{2,528572,31680000000000000000},{3,370000,79200000000000000000}},waves=4,refreshTime=2,refreshNum=5,boss={6,7400000,316800000000000000000},re={g={{r1=14523,index=1}}},serverreward={gjwf_r1=14523}},   --
        {level="4,3,4",monsterspool={{1,1057143,47400000000000000000},{2,528572,37920000000000000000},{3,370000,94800000000000000000}},waves=4,refreshTime=2,refreshNum=5,boss={6,7400000,379200000000000000000},re={g={{r1=14613,index=1}}},serverreward={gjwf_r1=14613}},   --
        {level="4,3,5",monsterspool={{1,1071429,55100000000000000000},{2,535715,44080000000000000000},{3,375000,110200000000000000000}},waves=4,refreshTime=2,refreshNum=5,boss={6,7500000,440800000000000000000},re={g={{r1=14703,index=1}}},serverreward={gjwf_r1=14703}},   --
        {level="4,3,6",monsterspool={{1,1071429,62900000000000000000},{2,535715,50320000000000000000},{3,375000,125800000000000000000}},waves=4,refreshTime=2,refreshNum=5,boss={6,7500000,503200000000000000000},re={g={{r1=14793,index=1}}},serverreward={gjwf_r1=14793}},   --
        {level="4,3,7",monsterspool={{1,1071429,70600000000000000000},{2,535715,56480000000000000000},{3,375000,141200000000000000000}},waves=4,refreshTime=2,refreshNum=5,boss={6,7500000,564800000000000000000},re={g={{r1=14883,index=1}}},serverreward={gjwf_r1=14883}},   --
        {level="4,3,8",monsterspool={{1,1071429,78400000000000000000},{2,535715,62720000000000000000},{3,375000,156800000000000000000}},waves=4,refreshTime=2,refreshNum=5,boss={6,7500000,627200000000000000000},re={g={{r1=14972,index=1}}},serverreward={gjwf_r1=14972}},   --
        {level="4,3,9",monsterspool={{1,1071429,86100000000000000000},{2,535715,68880000000000000000},{3,375000,172200000000000000000}},waves=4,refreshTime=2,refreshNum=5,boss={6,7500000,688800000000000000000},re={g={{r1=15062,index=1}}},serverreward={gjwf_r1=15062}},   --
        {level="4,3,10",monsterspool={{1,1071429,93900000000000000000},{2,535715,75120000000000000000},{3,375000,187800000000000000000}},waves=4,refreshTime=2,refreshNum=5,boss={6,7500000,751200000000000000000},re={g={{r1=15152,index=1}}},serverreward={gjwf_r1=15152}},   --
        {level="4,4,1",monsterspool={{1,1085715,94800000000000000000},{2,542858,75840000000000000000},{3,380000,189600000000000000000}},waves=4,refreshTime=2,refreshNum=5,boss={6,7600000,758400000000000000000},re={g={{r1=15162,index=1}}},serverreward={gjwf_r1=15162}},   --
        {level="4,4,2",monsterspool={{1,1100000,95800000000000000000},{2,550000,76640000000000000000},{3,385000,191600000000000000000}},waves=4,refreshTime=2,refreshNum=5,boss={6,7700000,766400000000000000000},re={g={{r1=15172,index=1}}},serverreward={gjwf_r1=15172}},   --
        {level="4,4,3",monsterspool={{1,1114286,96700000000000000000},{2,557143,77360000000000000000},{3,390000,193400000000000000000}},waves=4,refreshTime=2,refreshNum=5,boss={6,7800000,773600000000000000000},re={g={{r1=15182,index=1}}},serverreward={gjwf_r1=15182}},   --
        {level="4,4,4",monsterspool={{1,1114286,97700000000000000000},{2,557143,78160000000000000000},{3,390000,195400000000000000000}},waves=4,refreshTime=2,refreshNum=5,boss={6,7800000,781600000000000000000},re={g={{r1=15192,index=1}}},serverreward={gjwf_r1=15192}},   --
        {level="4,4,5",monsterspool={{1,1128572,98600000000000000000},{2,564286,78880000000000000000},{3,395000,197200000000000000000}},waves=4,refreshTime=2,refreshNum=5,boss={6,7900000,788800000000000000000},re={g={{r1=15202,index=1}}},serverreward={gjwf_r1=15202}},   --
        {level="4,4,6",monsterspool={{1,1142858,99500000000000000000},{2,571429,79600000000000000000},{3,400000,199000000000000000000}},waves=4,refreshTime=2,refreshNum=5,boss={6,8000000,796000000000000000000},re={g={{r1=15212,index=1}}},serverreward={gjwf_r1=15212}},   --
        {level="4,4,7",monsterspool={{1,1157143,100500000000000000000},{2,578572,80400000000000000000},{3,405000,201000000000000000000}},waves=4,refreshTime=2,refreshNum=5,boss={6,8100000,804000000000000000000},re={g={{r1=15222,index=1}}},serverreward={gjwf_r1=15222}},   --
        {level="4,4,8",monsterspool={{1,1157143,101400000000000000000},{2,578572,81120000000000000000},{3,405000,202800000000000000000}},waves=4,refreshTime=2,refreshNum=5,boss={6,8100000,811200000000000000000},re={g={{r1=15232,index=1}}},serverreward={gjwf_r1=15232}},   --
        {level="4,4,9",monsterspool={{1,1171429,102300000000000000000},{2,585715,81840000000000000000},{3,410000,204600000000000000000}},waves=4,refreshTime=2,refreshNum=5,boss={6,8200000,818400000000000000000},re={g={{r1=15242,index=1}}},serverreward={gjwf_r1=15242}},   --
        {level="4,4,10",monsterspool={{1,1185715,103280000000000000000},{2,592858,82624000000000000000},{3,415000,206560000000000000000}},waves=4,refreshTime=2,refreshNum=5,boss={6,8300000,826240000000000000000},re={g={{r1=15252,index=1}}},serverreward={gjwf_r1=15252}},   --
        {level="4,5,1",monsterspool={{1,1200000,104300000000000000000},{2,600000,83440000000000000000},{3,420000,208600000000000000000}},waves=4,refreshTime=2,refreshNum=5,boss={6,8400000,834400000000000000000},re={g={{r1=15262,index=1}}},serverreward={gjwf_r1=15262}},   --
        {level="4,5,2",monsterspool={{1,1200000,105400000000000000000},{2,600000,84320000000000000000},{3,420000,210800000000000000000}},waves=4,refreshTime=2,refreshNum=5,boss={6,8400000,843200000000000000000},re={g={{r1=15272,index=1}}},serverreward={gjwf_r1=15272}},   --
        {level="4,5,3",monsterspool={{1,1214286,106380000000000000000},{2,607143,85104000000000000000},{3,425000,212760000000000000000}},waves=4,refreshTime=2,refreshNum=5,boss={6,8500000,851040000000000000000},re={g={{r1=15282,index=1}}},serverreward={gjwf_r1=15282}},   --
        {level="4,5,4",monsterspool={{1,1228572,107400000000000000000},{2,614286,85920000000000000000},{3,430000,214800000000000000000}},waves=4,refreshTime=2,refreshNum=5,boss={6,8600000,859200000000000000000},re={g={{r1=15292,index=1}}},serverreward={gjwf_r1=15292}},   --
        {level="4,5,5",monsterspool={{1,1242858,108400000000000000000},{2,621429,86720000000000000000},{3,435000,216800000000000000000}},waves=4,refreshTime=2,refreshNum=5,boss={6,8700000,867200000000000000000},re={g={{r1=15302,index=1}}},serverreward={gjwf_r1=15302}},   --
        {level="4,5,6",monsterspool={{1,1257143,109480000000000000000},{2,628572,87584000000000000000},{3,440000,218960000000000000000}},waves=4,refreshTime=2,refreshNum=5,boss={6,8800000,875840000000000000000},re={g={{r1=15312,index=1}}},serverreward={gjwf_r1=15312}},   --
        {level="4,5,7",monsterspool={{1,1271429,110500000000000000000},{2,635715,88400000000000000000},{3,445000,221000000000000000000}},waves=4,refreshTime=2,refreshNum=5,boss={6,8900000,884000000000000000000},re={g={{r1=15322,index=1}}},serverreward={gjwf_r1=15322}},   --
        {level="4,5,8",monsterspool={{1,1271429,111500000000000000000},{2,635715,89200000000000000000},{3,445000,223000000000000000000}},waves=4,refreshTime=2,refreshNum=5,boss={6,8900000,892000000000000000000},re={g={{r1=15332,index=1}}},serverreward={gjwf_r1=15332}},   --
        {level="4,5,9",monsterspool={{1,1285715,112580000000000000000},{2,642858,90064000000000000000},{3,450000,225160000000000000000}},waves=4,refreshTime=2,refreshNum=5,boss={6,9000000,900640000000000000000},re={g={{r1=15342,index=1}}},serverreward={gjwf_r1=15342}},   --
        {level="4,5,10",monsterspool={{1,1300000,113600000000000000000},{2,650000,90880000000000000000},{3,455000,227200000000000000000}},waves=4,refreshTime=2,refreshNum=5,boss={6,9100000,908800000000000000000},re={g={{r1=15352,index=1}}},serverreward={gjwf_r1=15352}},   --
        {level="4,6,1",monsterspool={{1,1314286,114700000000000000000},{2,657143,91760000000000000000},{3,460000,229400000000000000000}},waves=4,refreshTime=2,refreshNum=5,boss={6,9200000,917600000000000000000},re={g={{r1=15362,index=1}}},serverreward={gjwf_r1=15362}},   --
        {level="4,6,2",monsterspool={{1,1328572,115900000000000000000},{2,664286,92720000000000000000},{3,465000,231800000000000000000}},waves=4,refreshTime=2,refreshNum=5,boss={6,9300000,927200000000000000000},re={g={{r1=15372,index=1}}},serverreward={gjwf_r1=15372}},   --
        {level="4,6,3",monsterspool={{1,1342858,117000000000000000000},{2,671429,93600000000000000000},{3,470000,234000000000000000000}},waves=4,refreshTime=2,refreshNum=5,boss={6,9400000,936000000000000000000},re={g={{r1=15382,index=1}}},serverreward={gjwf_r1=15382}},   --
        {level="4,6,4",monsterspool={{1,1357143,118160000000000000000},{2,678572,94528000000000000000},{3,475000,236320000000000000000}},waves=4,refreshTime=2,refreshNum=5,boss={6,9500000,945280000000000000000},re={g={{r1=15392,index=1}}},serverreward={gjwf_r1=15392}},   --
        {level="4,6,5",monsterspool={{1,1371429,119300000000000000000},{2,685715,95440000000000000000},{3,480000,238600000000000000000}},waves=4,refreshTime=2,refreshNum=5,boss={6,9600000,954400000000000000000},re={g={{r1=15402,index=1}}},serverreward={gjwf_r1=15402}},   --
        {level="4,6,6",monsterspool={{1,1385715,120400000000000000000},{2,692858,96320000000000000000},{3,485000,240800000000000000000}},waves=4,refreshTime=2,refreshNum=5,boss={6,9700000,963200000000000000000},re={g={{r1=15412,index=1}}},serverreward={gjwf_r1=15412}},   --
        {level="4,6,7",monsterspool={{1,1385715,121600000000000000000},{2,692858,97280000000000000000},{3,485000,243200000000000000000}},waves=4,refreshTime=2,refreshNum=5,boss={6,9700000,972800000000000000000},re={g={{r1=15422,index=1}}},serverreward={gjwf_r1=15422}},   --
        {level="4,6,8",monsterspool={{1,1400000,122700000000000000000},{2,700000,98160000000000000000},{3,490000,245400000000000000000}},waves=4,refreshTime=2,refreshNum=5,boss={6,9800000,981600000000000000000},re={g={{r1=15432,index=1}}},serverreward={gjwf_r1=15432}},   --
        {level="4,6,9",monsterspool={{1,1414286,123800000000000000000},{2,707143,99040000000000000000},{3,495000,247600000000000000000}},waves=4,refreshTime=2,refreshNum=5,boss={6,9900000,990400000000000000000},re={g={{r1=15442,index=1}}},serverreward={gjwf_r1=15442}},   --
        {level="4,6,10",monsterspool={{1,1428572,125000000000000000000},{2,714286,100000000000000000000},{3,500000,250000000000000000000}},waves=4,refreshTime=2,refreshNum=5,boss={6,10000000,1000000000000000000000},re={g={{r1=15452,index=1}}},serverreward={gjwf_r1=15452}},   --
        {level="4,7,1",monsterspool={{1,1428572,126200000000000000000},{2,714286,100960000000000000000},{3,500000,252400000000000000000}},waves=4,refreshTime=2,refreshNum=5,boss={6,10000000,1009600000000000000000},re={g={{r1=15462,index=1}}},serverreward={gjwf_r1=15462}},   --
        {level="4,7,2",monsterspool={{1,1428572,127500000000000000000},{2,714286,102000000000000000000},{3,500000,255000000000000000000}},waves=4,refreshTime=2,refreshNum=5,boss={6,10000000,1020000000000000000000},re={g={{r1=15472,index=1}}},serverreward={gjwf_r1=15472}},   --
        {level="4,7,3",monsterspool={{1,1428572,128700000000000000000},{2,714286,102960000000000000000},{3,500000,257400000000000000000}},waves=4,refreshTime=2,refreshNum=5,boss={6,10000000,1029600000000000000000},re={g={{r1=15482,index=1}}},serverreward={gjwf_r1=15482}},   --
        {level="4,7,4",monsterspool={{1,1428572,130000000000000000000},{2,714286,104000000000000000000},{3,500000,260000000000000000000}},waves=4,refreshTime=2,refreshNum=5,boss={6,10000000,1040000000000000000000},re={g={{r1=15492,index=1}}},serverreward={gjwf_r1=15492}},   --
        {level="4,7,5",monsterspool={{1,1571429,131220000000000000000},{2,785715,104976000000000000000},{3,550000,262440000000000000000}},waves=4,refreshTime=2,refreshNum=5,boss={6,11000000,1049760000000000000000},re={g={{r1=15502,index=1}}},serverreward={gjwf_r1=15502}},   --
        {level="4,7,6",monsterspool={{1,1571429,132500000000000000000},{2,785715,106000000000000000000},{3,550000,265000000000000000000}},waves=4,refreshTime=2,refreshNum=5,boss={6,11000000,1060000000000000000000},re={g={{r1=15512,index=1}}},serverreward={gjwf_r1=15512}},   --
        {level="4,7,7",monsterspool={{1,1571429,133700000000000000000},{2,785715,106960000000000000000},{3,550000,267400000000000000000}},waves=4,refreshTime=2,refreshNum=5,boss={6,11000000,1069600000000000000000},re={g={{r1=15522,index=1}}},serverreward={gjwf_r1=15522}},   --
        {level="4,7,8",monsterspool={{1,1571429,135000000000000000000},{2,785715,108000000000000000000},{3,550000,270000000000000000000}},waves=4,refreshTime=2,refreshNum=5,boss={6,11000000,1080000000000000000000},re={g={{r1=15532,index=1}}},serverreward={gjwf_r1=15532}},   --
        {level="4,7,9",monsterspool={{1,1571429,136200000000000000000},{2,785715,108960000000000000000},{3,550000,272400000000000000000}},waves=4,refreshTime=2,refreshNum=5,boss={6,11000000,1089600000000000000000},re={g={{r1=15542,index=1}}},serverreward={gjwf_r1=15542}},   --
        {level="4,7,10",monsterspool={{1,1571429,137470000000000000000},{2,785715,109976000000000000000},{3,550000,274940000000000000000}},waves=4,refreshTime=2,refreshNum=5,boss={6,11000000,1099760000000000000000},re={g={{r1=15552,index=1}}},serverreward={gjwf_r1=15552}},   --
        {level="4,8,1",monsterspool={{1,1571429,138800000000000000000},{2,785715,111040000000000000000},{3,550000,277600000000000000000}},waves=4,refreshTime=2,refreshNum=5,boss={6,11000000,1110400000000000000000},re={g={{r1=15562,index=1}}},serverreward={gjwf_r1=15562}},   --
        {level="4,8,2",monsterspool={{1,1571429,140200000000000000000},{2,785715,112160000000000000000},{3,550000,280400000000000000000}},waves=4,refreshTime=2,refreshNum=5,boss={6,11000000,1121600000000000000000},re={g={{r1=15572,index=1}}},serverreward={gjwf_r1=15572}},   --
        {level="4,8,3",monsterspool={{1,1571429,141600000000000000000},{2,785715,113280000000000000000},{3,550000,283200000000000000000}},waves=4,refreshTime=2,refreshNum=5,boss={6,11000000,1132800000000000000000},re={g={{r1=15582,index=1}}},serverreward={gjwf_r1=15582}},   --
        {level="4,8,4",monsterspool={{1,1571429,143000000000000000000},{2,785715,114400000000000000000},{3,550000,286000000000000000000}},waves=4,refreshTime=2,refreshNum=5,boss={6,11000000,1144000000000000000000},re={g={{r1=15592,index=1}}},serverreward={gjwf_r1=15592}},   --
        {level="4,8,5",monsterspool={{1,1714286,144300000000000000000},{2,857143,115440000000000000000},{3,600000,288600000000000000000}},waves=4,refreshTime=2,refreshNum=5,boss={6,12000000,1154400000000000000000},re={g={{r1=15602,index=1}}},serverreward={gjwf_r1=15602}},   --
        {level="4,8,6",monsterspool={{1,1714286,145700000000000000000},{2,857143,116560000000000000000},{3,600000,291400000000000000000}},waves=4,refreshTime=2,refreshNum=5,boss={6,12000000,1165600000000000000000},re={g={{r1=15612,index=1}}},serverreward={gjwf_r1=15612}},   --
        {level="4,8,7",monsterspool={{1,1714286,147100000000000000000},{2,857143,117680000000000000000},{3,600000,294200000000000000000}},waves=4,refreshTime=2,refreshNum=5,boss={6,12000000,1176800000000000000000},re={g={{r1=15622,index=1}}},serverreward={gjwf_r1=15622}},   --
        {level="4,8,8",monsterspool={{1,1714286,148500000000000000000},{2,857143,118800000000000000000},{3,600000,297000000000000000000}},waves=4,refreshTime=2,refreshNum=5,boss={6,12000000,1188000000000000000000},re={g={{r1=15632,index=1}}},serverreward={gjwf_r1=15632}},   --
        {level="4,8,9",monsterspool={{1,1714286,149800000000000000000},{2,857143,119840000000000000000},{3,600000,299600000000000000000}},waves=4,refreshTime=2,refreshNum=5,boss={6,12000000,1198400000000000000000},re={g={{r1=15642,index=1}}},serverreward={gjwf_r1=15642}},   --
        {level="4,8,10",monsterspool={{1,1714286,151200000000000000000},{2,857143,120960000000000000000},{3,600000,302400000000000000000}},waves=4,refreshTime=2,refreshNum=5,boss={6,12000000,1209600000000000000000},re={g={{r1=15652,index=1}}},serverreward={gjwf_r1=15652}},   --
        {level="4,9,1",monsterspool={{1,1714286,152731500000000000000},{2,857143,122185200000000000000},{3,600000,305463000000000000000}},waves=4,refreshTime=2,refreshNum=5,boss={6,12000000,1221852000000000000000},re={g={{r1=15662,index=1}}},serverreward={gjwf_r1=15662}},   --
        {level="4,9,2",monsterspool={{1,1714286,154200000000000000000},{2,857143,123360000000000000000},{3,600000,308400000000000000000}},waves=4,refreshTime=2,refreshNum=5,boss={6,12000000,1233600000000000000000},re={g={{r1=15672,index=1}}},serverreward={gjwf_r1=15672}},   --
        {level="4,9,3",monsterspool={{1,1714286,155800000000000000000},{2,857143,124640000000000000000},{3,600000,311600000000000000000}},waves=4,refreshTime=2,refreshNum=5,boss={6,12000000,1246400000000000000000},re={g={{r1=15682,index=1}}},serverreward={gjwf_r1=15682}},   --
        {level="4,9,4",monsterspool={{1,1857143,157300000000000000000},{2,928572,125840000000000000000},{3,650000,314600000000000000000}},waves=4,refreshTime=2,refreshNum=5,boss={6,13000000,1258400000000000000000},re={g={{r1=15692,index=1}}},serverreward={gjwf_r1=15692}},   --
        {level="4,9,5",monsterspool={{1,1857143,158800000000000000000},{2,928572,127040000000000000000},{3,650000,317600000000000000000}},waves=4,refreshTime=2,refreshNum=5,boss={6,13000000,1270400000000000000000},re={g={{r1=15702,index=1}}},serverreward={gjwf_r1=15702}},   --
        {level="4,9,6",monsterspool={{1,1857143,160300000000000000000},{2,928572,128240000000000000000},{3,650000,320600000000000000000}},waves=4,refreshTime=2,refreshNum=5,boss={6,13000000,1282400000000000000000},re={g={{r1=15712,index=1}}},serverreward={gjwf_r1=15712}},   --
        {level="4,9,7",monsterspool={{1,1857143,161800000000000000000},{2,928572,129440000000000000000},{3,650000,323600000000000000000}},waves=4,refreshTime=2,refreshNum=5,boss={6,13000000,1294400000000000000000},re={g={{r1=15722,index=1}}},serverreward={gjwf_r1=15722}},   --
        {level="4,9,8",monsterspool={{1,1857143,163300000000000000000},{2,928572,130640000000000000000},{3,650000,326600000000000000000}},waves=4,refreshTime=2,refreshNum=5,boss={6,13000000,1306400000000000000000},re={g={{r1=15732,index=1}}},serverreward={gjwf_r1=15732}},   --
        {level="4,9,9",monsterspool={{1,1857143,164800000000000000000},{2,928572,131840000000000000000},{3,650000,329600000000000000000}},waves=4,refreshTime=2,refreshNum=5,boss={6,13000000,1318400000000000000000},re={g={{r1=15742,index=1}}},serverreward={gjwf_r1=15742}},   --
        {level="4,9,10",monsterspool={{1,1857143,166300000000000000000},{2,928572,133040000000000000000},{3,650000,332600000000000000000}},waves=4,refreshTime=2,refreshNum=5,boss={6,13000000,1330400000000000000000},re={g={{r1=15752,index=1}}},serverreward={gjwf_r1=15752}},   --
        {level="4,10,1",monsterspool={{1,1857143,168005000000000000000},{2,928572,134404000000000000000},{3,650000,336010000000000000000}},waves=4,refreshTime=2,refreshNum=5,boss={6,13000000,1344040000000000000000},re={g={{r1=15762,index=1}}},serverreward={gjwf_r1=15762}},   --
        {level="4,10,2",monsterspool={{1,2000000,169700000000000000000},{2,1000000,135760000000000000000},{3,700000,339400000000000000000}},waves=4,refreshTime=2,refreshNum=5,boss={6,14000000,1357600000000000000000},re={g={{r1=15772,index=1}}},serverreward={gjwf_r1=15772}},   --
        {level="4,10,3",monsterspool={{1,2000000,171300000000000000000},{2,1000000,137040000000000000000},{3,700000,342600000000000000000}},waves=4,refreshTime=2,refreshNum=5,boss={6,14000000,1370400000000000000000},re={g={{r1=15782,index=1}}},serverreward={gjwf_r1=15782}},   --
        {level="4,10,4",monsterspool={{1,2000000,173000000000000000000},{2,1000000,138400000000000000000},{3,700000,346000000000000000000}},waves=4,refreshTime=2,refreshNum=5,boss={6,14000000,1384000000000000000000},re={g={{r1=15792,index=1}}},serverreward={gjwf_r1=15792}},   --
        {level="4,10,5",monsterspool={{1,2000000,174700000000000000000},{2,1000000,139760000000000000000},{3,700000,349400000000000000000}},waves=4,refreshTime=2,refreshNum=5,boss={6,14000000,1397600000000000000000},re={g={{r1=15802,index=1}}},serverreward={gjwf_r1=15802}},   --
        {level="4,10,6",monsterspool={{1,2000000,176300000000000000000},{2,1000000,141040000000000000000},{3,700000,352600000000000000000}},waves=4,refreshTime=2,refreshNum=5,boss={6,14000000,1410400000000000000000},re={g={{r1=15812,index=1}}},serverreward={gjwf_r1=15812}},   --
        {level="4,10,7",monsterspool={{1,2000000,178000000000000000000},{2,1000000,142400000000000000000},{3,700000,356000000000000000000}},waves=4,refreshTime=2,refreshNum=5,boss={6,14000000,1424000000000000000000},re={g={{r1=15822,index=1}}},serverreward={gjwf_r1=15822}},   --
        {level="4,10,8",monsterspool={{1,2000000,179600000000000000000},{2,1000000,143680000000000000000},{3,700000,359200000000000000000}},waves=4,refreshTime=2,refreshNum=5,boss={6,14000000,1436800000000000000000},re={g={{r1=15832,index=1}}},serverreward={gjwf_r1=15832}},   --
        {level="4,10,9",monsterspool={{1,2142858,181300000000000000000},{2,1071429,145040000000000000000},{3,750000,362600000000000000000}},waves=4,refreshTime=2,refreshNum=5,boss={6,15000000,1450400000000000000000},re={g={{r1=15842,index=1}}},serverreward={gjwf_r1=15842}},   --
        {level="4,10,10",monsterspool={{1,2142858,183000000000000000000},{2,1071429,146400000000000000000},{3,750000,366000000000000000000}},waves=4,refreshTime=2,refreshNum=5,boss={6,15000000,1464000000000000000000},re={g={{r1=15852,index=1}}},serverreward={gjwf_r1=15852}},   --
    },
    
    --副本1
    -- level : 关卡
    -- monsterspool : 怪物
    -- waves : 波次（攻击小怪的波次）
    -- refreshTime : 波次刷新间隔
    -- refreshNum : 刷新怪物数量（每次刷新小怪的数量）
    -- time : 关卡限时
    -- re : 奖励
    fuben1={
        {level=1,monsterspool={{5,10,100000}},waves=1,refreshTime=1,refreshNum=1,time=50,re={g={{r1=3600,index=1}}},serverreward={gjwf_r1=3600}},   --
        {level=2,monsterspool={{5,5700,872415232}},waves=1,refreshTime=1,refreshNum=1,time=50,re={g={{r1=12600,index=1}}},serverreward={gjwf_r1=12600}},   --
        {level=3,monsterspool={{5,15000,384000000000}},waves=1,refreshTime=1,refreshNum=1,time=50,re={g={{r1=26200,index=1}}},serverreward={gjwf_r1=26200}},   --
        {level=4,monsterspool={{5,32000,1600000000000}},waves=1,refreshTime=1,refreshNum=1,time=50,re={g={{r1=43800,index=1}}},serverreward={gjwf_r1=43800}},   --
        {level=5,monsterspool={{5,76000,70400000000000}},waves=1,refreshTime=1,refreshNum=1,time=50,re={g={{r1=65600,index=1}}},serverreward={gjwf_r1=65600}},   --
        {level=6,monsterspool={{5,160000,208000000000000}},waves=1,refreshTime=1,refreshNum=1,time=50,re={g={{r1=91000,index=1}}},serverreward={gjwf_r1=91000}},   --
        {level=7,monsterspool={{5,170000,320000000000000}},waves=1,refreshTime=1,refreshNum=1,time=50,re={g={{r1=120200,index=1}}},serverreward={gjwf_r1=120200}},   --
        {level=8,monsterspool={{5,190000,480000000000000}},waves=1,refreshTime=1,refreshNum=1,time=50,re={g={{r1=152800,index=1}}},serverreward={gjwf_r1=152800}},   --
        {level=9,monsterspool={{5,210000,704000000000000}},waves=1,refreshTime=1,refreshNum=1,time=50,re={g={{r1=188800,index=1}}},serverreward={gjwf_r1=188800}},   --
        {level=10,monsterspool={{5,220000,1024000000000000}},waves=1,refreshTime=1,refreshNum=1,time=50,re={g={{r1=228200,index=1}}},serverreward={gjwf_r1=228200}},   --
        {level=11,monsterspool={{5,230000,3520000000000000}},waves=1,refreshTime=1,refreshNum=1,time=50,re={g={{r1=271000,index=1}}},serverreward={gjwf_r1=271000}},   --
        {level=12,monsterspool={{5,260000,20800000000000000}},waves=1,refreshTime=1,refreshNum=1,time=50,re={g={{r1=317000,index=1}}},serverreward={gjwf_r1=317000}},   --
        {level=13,monsterspool={{5,270000,24320000000000000}},waves=1,refreshTime=1,refreshNum=1,time=50,re={g={{r1=366000,index=1}}},serverreward={gjwf_r1=366000}},   --
        {level=14,monsterspool={{5,1100000,112000000000000000}},waves=1,refreshTime=1,refreshNum=1,time=50,re={g={{r1=418400,index=1}}},serverreward={gjwf_r1=418400}},   --
        {level=15,monsterspool={{5,1200000,134400000000000000}},waves=1,refreshTime=1,refreshNum=1,time=50,re={g={{r1=473600,index=1}}},serverreward={gjwf_r1=473600}},   --
        {level=16,monsterspool={{5,1200000,169600000000000000}},waves=1,refreshTime=1,refreshNum=1,time=50,re={g={{r1=532000,index=1}}},serverreward={gjwf_r1=532000}},   --
        {level=17,monsterspool={{5,1200000,195200000000000000}},waves=1,refreshTime=1,refreshNum=1,time=50,re={g={{r1=593400,index=1}}},serverreward={gjwf_r1=593400}},   --
        {level=18,monsterspool={{5,1300000,864000000000000000}},waves=1,refreshTime=1,refreshNum=1,time=50,re={g={{r1=657600,index=1}}},serverreward={gjwf_r1=657600}},   --
        {level=19,monsterspool={{5,1300000,1024000000000000000}},waves=1,refreshTime=1,refreshNum=1,time=50,re={g={{r1=724800,index=1}}},serverreward={gjwf_r1=724800}},   --
        {level=20,monsterspool={{5,1400000,5760000000000000000}},waves=1,refreshTime=1,refreshNum=1,time=50,re={g={{r1=795000,index=1}}},serverreward={gjwf_r1=795000}},   --
        {level=21,monsterspool={{5,1400000,6720000000000000000}},waves=1,refreshTime=1,refreshNum=1,time=50,re={g={{r1=868000,index=1}}},serverreward={gjwf_r1=868000}},   --
        {level=22,monsterspool={{5,1500000,7680000000000000000}},waves=1,refreshTime=1,refreshNum=1,time=50,re={g={{r1=943800,index=1}}},serverreward={gjwf_r1=943800}},   --
        {level=23,monsterspool={{5,1500000,8640000000000000000}},waves=1,refreshTime=1,refreshNum=1,time=50,re={g={{r1=1022400,index=1}}},serverreward={gjwf_r1=1022400}},   --
        {level=24,monsterspool={{5,1500000,51200000000000000000}},waves=1,refreshTime=1,refreshNum=1,time=50,re={g={{r1=1103800,index=1}}},serverreward={gjwf_r1=1103800}},   --
        {level=25,monsterspool={{5,6700000,67200000000000000000}},waves=1,refreshTime=1,refreshNum=1,time=50,re={g={{r1=1188000,index=1}}},serverreward={gjwf_r1=1188000}},   --
        {level=26,monsterspool={{5,6800000,89600000000000000000}},waves=1,refreshTime=1,refreshNum=1,time=50,re={g={{r1=1274800,index=1}}},serverreward={gjwf_r1=1274800}},   --
        {level=27,monsterspool={{5,7000000,115200000000000000000}},waves=1,refreshTime=1,refreshNum=1,time=50,re={g={{r1=1364400,index=1}}},serverreward={gjwf_r1=1364400}},   --
        {level=28,monsterspool={{5,7100000,153600000000000000000}},waves=1,refreshTime=1,refreshNum=1,time=50,re={g={{r1=1456800,index=1}}},serverreward={gjwf_r1=1456800}},   --
        {level=29,monsterspool={{5,7300000,896000000000000000000}},waves=1,refreshTime=1,refreshNum=1,time=50,re={g={{r1=1551800,index=1}}},serverreward={gjwf_r1=1551800}},   --
        {level=30,monsterspool={{5,7400000,5248000000000000000000}},waves=1,refreshTime=1,refreshNum=1,time=50,re={g={{r1=1649400,index=1}}},serverreward={gjwf_r1=1649400}},   --
    },
    
    --副本2
    -- level : 关卡
    -- monsterspool : 怪物
    -- waves : 波次（攻击小怪的波次）
    -- refreshTime : 波次刷新间隔
    -- refreshNum : 刷新怪物数量（每次刷新小怪的数量）
    -- time : 关卡限时
    -- re : 奖励
    fuben2={
        {level=1,monsterspool={{4,186,425984},{3,93,340787}},waves=5,refreshTime=1,refreshNum=1,time=50,re={u={{gems=35,index=1}}},serverreward={userinfo_gems=35}},   --
        {level=2,monsterspool={{4,943,42500000},{3,472,34000000}},waves=5,refreshTime=1,refreshNum=1,time=50,re={u={{gems=49,index=1}}},serverreward={userinfo_gems=49}},   --
        {level=3,monsterspool={{4,3143,12000000000},{3,1572,9600000000}},waves=5,refreshTime=1,refreshNum=1,time=50,re={u={{gems=60,index=1}}},serverreward={userinfo_gems=60}},   --
        {level=4,monsterspool={{4,4858,32500000000},{3,2429,26000000000}},waves=5,refreshTime=1,refreshNum=1,time=50,re={u={{gems=70,index=1}}},serverreward={userinfo_gems=70}},   --
        {level=5,monsterspool={{4,17143,2200000000000},{3,8572,1760000000000}},waves=5,refreshTime=1,refreshNum=1,time=50,re={u={{gems=78,index=1}}},serverreward={userinfo_gems=78}},   --
        {level=6,monsterspool={{4,22858,4150000000000},{3,11429,3320000000000}},waves=5,refreshTime=1,refreshNum=1,time=50,re={u={{gems=86,index=1}}},serverreward={userinfo_gems=86}},   --
        {level=7,monsterspool={{4,25715,6000000000000},{3,12858,4800000000000}},waves=5,refreshTime=1,refreshNum=1,time=50,re={u={{gems=92,index=1}}},serverreward={userinfo_gems=92}},   --
        {level=8,monsterspool={{4,28572,9000000000000},{3,14286,7200000000000}},waves=5,refreshTime=1,refreshNum=1,time=50,re={u={{gems=99,index=1}}},serverreward={userinfo_gems=99}},   --
        {level=9,monsterspool={{4,31429,13500000000000},{3,15715,10800000000000}},waves=5,refreshTime=1,refreshNum=1,time=50,re={u={{gems=105,index=1}}},serverreward={userinfo_gems=105}},   --
        {level=10,monsterspool={{4,32858,35500000000000},{3,16429,28400000000000}},waves=5,refreshTime=1,refreshNum=1,time=50,re={u={{gems=110,index=1}}},serverreward={userinfo_gems=110}},   --
        {level=11,monsterspool={{4,35715,190000000000000},{3,17858,152000000000000}},waves=5,refreshTime=1,refreshNum=1,time=50,re={u={{gems=116,index=1}}},serverreward={userinfo_gems=116}},   --
        {level=12,monsterspool={{4,37143,350000000000000},{3,18572,280000000000000}},waves=5,refreshTime=1,refreshNum=1,time=50,re={u={{gems=121,index=1}}},serverreward={userinfo_gems=121}},   --
        {level=13,monsterspool={{4,98572,1050000000000000},{3,49286,840000000000000}},waves=5,refreshTime=1,refreshNum=1,time=50,re={u={{gems=126,index=1}}},serverreward={userinfo_gems=126}},   --
        {level=14,monsterspool={{4,157143,1950000000000000},{3,78572,1560000000000000}},waves=5,refreshTime=1,refreshNum=1,time=50,re={u={{gems=131,index=1}}},serverreward={userinfo_gems=131}},   --
        {level=15,monsterspool={{4,171429,2400000000000000},{3,85715,1920000000000000}},waves=5,refreshTime=1,refreshNum=1,time=50,re={u={{gems=135,index=1}}},serverreward={userinfo_gems=135}},   --
        {level=16,monsterspool={{4,171429,2850000000000000},{3,85715,2280000000000000}},waves=5,refreshTime=1,refreshNum=1,time=50,re={u={{gems=140,index=1}}},serverreward={userinfo_gems=140}},   --
        {level=17,monsterspool={{4,185715,8500000000000000},{3,92858,6800000000000000}},waves=5,refreshTime=1,refreshNum=1,time=50,re={u={{gems=144,index=1}}},serverreward={userinfo_gems=144}},   --
        {level=18,monsterspool={{4,185715,15000000000000000},{3,92858,12000000000000000}},waves=5,refreshTime=1,refreshNum=1,time=50,re={u={{gems=148,index=1}}},serverreward={userinfo_gems=148}},   --
        {level=19,monsterspool={{4,185715,55000000000000000},{3,92858,44000000000000000}},waves=5,refreshTime=1,refreshNum=1,time=50,re={u={{gems=152,index=1}}},serverreward={userinfo_gems=152}},   --
        {level=20,monsterspool={{4,200000,100000000000000000},{3,100000,80000000000000000}},waves=5,refreshTime=1,refreshNum=1,time=50,re={u={{gems=156,index=1}}},serverreward={userinfo_gems=156}},   --
        {level=21,monsterspool={{4,200000,110000000000000000},{3,100000,88000000000000000}},waves=5,refreshTime=1,refreshNum=1,time=50,re={u={{gems=160,index=1}}},serverreward={userinfo_gems=160}},   --
        {level=22,monsterspool={{4,214286,125000000000000000},{3,107143,100000000000000000}},waves=5,refreshTime=1,refreshNum=1,time=50,re={u={{gems=164,index=1}}},serverreward={userinfo_gems=164}},   --
        {level=23,monsterspool={{4,214286,470000000000000000},{3,107143,376000000000000000}},waves=5,refreshTime=1,refreshNum=1,time=50,re={u={{gems=168,index=1}}},serverreward={userinfo_gems=168}},   --
        {level=24,monsterspool={{4,585715,950000000000000000},{3,292858,760000000000000000}},waves=5,refreshTime=1,refreshNum=1,time=50,re={u={{gems=171,index=1}}},serverreward={userinfo_gems=171}},   --
        {level=25,monsterspool={{4,971429,1250000000000000000},{3,485715,1000000000000000000}},waves=5,refreshTime=1,refreshNum=1,time=50,re={u={{gems=175,index=1}}},serverreward={userinfo_gems=175}},   --
        {level=26,monsterspool={{4,985715,1600000000000000000},{3,492858,1280000000000000000}},waves=5,refreshTime=1,refreshNum=1,time=50,re={u={{gems=178,index=1}}},serverreward={userinfo_gems=178}},   --
        {level=27,monsterspool={{4,1014286,2100000000000000000},{3,507143,1680000000000000000}},waves=5,refreshTime=1,refreshNum=1,time=50,re={u={{gems=181,index=1}}},serverreward={userinfo_gems=181}},   --
        {level=28,monsterspool={{4,1028572,8000000000000000000},{3,514286,6400000000000000000}},waves=5,refreshTime=1,refreshNum=1,time=50,re={u={{gems=185,index=1}}},serverreward={userinfo_gems=185}},   --
        {level=29,monsterspool={{4,1042858,48000000000000000000},{3,521429,38400000000000000000}},waves=5,refreshTime=1,refreshNum=1,time=50,re={u={{gems=188,index=1}}},serverreward={userinfo_gems=188}},   --
        {level=30,monsterspool={{4,1071429,275500000000000000000},{3,535715,220400000000000000000}},waves=5,refreshTime=1,refreshNum=1,time=50,re={u={{gems=191,index=1}}},serverreward={userinfo_gems=191}},   --
    },
    
    --副本钥匙
    fubenkey=2,
    
    --技能
    -- id : 技能id
    -- rare : 品质
    -- damagerate : 伤害倍率
    -- duringtime : 持续时间
    -- cd : 冷却时间
    -- release : 释放次数（伤害次数）
    -- rangetype : 伤害范围(1单体，2范围，0给自己增buff）
    -- sx : 加成属性
    -- iys : 初始拥有属性
    -- lvys : 拥有属性升级增量
    -- lvdmg : 伤害倍率升级增量
    skillslist={
        {id=1,rare=1,damagerate=1.25,duringtime=1,cd=6,release=5,rangetype=1,sx="atk",iys=0.09367,lvys=0.01873,lvdmg=0.1},   --
        {id=2,rare=1,damagerate=10.8,duringtime=4,cd=10,release=10,rangetype=1,sx="atk",iys=0.09367,lvys=0.01873,lvdmg=0.2},   --
        {id=3,rare=2,damagerate=3,duringtime=5,cd=5,release=1,rangetype=0,sx="atk",iys=0.42151,lvys=0.0843,lvdmg=0.1},   --
        {id=5,rare=2,damagerate=6.6,duringtime=1,cd=10,release=3,rangetype=2,sx="atk",iys=1.89678,lvys=0.37936,lvdmg=0.1},   --
        {id=6,rare=3,damagerate=33.8,duringtime=1,cd=5,release=1,rangetype=1,sx="atk",iys=1.89678,lvys=0.37936,lvdmg=0.4},   --
        {id=9,rare=3,damagerate=9,duringtime=10,cd=10,release=1,rangetype=2,sx="atk",iys=8.53551,lvys=1.7071,lvdmg=0.1},   --
        {id=10,rare=4,damagerate=100,duringtime=1,cd=6,release=1,rangetype=1,sx="atk",iys=8.53551,lvys=1.7071,lvdmg=1},   --
        {id=11,rare=4,damagerate=13,duringtime=2,cd=8,release=1,rangetype=2,sx="atk",iys=8.53551,lvys=1.7071,lvdmg=0.2},   --
        {id=12,rare=5,damagerate=90,duringtime=0.5,cd=10,release=1,rangetype=2,sx="atk",iys=38.40981,lvys=7.68196,lvdmg=0.9},   --
        {id=13,rare=5,damagerate=80,duringtime=10,cd=10,release=1,rangetype=2,sx="atk",iys=38.40981,lvys=7.68196,lvdmg=0.8},   --
        {id=14,rare=6,damagerate=250,duringtime=5,cd=10,release=1,rangetype=2,sx="atk",iys=38.40981,lvys=7.68196,lvdmg=2.5},   --
        {id=16,rare=6,damagerate=300,duringtime=0.5,cd=10,release=1,rangetype=2,sx="atk",iys=172.84413,lvys=34.56883,lvdmg=3},   --
        {id=18,rare=7,damagerate=1800,duringtime=5,cd=15,release=1,rangetype=2,sx="atk",iys=777.79859,lvys=155.55972,lvdmg=18},   --
        {id=20,rare=7,damagerate=2000,duringtime=2,cd=15,release=1,rangetype=2,sx="atk",iys=777.79859,lvys=155.55972,lvdmg=20},   --
    },
    
    --弹道类型
    -- id : 子弹id
    -- ballisticType : 弹道类型(1直线，2曲线，3.近战)
    -- ballisticVelocity : 弹道速度
    -- image : 弹道素材
    bullet={
        {id=1,ballisticType=1,ballisticVelocity=1.5,image="icon_bullet_1"},   --    主角弹道
        {id=101,ballisticType=1,ballisticVelocity=2,image="icon_bullet_1"},   --    怪物1
        {id=102,ballisticType=2,ballisticVelocity=2.5,image="icon_bullet_1"},   --    怪物2
        {id=103,ballisticType=2,ballisticVelocity=3,image="icon_bullet_1"},   --    怪物3
        {id=104,ballisticType=3,ballisticVelocity=2,image="icon_bullet_1"},   --    怪物4近战
        {id=10,ballisticType=1,ballisticVelocity=2.5,image="icon_bullet_1"},   --    宠物1
        {id=11,ballisticType=2,ballisticVelocity=3,image="icon_bullet_1"},   --    宠物2
        {id=12,ballisticType=2,ballisticVelocity=2,image="icon_bullet_1"},   --    宠物3
    },
    
    --抽卡花费
    -- num : 抽取数量
    -- cost : 花费
    -- consume : 花费
    drawcost={
        {num=10,cost=50,consume={userinfo_gems=50}},   --
        {num=35,cost=150,consume={userinfo_gems=150}},   --
    },
    
    --抽卡概率（六位小数）
    -- index : 抽卡等级
    -- ra : 品质概率
    -- num : 升级需要的抽卡次数
    poolchance={
        {index=1,ra={1,0,0,0,0,0,0},num=150},   --
        {index=2,ra={0.75,0.25,0,0,0,0,0},num=200},   --
        {index=3,ra={0.47,0.43,0.1,0,0,0,0},num=300},   --
        {index=4,ra={0.19,0.56,0.23,0.02,0,0,0},num=500},   --
        {index=5,ra={0.2022,0.45,0.287,0.06,0.0008,0,0},num=700},   --
        {index=6,ra={0.1981,0.31,0.37,0.12,0.0016,0.0003,0},num=900},   --
        {index=7,ra={0.1962,0.22,0.34,0.24,0.0032,0.0006,0},num=1000},   --
        {index=8,ra={0.07255,0.18,0.29,0.45,0.0064,0.001,0.00005},num=1000},   --
        {index=9,ra={0.0618,0.1,0.22,0.6,0.0128,0.005,0.0004},num=1500},   --
        {index=10,ra={0.0614,0.095,0.1,0.7,0.0256,0.01,0.008},num=0},   --
    },
    
    --装备池
    pool1={
        [1]={1,2,3,4,5,101,102,103,104,105},
        [2]={6,7,8,9,10,106,107,108,109,110},
        [3]={11,12,13,14,15,111,112,113,114,115},
        [4]={16,17,18,19,20,116,117,118,119,120},
        [5]={21,22,23,24,25,121,122,123,124,125},
        [6]={26,27,28,29,30,126,127,128,129,130},
        [7]={31,131},
    },
    
    --技能池
    pool2={
        [1]={2,3},
        [2]={4,6},
        [3]={7,10},
        [4]={11,12},
        [5]={13,14},
        [6]={17,15},
        [7]={21,19},
    },
    
    --宠物池
    pool3={
        [1]={3,4,5},
        [2]={8,9,10},
        [3]={13,14,15},
        [4]={16,18,20},
        [5]={22,25},
        [6]={27,30},
        [7]={32,35},
    },
    
    --装备&技能&宠物最大等级
    maxlv=100,
    
    --装备&技能&宠物等级
    exp={2,3,4,6,7,9,11,13,15,15,15,15,15,15,15,17,17,17,17,17,20,20,20,20,20,20,20,20,20,20,20,20,20,20,20,20,20,20,20,20,20,20,20,20,20,20,20,20,20,25,25,25,25,25,25,25,25,25,25,25,30,30,30,30,30,30,30,30,30,30,35,35,35,35,35,35,35,35,35,35,40,40,40,40,40,40,40,40,40,40,50,60,70,80,90,100,200,300,500,999},
    
    --武器装备
    -- id : 装备id
    -- ra : 品质
    -- sx : 加成属性（hp属性对h和hpr都生效)
    -- iys : 初始拥有属性
    -- ieq : 初始装备属性
    -- lvys : 拥有属性升级增量
    -- lvieq : 装备属性升级增量
    -- icon : 图标
    -- star : 星级
    equiplist={
        {id=1,ra=1,sx="atk",iys=0.13035,ieq=0.52139,lvys=0.00652,lvieq=0.02607,icon="a1",star=1},   --
        {id=2,ra=1,sx="atk",iys=0.13035,ieq=0.65174,lvys=0.00652,lvieq=0.03259,icon="a2",star=1},   --
        {id=3,ra=1,sx="atk",iys=0.13035,ieq=0.78208,lvys=0.00652,lvieq=0.0391,icon="a3",star=1},   --
        {id=6,ra=2,sx="atk",iys=0.26069,ieq=1.04278,lvys=0.01303,lvieq=0.05214,icon="a6",star=1},   --
        {id=7,ra=2,sx="atk",iys=0.26069,ieq=1.30347,lvys=0.01303,lvieq=0.06517,icon="a7",star=1},   --
        {id=8,ra=2,sx="atk",iys=0.26069,ieq=1.56417,lvys=0.01303,lvieq=0.07821,icon="a8",star=1},   --
        {id=11,ra=3,sx="atk",iys=0.78208,ieq=3.12833,lvys=0.0391,lvieq=0.15642,icon="a11",star=1},   --
        {id=12,ra=3,sx="atk",iys=0.78208,ieq=3.91042,lvys=0.0391,lvieq=0.19552,icon="a12",star=1},   --
        {id=13,ra=3,sx="atk",iys=0.78208,ieq=4.6925,lvys=0.0391,lvieq=0.23462,icon="a13",star=1},   --
        {id=16,ra=4,sx="atk",iys=3.51937,ieq=14.0775,lvys=0.17597,lvieq=0.70387,icon="a1",star=2},   --
        {id=17,ra=4,sx="atk",iys=3.51937,ieq=17.59687,lvys=0.17597,lvieq=0.87984,icon="a2",star=2},   --
        {id=18,ra=4,sx="atk",iys=3.51937,ieq=21.11625,lvys=0.17597,lvieq=1.05581,icon="a3",star=2},   --
        {id=22,ra=5,sx="atk",iys=15.83718,ieq=79.18592,lvys=0.79186,lvieq=3.9593,icon="a7",star=2},   --
        {id=23,ra=5,sx="atk",iys=15.83718,ieq=95.02311,lvys=0.79186,lvieq=4.75116,icon="a8",star=2},   --
        {id=27,ra=6,sx="atk",iys=71.26733,ieq=356.33665,lvys=3.56337,lvieq=17.81683,icon="a12",star=2},   --
        {id=28,ra=6,sx="atk",iys=71.26733,ieq=427.60398,lvys=3.56337,lvieq=21.3802,icon="a13",star=2},   --
        {id=31,ra=7,sx="atk",iys=320.70299,ieq=1495.3125,lvys=16.03515,lvieq=74.76563,icon="a15",star=3},   --
        {id=101,ra=1,sx="hp",iys=0.0869,ieq=0.34759,lvys=0.00434,lvieq=0.01738,icon="d1",star=1},   --
        {id=102,ra=1,sx="hp",iys=0.0869,ieq=0.43449,lvys=0.00434,lvieq=0.02172,icon="d2",star=1},   --
        {id=103,ra=1,sx="hp",iys=0.0869,ieq=0.52139,lvys=0.00434,lvieq=0.02607,icon="d3",star=1},   --
        {id=106,ra=2,sx="hp",iys=0.1738,ieq=0.69519,lvys=0.00869,lvieq=0.03476,icon="d6",star=1},   --
        {id=107,ra=2,sx="hp",iys=0.1738,ieq=0.86898,lvys=0.00869,lvieq=0.04345,icon="d7",star=1},   --
        {id=108,ra=2,sx="hp",iys=0.1738,ieq=1.04278,lvys=0.00869,lvieq=0.05214,icon="d8",star=1},   --
        {id=111,ra=3,sx="hp",iys=0.52139,ieq=2.08556,lvys=0.02607,lvieq=0.10428,icon="d11",star=1},   --
        {id=112,ra=3,sx="hp",iys=0.52139,ieq=2.60694,lvys=0.02607,lvieq=0.13035,icon="d12",star=1},   --
        {id=113,ra=3,sx="hp",iys=0.52139,ieq=3.12833,lvys=0.02607,lvieq=0.15642,icon="d13",star=1},   --
        {id=116,ra=4,sx="hp",iys=2.34625,ieq=9.385,lvys=0.11731,lvieq=0.46925,icon="d1",star=2},   --
        {id=117,ra=4,sx="hp",iys=2.34625,ieq=11.73125,lvys=0.11731,lvieq=0.58656,icon="d2",star=2},   --
        {id=118,ra=4,sx="hp",iys=2.34625,ieq=14.0775,lvys=0.11731,lvieq=0.70387,icon="d3",star=2},   --
        {id=122,ra=5,sx="hp",iys=10.55812,ieq=52.79062,lvys=0.52791,lvieq=2.63953,icon="d7",star=2},   --
        {id=123,ra=5,sx="hp",iys=10.55812,ieq=63.34874,lvys=0.52791,lvieq=3.16744,icon="d8",star=2},   --
        {id=127,ra=6,sx="hp",iys=47.51155,ieq=237.55777,lvys=2.37558,lvieq=11.87789,icon="d12",star=2},   --
        {id=128,ra=6,sx="hp",iys=47.51155,ieq=285.06932,lvys=2.37558,lvieq=14.25347,icon="d13",star=2},   --
        {id=131,ra=7,sx="hp",iys=213.80199,ieq=3625,lvys=10.6901,lvieq=181.25,icon="d15",star=3},   --
    },
    
    --特性点消耗
    -- lock : 抽取数量
    -- cost : 消耗
    -- consume : 消耗
    lockcost={
        {lock=5,cost=5,consume={userinfo_gems=5}},   --
        {lock=4,cost=10,consume={userinfo_gems=10}},   --
        {lock=3,cost=15,consume={userinfo_gems=15}},   --
        {lock=2,cost=20,consume={userinfo_gems=20}},   --
        {lock=1,cost=25,consume={userinfo_gems=25}},   --
    },
    
    --特性抽取概率
    txchance={0.18,0.35,0.26,0.1,0.07,0.025,0.01,0.005},
    
    --特性组合
    -- sx : 增加属性
    -- condition : 数量条件
    -- s : 属性数值
    txgroud={
        {sx={"hp","vt"},condition={1,3,5},s={{0.1,0.25,0.5},{0.1,0.25,0.5}}},   --
        {sx={"hpa"},condition={1},s={{0.05}}},   --
        {sx={"atkp"},condition={2,3,4},s={{0.1,0.2,0.3}}},   --
        {sx={"cdmg"},condition={1,2,3},s={{4,8,16}}},   --
        {sx={"natk"},condition={3,4,5},s={{0.5,1,2}}},   --
    },
    
    --特性效果
    -- t : 属性
    -- x : 品质效果
    txeffect={
        {t="atkp",x={0.1,0.25,0.35,0.5,0.7,1,1.5,3}},   --
        {t="hpp",x={0.03,0.05,0.08,0.12,0.17,0.23,0.3,0.5}},   --
        {t="as",x={0.01,0.02,0.03,0.04,0.06,0.08,0.11,0.15}},   --
        {t="crt",x={0.02,0.03,0.04,0.05,0.06,0.07,0.08,0.09}},   --
        {t="cdmg",x={3,3.6,4.5,7.5,9,12,18,30}},   --
        {t="gad",x={0.04,0.07,0.11,0.16,0.22,0.3,0.4,0.5}},   --
        {t="skad",x={0.1,0.25,0.35,0.5,0.7,1,1.5,3}},   --
        {t="nad",x={0.02,0.04,0.08,0.12,0.18,0.26,0.36,0.5}},   --
        {t="pad",x={0.1,0.25,0.35,0.5,0.7,1,1.5,3}},   --
    },
    
    --赛季卡
    -- pid : 档位id
    -- rmb : 对应RMB
    -- gems : 对应金币：userinfo_gems
    -- addgold : 开启获取快速闯关
    -- funquick : 扫荡功能
    -- r : 每日奖励
    func={
        {pid=815,rmb=30,gems=1200,addgold=1,funquick=1,r={u={{gems=1,index=1},{gems=1,index=2},{gems=200,index=3}}},serverreward={userinfo_gems=1,userinfo_gems=1,userinfo_gems=200}},   --
    },
    
    --礼包
    -- id : 礼包id
    -- pid : 档位id
    -- rmb : 对应RMB
    -- gems : 对应金币
    -- weekmax : 限购次数（每周重置）
    -- seasonmax : 限购次数（赛季重置）
    -- addgold : 开启获取快速闯关
    -- funquick : 扫荡功能
    -- r : 奖励
    gf={
        {id=1,pid=816,rmb=6,gems=230,seasonmax=1,r={u={{gems=1,index=1},{gems=1,index=2},{gems=1,index=3}}},serverreward={userinfo_gems=1,userinfo_gems=1,userinfo_gems=1}},   --
        {id=2,pid=817,rmb=12,gems=460,r={u={{gems=20,index=1},{gems=4,index=2},{gems=100000,index=3}}},serverreward={userinfo_gems=20,userinfo_gems=4,userinfo_gems=100000}},   --
        {id=3,pid=818,rmb=18,gems=700,r={u={{gems=3,index=1},{gems=3,index=2},{gems=30,index=3}}},serverreward={userinfo_gems=3,userinfo_gems=3,userinfo_gems=30}},   --
        {id=4,pid=819,rmb=68,gems=2650,weekmax=5,r={u={{gems=1800,index=1},{gems=0,index=2}}},serverreward={userinfo_gems=1800,userinfo_gems=0}},   --
        {id=5,pid=820,rmb=68,gems=2650,weekmax=5,r={u={{gems=100,index=1},{gems=12,index=2},{gems=12,index=3}}},serverreward={userinfo_gems=100,userinfo_gems=12,userinfo_gems=12}},   --
        {id=6,pid=821,rmb=68,gems=2650,weekmax=5,r={u={{gems=2000,index=1},{gems=100,index=2}}},serverreward={userinfo_gems=2000,userinfo_gems=100}},   --
        {id=7,pid=822,rmb=198,gems=7700,seasonmax=10,r={u={{gems=900,index=1},{gems=100,index=2},{gems=100,index=3}}},serverreward={userinfo_gems=900,userinfo_gems=100,userinfo_gems=100}},   --
        {id=8,pid=823,rmb=198,gems=7700,seasonmax=10,r={u={{gems=900,index=1},{gems=100,index=2},{gems=100,index=3}}},serverreward={userinfo_gems=900,userinfo_gems=100,userinfo_gems=100}},   --
        {id=9,pid=824,rmb=198,gems=7700,seasonmax=10,r={u={{gems=900,index=1},{gems=100,index=2},{gems=100,index=3}}},serverreward={userinfo_gems=900,userinfo_gems=100,userinfo_gems=100}},   --
        {id=10,pid=815,rmb=30,gems=1200,addgold=1,funquick=1,r={u={{gems=1,index=1},{gems=1,index=2},{gems=200,index=3}}},serverreward={userinfo_gems=1,userinfo_gems=1,userinfo_gems=200}},   --
    },
    
    --挂机闯关受益上限
    gjlimit=500,
    
    --购买倒上限的收益/花费金币userinfo_gems
    gjlimitcost=2,
    
    --离线奖励（每个x秒奖励一次）
    leaveintv=600,
    
    --离线奖励上限
    leavemax=86400,
    
    --离线奖励
    -- level : 关卡（格式：难度,章节,关卡数）
    -- re : 金币奖励
    -- num : 奖励数量
    leavereward={
        {level="1,1,1",re={g={{r1=4,index=1}},p={{p8750=1,index=2}}},serverreward={gjwf_r1=4,props_p8750=1},num=1},   --
        {level="1,1,2",re={g={{r1=8,index=1}},p={{p8750=1,index=2}}},serverreward={gjwf_r1=8,props_p8750=1},num=1},   --
        {level="1,1,3",re={g={{r1=13,index=1}},p={{p8750=1,index=2}}},serverreward={gjwf_r1=13,props_p8750=1},num=1},   --
        {level="1,1,4",re={g={{r1=17,index=1}},p={{p8750=1,index=2}}},serverreward={gjwf_r1=17,props_p8750=1},num=1},   --
        {level="1,1,5",re={g={{r1=21,index=1}},p={{p8750=1,index=2}}},serverreward={gjwf_r1=21,props_p8750=1},num=1},   --
        {level="1,1,6",re={g={{r1=25,index=1}},p={{p8750=1,index=2}}},serverreward={gjwf_r1=25,props_p8750=1},num=1},   --
        {level="1,1,7",re={g={{r1=29,index=1}},p={{p8750=1,index=2}}},serverreward={gjwf_r1=29,props_p8750=1},num=1},   --
        {level="1,1,8",re={g={{r1=33,index=1}},p={{p8750=1,index=2}}},serverreward={gjwf_r1=33,props_p8750=1},num=1},   --
        {level="1,1,9",re={g={{r1=38,index=1}},p={{p8750=1,index=2}}},serverreward={gjwf_r1=38,props_p8750=1},num=1},   --
        {level="1,1,10",re={g={{r1=42,index=1}},p={{p8750=1,index=2}}},serverreward={gjwf_r1=42,props_p8750=1},num=1},   --
        {level="1,2,1",re={g={{r1=46,index=1}},p={{p8750=1,index=2}}},serverreward={gjwf_r1=46,props_p8750=1},num=1},   --
        {level="1,2,2",re={g={{r1=50,index=1}},p={{p8750=1,index=2}}},serverreward={gjwf_r1=50,props_p8750=1},num=1},   --
        {level="1,2,3",re={g={{r1=54,index=1}},p={{p8750=1,index=2}}},serverreward={gjwf_r1=54,props_p8750=1},num=1},   --
        {level="1,2,4",re={g={{r1=58,index=1}},p={{p8750=1,index=2}}},serverreward={gjwf_r1=58,props_p8750=1},num=1},   --
        {level="1,2,5",re={g={{r1=63,index=1}},p={{p8750=1,index=2}}},serverreward={gjwf_r1=63,props_p8750=1},num=1},   --
        {level="1,2,6",re={g={{r1=67,index=1}},p={{p8750=1,index=2}}},serverreward={gjwf_r1=67,props_p8750=1},num=1},   --
        {level="1,2,7",re={g={{r1=71,index=1}},p={{p8750=1,index=2}}},serverreward={gjwf_r1=71,props_p8750=1},num=1},   --
        {level="1,2,8",re={g={{r1=75,index=1}},p={{p8750=1,index=2}}},serverreward={gjwf_r1=75,props_p8750=1},num=1},   --
        {level="1,2,9",re={g={{r1=79,index=1}},p={{p8750=1,index=2}}},serverreward={gjwf_r1=79,props_p8750=1},num=1},   --
        {level="1,2,10",re={g={{r1=83,index=1}},p={{p8750=2,index=2}}},serverreward={gjwf_r1=83,props_p8750=2},num=1},   --
        {level="1,3,1",re={g={{r1=38,index=1}},p={{p8750=2,index=2}}},serverreward={gjwf_r1=38,props_p8750=2},num=1},   --
        {level="1,3,2",re={g={{r1=42,index=1}},p={{p8750=2,index=2}}},serverreward={gjwf_r1=42,props_p8750=2},num=1},   --
        {level="1,3,3",re={g={{r1=46,index=1}},p={{p8750=2,index=2}}},serverreward={gjwf_r1=46,props_p8750=2},num=1},   --
        {level="1,3,4",re={g={{r1=50,index=1}},p={{p8750=2,index=2}}},serverreward={gjwf_r1=50,props_p8750=2},num=1},   --
        {level="1,3,5",re={g={{r1=54,index=1}},p={{p8750=2,index=2}}},serverreward={gjwf_r1=54,props_p8750=2},num=1},   --
        {level="1,3,6",re={g={{r1=58,index=1}},p={{p8750=2,index=2}}},serverreward={gjwf_r1=58,props_p8750=2},num=1},   --
        {level="1,3,7",re={g={{r1=62,index=1}},p={{p8750=2,index=2}}},serverreward={gjwf_r1=62,props_p8750=2},num=1},   --
        {level="1,3,8",re={g={{r1=66,index=1}},p={{p8750=3,index=2}}},serverreward={gjwf_r1=66,props_p8750=3},num=1},   --
        {level="1,3,9",re={g={{r1=70,index=1}},p={{p8750=3,index=2}}},serverreward={gjwf_r1=70,props_p8750=3},num=1},   --
        {level="1,3,10",re={g={{r1=74,index=1}},p={{p8750=3,index=2}}},serverreward={gjwf_r1=74,props_p8750=3},num=1},   --
        {level="1,4,1",re={g={{r1=78,index=1}},p={{p8750=3,index=2}}},serverreward={gjwf_r1=78,props_p8750=3},num=1},   --
        {level="1,4,2",re={g={{r1=82,index=1}},p={{p8750=3,index=2}}},serverreward={gjwf_r1=82,props_p8750=3},num=1},   --
        {level="1,4,3",re={g={{r1=86,index=1}},p={{p8750=3,index=2}}},serverreward={gjwf_r1=86,props_p8750=3},num=1},   --
        {level="1,4,4",re={g={{r1=90,index=1}},p={{p8750=3,index=2}}},serverreward={gjwf_r1=90,props_p8750=3},num=1},   --
        {level="1,4,5",re={g={{r1=94,index=1}},p={{p8750=3,index=2}}},serverreward={gjwf_r1=94,props_p8750=3},num=1},   --
        {level="1,4,6",re={g={{r1=105,index=1}},p={{p8750=4,index=2}}},serverreward={gjwf_r1=105,props_p8750=4},num=1},   --
        {level="1,4,7",re={g={{r1=111,index=1}},p={{p8750=4,index=2}}},serverreward={gjwf_r1=111,props_p8750=4},num=1},   --
        {level="1,4,8",re={g={{r1=117,index=1}},p={{p8750=4,index=2}}},serverreward={gjwf_r1=117,props_p8750=4},num=1},   --
        {level="1,4,9",re={g={{r1=123,index=1}},p={{p8750=4,index=2}}},serverreward={gjwf_r1=123,props_p8750=4},num=1},   --
        {level="1,4,10",re={g={{r1=129,index=1}},p={{p8750=4,index=2}}},serverreward={gjwf_r1=129,props_p8750=4},num=1},   --
        {level="1,5,1",re={g={{r1=135,index=1}},p={{p8750=4,index=2}}},serverreward={gjwf_r1=135,props_p8750=4},num=1},   --
        {level="1,5,2",re={g={{r1=141,index=1}},p={{p8750=4,index=2}}},serverreward={gjwf_r1=141,props_p8750=4},num=1},   --
        {level="1,5,3",re={g={{r1=147,index=1}},p={{p8750=4,index=2}}},serverreward={gjwf_r1=147,props_p8750=4},num=1},   --
        {level="1,5,4",re={g={{r1=153,index=1}},p={{p8750=4,index=2}}},serverreward={gjwf_r1=153,props_p8750=4},num=1},   --
        {level="1,5,5",re={g={{r1=159,index=1}},p={{p8750=5,index=2}}},serverreward={gjwf_r1=159,props_p8750=5},num=1},   --
        {level="1,5,6",re={g={{r1=165,index=1}},p={{p8750=5,index=2}}},serverreward={gjwf_r1=165,props_p8750=5},num=1},   --
        {level="1,5,7",re={g={{r1=171,index=1}},p={{p8750=5,index=2}}},serverreward={gjwf_r1=171,props_p8750=5},num=1},   --
        {level="1,5,8",re={g={{r1=177,index=1}},p={{p8750=5,index=2}}},serverreward={gjwf_r1=177,props_p8750=5},num=1},   --
        {level="1,5,9",re={g={{r1=183,index=1}},p={{p8750=5,index=2}}},serverreward={gjwf_r1=183,props_p8750=5},num=1},   --
        {level="1,5,10",re={g={{r1=189,index=1}},p={{p8750=5,index=2}}},serverreward={gjwf_r1=189,props_p8750=5},num=1},   --
        {level="1,6,1",re={g={{r1=201,index=1}},p={{p8750=5,index=2}}},serverreward={gjwf_r1=201,props_p8750=5},num=1},   --
        {level="1,6,2",re={g={{r1=209,index=1}},p={{p8750=5,index=2}}},serverreward={gjwf_r1=209,props_p8750=5},num=1},   --
        {level="1,6,3",re={g={{r1=217,index=1}},p={{p8750=6,index=2}}},serverreward={gjwf_r1=217,props_p8750=6},num=1},   --
        {level="1,6,4",re={g={{r1=225,index=1}},p={{p8750=6,index=2}}},serverreward={gjwf_r1=225,props_p8750=6},num=1},   --
        {level="1,6,5",re={g={{r1=233,index=1}},p={{p8750=6,index=2}}},serverreward={gjwf_r1=233,props_p8750=6},num=1},   --
        {level="1,6,6",re={g={{r1=241,index=1}},p={{p8750=6,index=2}}},serverreward={gjwf_r1=241,props_p8750=6},num=1},   --
        {level="1,6,7",re={g={{r1=249,index=1}},p={{p8750=6,index=2}}},serverreward={gjwf_r1=249,props_p8750=6},num=1},   --
        {level="1,6,8",re={g={{r1=256,index=1}},p={{p8750=6,index=2}}},serverreward={gjwf_r1=256,props_p8750=6},num=1},   --
        {level="1,6,9",re={g={{r1=264,index=1}},p={{p8750=6,index=2}}},serverreward={gjwf_r1=264,props_p8750=6},num=1},   --
        {level="1,6,10",re={g={{r1=272,index=1}},p={{p8750=6,index=2}}},serverreward={gjwf_r1=272,props_p8750=6},num=1},   --
        {level="1,7,1",re={g={{r1=280,index=1}},p={{p8750=7,index=2}}},serverreward={gjwf_r1=280,props_p8750=7},num=1},   --
        {level="1,7,2",re={g={{r1=288,index=1}},p={{p8750=7,index=2}}},serverreward={gjwf_r1=288,props_p8750=7},num=1},   --
        {level="1,7,3",re={g={{r1=296,index=1}},p={{p8750=7,index=2}}},serverreward={gjwf_r1=296,props_p8750=7},num=1},   --
        {level="1,7,4",re={g={{r1=304,index=1}},p={{p8750=7,index=2}}},serverreward={gjwf_r1=304,props_p8750=7},num=1},   --
        {level="1,7,5",re={g={{r1=311,index=1}},p={{p8750=7,index=2}}},serverreward={gjwf_r1=311,props_p8750=7},num=1},   --
        {level="1,7,6",re={g={{r1=326,index=1}},p={{p8750=7,index=2}}},serverreward={gjwf_r1=326,props_p8750=7},num=1},   --
        {level="1,7,7",re={g={{r1=336,index=1}},p={{p8750=7,index=2}}},serverreward={gjwf_r1=336,props_p8750=7},num=1},   --
        {level="1,7,8",re={g={{r1=345,index=1}},p={{p8750=7,index=2}}},serverreward={gjwf_r1=345,props_p8750=7},num=1},   --
        {level="1,7,9",re={g={{r1=355,index=1}},p={{p8750=7,index=2}}},serverreward={gjwf_r1=355,props_p8750=7},num=1},   --
        {level="1,7,10",re={g={{r1=365,index=1}},p={{p8750=8,index=2}}},serverreward={gjwf_r1=365,props_p8750=8},num=1},   --
        {level="1,8,1",re={g={{r1=374,index=1}},p={{p8750=8,index=2}}},serverreward={gjwf_r1=374,props_p8750=8},num=1},   --
        {level="1,8,2",re={g={{r1=384,index=1}},p={{p8750=8,index=2}}},serverreward={gjwf_r1=384,props_p8750=8},num=1},   --
        {level="1,8,3",re={g={{r1=394,index=1}},p={{p8750=8,index=2}}},serverreward={gjwf_r1=394,props_p8750=8},num=1},   --
        {level="1,8,4",re={g={{r1=404,index=1}},p={{p8750=8,index=2}}},serverreward={gjwf_r1=404,props_p8750=8},num=1},   --
        {level="1,8,5",re={g={{r1=413,index=1}},p={{p8750=8,index=2}}},serverreward={gjwf_r1=413,props_p8750=8},num=1},   --
        {level="1,8,6",re={g={{r1=423,index=1}},p={{p8750=8,index=2}}},serverreward={gjwf_r1=423,props_p8750=8},num=1},   --
        {level="1,8,7",re={g={{r1=433,index=1}},p={{p8750=8,index=2}}},serverreward={gjwf_r1=433,props_p8750=8},num=1},   --
        {level="1,8,8",re={g={{r1=443,index=1}},p={{p8750=9,index=2}}},serverreward={gjwf_r1=443,props_p8750=9},num=1},   --
        {level="1,8,9",re={g={{r1=452,index=1}},p={{p8750=9,index=2}}},serverreward={gjwf_r1=452,props_p8750=9},num=1},   --
        {level="1,8,10",re={g={{r1=462,index=1}},p={{p8750=9,index=2}}},serverreward={gjwf_r1=462,props_p8750=9},num=1},   --
        {level="1,9,1",re={g={{r1=496,index=1}},p={{p8750=9,index=2}}},serverreward={gjwf_r1=496,props_p8750=9},num=1},   --
        {level="1,9,2",re={g={{r1=513,index=1}},p={{p8750=9,index=2}}},serverreward={gjwf_r1=513,props_p8750=9},num=1},   --
        {level="1,9,3",re={g={{r1=530,index=1}},p={{p8750=9,index=2}}},serverreward={gjwf_r1=530,props_p8750=9},num=1},   --
        {level="1,9,4",re={g={{r1=547,index=1}},p={{p8750=9,index=2}}},serverreward={gjwf_r1=547,props_p8750=9},num=1},   --
        {level="1,9,5",re={g={{r1=564,index=1}},p={{p8750=9,index=2}}},serverreward={gjwf_r1=564,props_p8750=9},num=1},   --
        {level="1,9,6",re={g={{r1=580,index=1}},p={{p8750=10,index=2}}},serverreward={gjwf_r1=580,props_p8750=10},num=1},   --
        {level="1,9,7",re={g={{r1=597,index=1}},p={{p8750=10,index=2}}},serverreward={gjwf_r1=597,props_p8750=10},num=1},   --
        {level="1,9,8",re={g={{r1=614,index=1}},p={{p8750=10,index=2}}},serverreward={gjwf_r1=614,props_p8750=10},num=1},   --
        {level="1,9,9",re={g={{r1=631,index=1}},p={{p8750=10,index=2}}},serverreward={gjwf_r1=631,props_p8750=10},num=1},   --
        {level="1,9,10",re={g={{r1=648,index=1}},p={{p8750=10,index=2}}},serverreward={gjwf_r1=648,props_p8750=10},num=1},   --
        {level="1,10,1",re={g={{r1=673,index=1}},p={{p8750=10,index=2}}},serverreward={gjwf_r1=673,props_p8750=10},num=1},   --
        {level="1,10,2",re={g={{r1=693,index=1}},p={{p8750=10,index=2}}},serverreward={gjwf_r1=693,props_p8750=10},num=1},   --
        {level="1,10,3",re={g={{r1=712,index=1}},p={{p8750=10,index=2}}},serverreward={gjwf_r1=712,props_p8750=10},num=1},   --
        {level="1,10,4",re={g={{r1=732,index=1}},p={{p8750=10,index=2}}},serverreward={gjwf_r1=732,props_p8750=10},num=1},   --
        {level="1,10,5",re={g={{r1=751,index=1}},p={{p8750=11,index=2}}},serverreward={gjwf_r1=751,props_p8750=11},num=1},   --
        {level="1,10,6",re={g={{r1=770,index=1}},p={{p8750=11,index=2}}},serverreward={gjwf_r1=770,props_p8750=11},num=1},   --
        {level="1,10,7",re={g={{r1=790,index=1}},p={{p8750=11,index=2}}},serverreward={gjwf_r1=790,props_p8750=11},num=1},   --
        {level="1,10,8",re={g={{r1=809,index=1}},p={{p8750=11,index=2}}},serverreward={gjwf_r1=809,props_p8750=11},num=1},   --
        {level="1,10,9",re={g={{r1=829,index=1}},p={{p8750=11,index=2}}},serverreward={gjwf_r1=829,props_p8750=11},num=1},   --
        {level="1,10,10",re={g={{r1=848,index=1}},p={{p8750=11,index=2}}},serverreward={gjwf_r1=848,props_p8750=11},num=1},   --
        {level="2,1,1",re={g={{r1=876,index=1}},p={{p8750=11,index=2}}},serverreward={gjwf_r1=876,props_p8750=11},num=1},   --
        {level="2,1,2",re={g={{r1=897,index=1}},p={{p8750=11,index=2}}},serverreward={gjwf_r1=897,props_p8750=11},num=1},   --
        {level="2,1,3",re={g={{r1=919,index=1}},p={{p8750=12,index=2}}},serverreward={gjwf_r1=919,props_p8750=12},num=1},   --
        {level="2,1,4",re={g={{r1=941,index=1}},p={{p8750=12,index=2}}},serverreward={gjwf_r1=941,props_p8750=12},num=1},   --
        {level="2,1,5",re={g={{r1=963,index=1}},p={{p8750=12,index=2}}},serverreward={gjwf_r1=963,props_p8750=12},num=1},   --
        {level="2,1,6",re={g={{r1=985,index=1}},p={{p8750=12,index=2}}},serverreward={gjwf_r1=985,props_p8750=12},num=1},   --
        {level="2,1,7",re={g={{r1=1006,index=1}},p={{p8750=12,index=2}}},serverreward={gjwf_r1=1006,props_p8750=12},num=1},   --
        {level="2,1,8",re={g={{r1=1028,index=1}},p={{p8750=12,index=2}}},serverreward={gjwf_r1=1028,props_p8750=12},num=1},   --
        {level="2,1,9",re={g={{r1=1050,index=1}},p={{p8750=12,index=2}}},serverreward={gjwf_r1=1050,props_p8750=12},num=1},   --
        {level="2,1,10",re={g={{r1=1072,index=1}},p={{p8750=12,index=2}}},serverreward={gjwf_r1=1072,props_p8750=12},num=1},   --
        {level="2,2,1",re={g={{r1=1102,index=1}},p={{p8750=13,index=2}}},serverreward={gjwf_r1=1102,props_p8750=13},num=1},   --
        {level="2,2,2",re={g={{r1=1126,index=1}},p={{p8750=13,index=2}}},serverreward={gjwf_r1=1126,props_p8750=13},num=1},   --
        {level="2,2,3",re={g={{r1=1150,index=1}},p={{p8750=13,index=2}}},serverreward={gjwf_r1=1150,props_p8750=13},num=1},   --
        {level="2,2,4",re={g={{r1=1175,index=1}},p={{p8750=13,index=2}}},serverreward={gjwf_r1=1175,props_p8750=13},num=1},   --
        {level="2,2,5",re={g={{r1=1199,index=1}},p={{p8750=13,index=2}}},serverreward={gjwf_r1=1199,props_p8750=13},num=1},   --
        {level="2,2,6",re={g={{r1=1223,index=1}},p={{p8750=13,index=2}}},serverreward={gjwf_r1=1223,props_p8750=13},num=1},   --
        {level="2,2,7",re={g={{r1=1247,index=1}},p={{p8750=13,index=2}}},serverreward={gjwf_r1=1247,props_p8750=13},num=1},   --
        {level="2,2,8",re={g={{r1=1271,index=1}},p={{p8750=13,index=2}}},serverreward={gjwf_r1=1271,props_p8750=13},num=1},   --
        {level="2,2,9",re={g={{r1=1296,index=1}},p={{p8750=13,index=2}}},serverreward={gjwf_r1=1296,props_p8750=13},num=1},   --
        {level="2,2,10",re={g={{r1=1320,index=1}},p={{p8750=14,index=2}}},serverreward={gjwf_r1=1320,props_p8750=14},num=1},   --
        {level="2,3,1",re={g={{r1=1351,index=1}},p={{p8750=14,index=2}}},serverreward={gjwf_r1=1351,props_p8750=14},num=1},   --
        {level="2,3,2",re={g={{r1=1377,index=1}},p={{p8750=14,index=2}}},serverreward={gjwf_r1=1377,props_p8750=14},num=1},   --
        {level="2,3,3",re={g={{r1=1403,index=1}},p={{p8750=14,index=2}}},serverreward={gjwf_r1=1403,props_p8750=14},num=1},   --
        {level="2,3,4",re={g={{r1=1430,index=1}},p={{p8750=14,index=2}}},serverreward={gjwf_r1=1430,props_p8750=14},num=1},   --
        {level="2,3,5",re={g={{r1=1456,index=1}},p={{p8750=14,index=2}}},serverreward={gjwf_r1=1456,props_p8750=14},num=1},   --
        {level="2,3,6",re={g={{r1=1482,index=1}},p={{p8750=14,index=2}}},serverreward={gjwf_r1=1482,props_p8750=14},num=1},   --
        {level="2,3,7",re={g={{r1=1508,index=1}},p={{p8750=14,index=2}}},serverreward={gjwf_r1=1508,props_p8750=14},num=1},   --
        {level="2,3,8",re={g={{r1=1534,index=1}},p={{p8750=15,index=2}}},serverreward={gjwf_r1=1534,props_p8750=15},num=1},   --
        {level="2,3,9",re={g={{r1=1561,index=1}},p={{p8750=15,index=2}}},serverreward={gjwf_r1=1561,props_p8750=15},num=1},   --
        {level="2,3,10",re={g={{r1=1587,index=1}},p={{p8750=15,index=2}}},serverreward={gjwf_r1=1587,props_p8750=15},num=1},   --
        {level="2,4,1",re={g={{r1=1621,index=1}},p={{p8750=15,index=2}}},serverreward={gjwf_r1=1621,props_p8750=15},num=1},   --
        {level="2,4,2",re={g={{r1=1649,index=1}},p={{p8750=15,index=2}}},serverreward={gjwf_r1=1649,props_p8750=15},num=1},   --
        {level="2,4,3",re={g={{r1=1677,index=1}},p={{p8750=15,index=2}}},serverreward={gjwf_r1=1677,props_p8750=15},num=1},   --
        {level="2,4,4",re={g={{r1=1706,index=1}},p={{p8750=15,index=2}}},serverreward={gjwf_r1=1706,props_p8750=15},num=1},   --
        {level="2,4,5",re={g={{r1=1734,index=1}},p={{p8750=15,index=2}}},serverreward={gjwf_r1=1734,props_p8750=15},num=1},   --
        {level="2,4,6",re={g={{r1=1763,index=1}},p={{p8750=16,index=2}}},serverreward={gjwf_r1=1763,props_p8750=16},num=1},   --
        {level="2,4,7",re={g={{r1=1791,index=1}},p={{p8750=16,index=2}}},serverreward={gjwf_r1=1791,props_p8750=16},num=1},   --
        {level="2,4,8",re={g={{r1=1819,index=1}},p={{p8750=16,index=2}}},serverreward={gjwf_r1=1819,props_p8750=16},num=1},   --
        {level="2,4,9",re={g={{r1=1848,index=1}},p={{p8750=16,index=2}}},serverreward={gjwf_r1=1848,props_p8750=16},num=1},   --
        {level="2,4,10",re={g={{r1=1876,index=1}},p={{p8750=16,index=2}}},serverreward={gjwf_r1=1876,props_p8750=16},num=1},   --
        {level="2,5,1",re={g={{r1=1913,index=1}},p={{p8750=16,index=2}}},serverreward={gjwf_r1=1913,props_p8750=16},num=1},   --
        {level="2,5,2",re={g={{r1=1944,index=1}},p={{p8750=16,index=2}}},serverreward={gjwf_r1=1944,props_p8750=16},num=1},   --
        {level="2,5,3",re={g={{r1=1975,index=1}},p={{p8750=16,index=2}}},serverreward={gjwf_r1=1975,props_p8750=16},num=1},   --
        {level="2,5,4",re={g={{r1=2005,index=1}},p={{p8750=16,index=2}}},serverreward={gjwf_r1=2005,props_p8750=16},num=1},   --
        {level="2,5,5",re={g={{r1=2036,index=1}},p={{p8750=17,index=2}}},serverreward={gjwf_r1=2036,props_p8750=17},num=1},   --
        {level="2,5,6",re={g={{r1=2067,index=1}},p={{p8750=17,index=2}}},serverreward={gjwf_r1=2067,props_p8750=17},num=1},   --
        {level="2,5,7",re={g={{r1=2098,index=1}},p={{p8750=17,index=2}}},serverreward={gjwf_r1=2098,props_p8750=17},num=1},   --
        {level="2,5,8",re={g={{r1=2129,index=1}},p={{p8750=17,index=2}}},serverreward={gjwf_r1=2129,props_p8750=17},num=1},   --
        {level="2,5,9",re={g={{r1=2159,index=1}},p={{p8750=17,index=2}}},serverreward={gjwf_r1=2159,props_p8750=17},num=1},   --
        {level="2,5,10",re={g={{r1=2190,index=1}},p={{p8750=17,index=2}}},serverreward={gjwf_r1=2190,props_p8750=17},num=1},   --
        {level="2,6,1",re={g={{r1=2227,index=1}},p={{p8750=17,index=2}}},serverreward={gjwf_r1=2227,props_p8750=17},num=1},   --
        {level="2,6,2",re={g={{r1=2260,index=1}},p={{p8750=17,index=2}}},serverreward={gjwf_r1=2260,props_p8750=17},num=1},   --
        {level="2,6,3",re={g={{r1=2292,index=1}},p={{p8750=18,index=2}}},serverreward={gjwf_r1=2292,props_p8750=18},num=1},   --
        {level="2,6,4",re={g={{r1=2325,index=1}},p={{p8750=18,index=2}}},serverreward={gjwf_r1=2325,props_p8750=18},num=1},   --
        {level="2,6,5",re={g={{r1=2358,index=1}},p={{p8750=18,index=2}}},serverreward={gjwf_r1=2358,props_p8750=18},num=1},   --
        {level="2,6,6",re={g={{r1=2390,index=1}},p={{p8750=18,index=2}}},serverreward={gjwf_r1=2390,props_p8750=18},num=1},   --
        {level="2,6,7",re={g={{r1=2423,index=1}},p={{p8750=18,index=2}}},serverreward={gjwf_r1=2423,props_p8750=18},num=1},   --
        {level="2,6,8",re={g={{r1=2455,index=1}},p={{p8750=18,index=2}}},serverreward={gjwf_r1=2455,props_p8750=18},num=1},   --
        {level="2,6,9",re={g={{r1=2488,index=1}},p={{p8750=18,index=2}}},serverreward={gjwf_r1=2488,props_p8750=18},num=1},   --
        {level="2,6,10",re={g={{r1=2521,index=1}},p={{p8750=18,index=2}}},serverreward={gjwf_r1=2521,props_p8750=18},num=1},   --
        {level="2,7,1",re={g={{r1=2561,index=1}},p={{p8750=19,index=2}}},serverreward={gjwf_r1=2561,props_p8750=19},num=1},   --
        {level="2,7,2",re={g={{r1=2596,index=1}},p={{p8750=19,index=2}}},serverreward={gjwf_r1=2596,props_p8750=19},num=1},   --
        {level="2,7,3",re={g={{r1=2630,index=1}},p={{p8750=19,index=2}}},serverreward={gjwf_r1=2630,props_p8750=19},num=1},   --
        {level="2,7,4",re={g={{r1=2665,index=1}},p={{p8750=19,index=2}}},serverreward={gjwf_r1=2665,props_p8750=19},num=1},   --
        {level="2,7,5",re={g={{r1=2700,index=1}},p={{p8750=19,index=2}}},serverreward={gjwf_r1=2700,props_p8750=19},num=1},   --
        {level="2,7,6",re={g={{r1=2735,index=1}},p={{p8750=19,index=2}}},serverreward={gjwf_r1=2735,props_p8750=19},num=1},   --
        {level="2,7,7",re={g={{r1=2770,index=1}},p={{p8750=19,index=2}}},serverreward={gjwf_r1=2770,props_p8750=19},num=1},   --
        {level="2,7,8",re={g={{r1=2804,index=1}},p={{p8750=19,index=2}}},serverreward={gjwf_r1=2804,props_p8750=19},num=1},   --
        {level="2,7,9",re={g={{r1=2839,index=1}},p={{p8750=19,index=2}}},serverreward={gjwf_r1=2839,props_p8750=19},num=1},   --
        {level="2,7,10",re={g={{r1=2874,index=1}},p={{p8750=20,index=2}}},serverreward={gjwf_r1=2874,props_p8750=20},num=1},   --
        {level="2,8,1",re={g={{r1=2916,index=1}},p={{p8750=20,index=2}}},serverreward={gjwf_r1=2916,props_p8750=20},num=1},   --
        {level="2,8,2",re={g={{r1=2953,index=1}},p={{p8750=20,index=2}}},serverreward={gjwf_r1=2953,props_p8750=20},num=1},   --
        {level="2,8,3",re={g={{r1=2990,index=1}},p={{p8750=20,index=2}}},serverreward={gjwf_r1=2990,props_p8750=20},num=1},   --
        {level="2,8,4",re={g={{r1=3027,index=1}},p={{p8750=20,index=2}}},serverreward={gjwf_r1=3027,props_p8750=20},num=1},   --
        {level="2,8,5",re={g={{r1=3064,index=1}},p={{p8750=20,index=2}}},serverreward={gjwf_r1=3064,props_p8750=20},num=1},   --
        {level="2,8,6",re={g={{r1=3101,index=1}},p={{p8750=20,index=2}}},serverreward={gjwf_r1=3101,props_p8750=20},num=1},   --
        {level="2,8,7",re={g={{r1=3138,index=1}},p={{p8750=20,index=2}}},serverreward={gjwf_r1=3138,props_p8750=20},num=1},   --
        {level="2,8,8",re={g={{r1=3175,index=1}},p={{p8750=21,index=2}}},serverreward={gjwf_r1=3175,props_p8750=21},num=1},   --
        {level="2,8,9",re={g={{r1=3212,index=1}},p={{p8750=21,index=2}}},serverreward={gjwf_r1=3212,props_p8750=21},num=1},   --
        {level="2,8,10",re={g={{r1=3249,index=1}},p={{p8750=21,index=2}}},serverreward={gjwf_r1=3249,props_p8750=21},num=1},   --
        {level="2,9,1",re={g={{r1=3293,index=1}},p={{p8750=21,index=2}}},serverreward={gjwf_r1=3293,props_p8750=21},num=1},   --
        {level="2,9,2",re={g={{r1=3332,index=1}},p={{p8750=21,index=2}}},serverreward={gjwf_r1=3332,props_p8750=21},num=1},   --
        {level="2,9,3",re={g={{r1=3370,index=1}},p={{p8750=21,index=2}}},serverreward={gjwf_r1=3370,props_p8750=21},num=1},   --
        {level="2,9,4",re={g={{r1=3409,index=1}},p={{p8750=21,index=2}}},serverreward={gjwf_r1=3409,props_p8750=21},num=1},   --
        {level="2,9,5",re={g={{r1=3448,index=1}},p={{p8750=21,index=2}}},serverreward={gjwf_r1=3448,props_p8750=21},num=1},   --
        {level="2,9,6",re={g={{r1=3487,index=1}},p={{p8750=22,index=2}}},serverreward={gjwf_r1=3487,props_p8750=22},num=1},   --
        {level="2,9,7",re={g={{r1=3526,index=1}},p={{p8750=22,index=2}}},serverreward={gjwf_r1=3526,props_p8750=22},num=1},   --
        {level="2,9,8",re={g={{r1=3564,index=1}},p={{p8750=22,index=2}}},serverreward={gjwf_r1=3564,props_p8750=22},num=1},   --
        {level="2,9,9",re={g={{r1=3603,index=1}},p={{p8750=22,index=2}}},serverreward={gjwf_r1=3603,props_p8750=22},num=1},   --
        {level="2,9,10",re={g={{r1=3642,index=1}},p={{p8750=22,index=2}}},serverreward={gjwf_r1=3642,props_p8750=22},num=1},   --
        {level="2,10,1",re={g={{r1=3688,index=1}},p={{p8750=22,index=2}}},serverreward={gjwf_r1=3688,props_p8750=22},num=1},   --
        {level="2,10,2",re={g={{r1=3729,index=1}},p={{p8750=22,index=2}}},serverreward={gjwf_r1=3729,props_p8750=22},num=1},   --
        {level="2,10,3",re={g={{r1=3770,index=1}},p={{p8750=22,index=2}}},serverreward={gjwf_r1=3770,props_p8750=22},num=1},   --
        {level="2,10,4",re={g={{r1=3811,index=1}},p={{p8750=22,index=2}}},serverreward={gjwf_r1=3811,props_p8750=22},num=1},   --
        {level="2,10,5",re={g={{r1=3852,index=1}},p={{p8750=23,index=2}}},serverreward={gjwf_r1=3852,props_p8750=23},num=1},   --
        {level="2,10,6",re={g={{r1=3893,index=1}},p={{p8750=23,index=2}}},serverreward={gjwf_r1=3893,props_p8750=23},num=1},   --
        {level="2,10,7",re={g={{r1=3934,index=1}},p={{p8750=23,index=2}}},serverreward={gjwf_r1=3934,props_p8750=23},num=1},   --
        {level="2,10,8",re={g={{r1=3975,index=1}},p={{p8750=23,index=2}}},serverreward={gjwf_r1=3975,props_p8750=23},num=1},   --
        {level="2,10,9",re={g={{r1=4016,index=1}},p={{p8750=23,index=2}}},serverreward={gjwf_r1=4016,props_p8750=23},num=1},   --
        {level="2,10,10",re={g={{r1=4057,index=1}},p={{p8750=23,index=2}}},serverreward={gjwf_r1=4057,props_p8750=23},num=1},   --
        {level="3,1,1",re={g={{r1=4105,index=1}},p={{p8750=23,index=2}}},serverreward={gjwf_r1=4105,props_p8750=23},num=1},   --
        {level="3,1,2",re={g={{r1=4147,index=1}},p={{p8750=23,index=2}}},serverreward={gjwf_r1=4147,props_p8750=23},num=1},   --
        {level="3,1,3",re={g={{r1=4190,index=1}},p={{p8750=24,index=2}}},serverreward={gjwf_r1=4190,props_p8750=24},num=1},   --
        {level="3,1,4",re={g={{r1=4233,index=1}},p={{p8750=24,index=2}}},serverreward={gjwf_r1=4233,props_p8750=24},num=1},   --
        {level="3,1,5",re={g={{r1=4276,index=1}},p={{p8750=24,index=2}}},serverreward={gjwf_r1=4276,props_p8750=24},num=1},   --
        {level="3,1,6",re={g={{r1=4319,index=1}},p={{p8750=24,index=2}}},serverreward={gjwf_r1=4319,props_p8750=24},num=1},   --
        {level="3,1,7",re={g={{r1=4361,index=1}},p={{p8750=24,index=2}}},serverreward={gjwf_r1=4361,props_p8750=24},num=1},   --
        {level="3,1,8",re={g={{r1=4404,index=1}},p={{p8750=24,index=2}}},serverreward={gjwf_r1=4404,props_p8750=24},num=1},   --
        {level="3,1,9",re={g={{r1=4447,index=1}},p={{p8750=24,index=2}}},serverreward={gjwf_r1=4447,props_p8750=24},num=1},   --
        {level="3,1,10",re={g={{r1=4490,index=1}},p={{p8750=24,index=2}}},serverreward={gjwf_r1=4490,props_p8750=24},num=1},   --
        {level="3,2,1",re={g={{r1=4540,index=1}},p={{p8750=25,index=2}}},serverreward={gjwf_r1=4540,props_p8750=25},num=1},   --
        {level="3,2,2",re={g={{r1=4584,index=1}},p={{p8750=25,index=2}}},serverreward={gjwf_r1=4584,props_p8750=25},num=1},   --
        {level="3,2,3",re={g={{r1=4629,index=1}},p={{p8750=25,index=2}}},serverreward={gjwf_r1=4629,props_p8750=25},num=1},   --
        {level="3,2,4",re={g={{r1=4674,index=1}},p={{p8750=25,index=2}}},serverreward={gjwf_r1=4674,props_p8750=25},num=1},   --
        {level="3,2,5",re={g={{r1=4719,index=1}},p={{p8750=25,index=2}}},serverreward={gjwf_r1=4719,props_p8750=25},num=1},   --
        {level="3,2,6",re={g={{r1=4764,index=1}},p={{p8750=25,index=2}}},serverreward={gjwf_r1=4764,props_p8750=25},num=1},   --
        {level="3,2,7",re={g={{r1=4808,index=1}},p={{p8750=25,index=2}}},serverreward={gjwf_r1=4808,props_p8750=25},num=1},   --
        {level="3,2,8",re={g={{r1=4853,index=1}},p={{p8750=25,index=2}}},serverreward={gjwf_r1=4853,props_p8750=25},num=1},   --
        {level="3,2,9",re={g={{r1=4898,index=1}},p={{p8750=25,index=2}}},serverreward={gjwf_r1=4898,props_p8750=25},num=1},   --
        {level="3,2,10",re={g={{r1=4943,index=1}},p={{p8750=26,index=2}}},serverreward={gjwf_r1=4943,props_p8750=26},num=1},   --
        {level="3,3,1",re={g={{r1=4995,index=1}},p={{p8750=26,index=2}}},serverreward={gjwf_r1=4995,props_p8750=26},num=1},   --
        {level="3,3,2",re={g={{r1=5041,index=1}},p={{p8750=26,index=2}}},serverreward={gjwf_r1=5041,props_p8750=26},num=1},   --
        {level="3,3,3",re={g={{r1=5088,index=1}},p={{p8750=26,index=2}}},serverreward={gjwf_r1=5088,props_p8750=26},num=1},   --
        {level="3,3,4",re={g={{r1=5135,index=1}},p={{p8750=26,index=2}}},serverreward={gjwf_r1=5135,props_p8750=26},num=1},   --
        {level="3,3,5",re={g={{r1=5182,index=1}},p={{p8750=26,index=2}}},serverreward={gjwf_r1=5182,props_p8750=26},num=1},   --
        {level="3,3,6",re={g={{r1=5229,index=1}},p={{p8750=26,index=2}}},serverreward={gjwf_r1=5229,props_p8750=26},num=1},   --
        {level="3,3,7",re={g={{r1=5275,index=1}},p={{p8750=26,index=2}}},serverreward={gjwf_r1=5275,props_p8750=26},num=1},   --
        {level="3,3,8",re={g={{r1=5322,index=1}},p={{p8750=27,index=2}}},serverreward={gjwf_r1=5322,props_p8750=27},num=1},   --
        {level="3,3,9",re={g={{r1=5369,index=1}},p={{p8750=27,index=2}}},serverreward={gjwf_r1=5369,props_p8750=27},num=1},   --
        {level="3,3,10",re={g={{r1=5416,index=1}},p={{p8750=27,index=2}}},serverreward={gjwf_r1=5416,props_p8750=27},num=1},   --
        {level="3,4,1",re={g={{r1=5469,index=1}},p={{p8750=27,index=2}}},serverreward={gjwf_r1=5469,props_p8750=27},num=1},   --
        {level="3,4,2",re={g={{r1=5517,index=1}},p={{p8750=27,index=2}}},serverreward={gjwf_r1=5517,props_p8750=27},num=1},   --
        {level="3,4,3",re={g={{r1=5566,index=1}},p={{p8750=27,index=2}}},serverreward={gjwf_r1=5566,props_p8750=27},num=1},   --
        {level="3,4,4",re={g={{r1=5615,index=1}},p={{p8750=27,index=2}}},serverreward={gjwf_r1=5615,props_p8750=27},num=1},   --
        {level="3,4,5",re={g={{r1=5663,index=1}},p={{p8750=27,index=2}}},serverreward={gjwf_r1=5663,props_p8750=27},num=1},   --
        {level="3,4,6",re={g={{r1=5712,index=1}},p={{p8750=28,index=2}}},serverreward={gjwf_r1=5712,props_p8750=28},num=1},   --
        {level="3,4,7",re={g={{r1=5760,index=1}},p={{p8750=28,index=2}}},serverreward={gjwf_r1=5760,props_p8750=28},num=1},   --
        {level="3,4,8",re={g={{r1=5809,index=1}},p={{p8750=28,index=2}}},serverreward={gjwf_r1=5809,props_p8750=28},num=1},   --
        {level="3,4,9",re={g={{r1=5858,index=1}},p={{p8750=28,index=2}}},serverreward={gjwf_r1=5858,props_p8750=28},num=1},   --
        {level="3,4,10",re={g={{r1=5906,index=1}},p={{p8750=28,index=2}}},serverreward={gjwf_r1=5906,props_p8750=28},num=1},   --
        {level="3,5,1",re={g={{r1=5962,index=1}},p={{p8750=28,index=2}}},serverreward={gjwf_r1=5962,props_p8750=28},num=1},   --
        {level="3,5,2",re={g={{r1=6012,index=1}},p={{p8750=28,index=2}}},serverreward={gjwf_r1=6012,props_p8750=28},num=1},   --
        {level="3,5,3",re={g={{r1=6063,index=1}},p={{p8750=28,index=2}}},serverreward={gjwf_r1=6063,props_p8750=28},num=1},   --
        {level="3,5,4",re={g={{r1=6113,index=1}},p={{p8750=28,index=2}}},serverreward={gjwf_r1=6113,props_p8750=28},num=1},   --
        {level="3,5,5",re={g={{r1=6164,index=1}},p={{p8750=29,index=2}}},serverreward={gjwf_r1=6164,props_p8750=29},num=1},   --
        {level="3,5,6",re={g={{r1=6215,index=1}},p={{p8750=29,index=2}}},serverreward={gjwf_r1=6215,props_p8750=29},num=1},   --
        {level="3,5,7",re={g={{r1=6265,index=1}},p={{p8750=29,index=2}}},serverreward={gjwf_r1=6265,props_p8750=29},num=1},   --
        {level="3,5,8",re={g={{r1=6316,index=1}},p={{p8750=29,index=2}}},serverreward={gjwf_r1=6316,props_p8750=29},num=1},   --
        {level="3,5,9",re={g={{r1=6366,index=1}},p={{p8750=29,index=2}}},serverreward={gjwf_r1=6366,props_p8750=29},num=1},   --
        {level="3,5,10",re={g={{r1=6417,index=1}},p={{p8750=29,index=2}}},serverreward={gjwf_r1=6417,props_p8750=29},num=1},   --
        {level="3,6,1",re={g={{r1=6474,index=1}},p={{p8750=29,index=2}}},serverreward={gjwf_r1=6474,props_p8750=29},num=1},   --
        {level="3,6,2",re={g={{r1=6526,index=1}},p={{p8750=29,index=2}}},serverreward={gjwf_r1=6526,props_p8750=29},num=1},   --
        {level="3,6,3",re={g={{r1=6579,index=1}},p={{p8750=30,index=2}}},serverreward={gjwf_r1=6579,props_p8750=30},num=1},   --
        {level="3,6,4",re={g={{r1=6631,index=1}},p={{p8750=30,index=2}}},serverreward={gjwf_r1=6631,props_p8750=30},num=1},   --
        {level="3,6,5",re={g={{r1=6684,index=1}},p={{p8750=30,index=2}}},serverreward={gjwf_r1=6684,props_p8750=30},num=1},   --
        {level="3,6,6",re={g={{r1=6736,index=1}},p={{p8750=30,index=2}}},serverreward={gjwf_r1=6736,props_p8750=30},num=1},   --
        {level="3,6,7",re={g={{r1=6788,index=1}},p={{p8750=30,index=2}}},serverreward={gjwf_r1=6788,props_p8750=30},num=1},   --
        {level="3,6,8",re={g={{r1=6841,index=1}},p={{p8750=30,index=2}}},serverreward={gjwf_r1=6841,props_p8750=30},num=1},   --
        {level="3,6,9",re={g={{r1=6893,index=1}},p={{p8750=30,index=2}}},serverreward={gjwf_r1=6893,props_p8750=30},num=1},   --
        {level="3,6,10",re={g={{r1=6946,index=1}},p={{p8750=30,index=2}}},serverreward={gjwf_r1=6946,props_p8750=30},num=1},   --
        {level="3,7,1",re={g={{r1=7004,index=1}},p={{p8750=31,index=2}}},serverreward={gjwf_r1=7004,props_p8750=31},num=1},   --
        {level="3,7,2",re={g={{r1=7058,index=1}},p={{p8750=31,index=2}}},serverreward={gjwf_r1=7058,props_p8750=31},num=1},   --
        {level="3,7,3",re={g={{r1=7113,index=1}},p={{p8750=31,index=2}}},serverreward={gjwf_r1=7113,props_p8750=31},num=1},   --
        {level="3,7,4",re={g={{r1=7167,index=1}},p={{p8750=31,index=2}}},serverreward={gjwf_r1=7167,props_p8750=31},num=1},   --
        {level="3,7,5",re={g={{r1=7221,index=1}},p={{p8750=31,index=2}}},serverreward={gjwf_r1=7221,props_p8750=31},num=1},   --
        {level="3,7,6",re={g={{r1=7275,index=1}},p={{p8750=31,index=2}}},serverreward={gjwf_r1=7275,props_p8750=31},num=1},   --
        {level="3,7,7",re={g={{r1=7329,index=1}},p={{p8750=31,index=2}}},serverreward={gjwf_r1=7329,props_p8750=31},num=1},   --
        {level="3,7,8",re={g={{r1=7384,index=1}},p={{p8750=31,index=2}}},serverreward={gjwf_r1=7384,props_p8750=31},num=1},   --
        {level="3,7,9",re={g={{r1=7438,index=1}},p={{p8750=31,index=2}}},serverreward={gjwf_r1=7438,props_p8750=31},num=1},   --
        {level="3,7,10",re={g={{r1=7492,index=1}},p={{p8750=32,index=2}}},serverreward={gjwf_r1=7492,props_p8750=32},num=1},   --
        {level="3,8,1",re={g={{r1=7553,index=1}},p={{p8750=32,index=2}}},serverreward={gjwf_r1=7553,props_p8750=32},num=1},   --
        {level="3,8,2",re={g={{r1=7609,index=1}},p={{p8750=32,index=2}}},serverreward={gjwf_r1=7609,props_p8750=32},num=1},   --
        {level="3,8,3",re={g={{r1=7666,index=1}},p={{p8750=32,index=2}}},serverreward={gjwf_r1=7666,props_p8750=32},num=1},   --
        {level="3,8,4",re={g={{r1=7722,index=1}},p={{p8750=32,index=2}}},serverreward={gjwf_r1=7722,props_p8750=32},num=1},   --
        {level="3,8,5",re={g={{r1=7778,index=1}},p={{p8750=32,index=2}}},serverreward={gjwf_r1=7778,props_p8750=32},num=1},   --
        {level="3,8,6",re={g={{r1=7834,index=1}},p={{p8750=32,index=2}}},serverreward={gjwf_r1=7834,props_p8750=32},num=1},   --
        {level="3,8,7",re={g={{r1=7890,index=1}},p={{p8750=32,index=2}}},serverreward={gjwf_r1=7890,props_p8750=32},num=1},   --
        {level="3,8,8",re={g={{r1=7947,index=1}},p={{p8750=33,index=2}}},serverreward={gjwf_r1=7947,props_p8750=33},num=1},   --
        {level="3,8,9",re={g={{r1=8003,index=1}},p={{p8750=33,index=2}}},serverreward={gjwf_r1=8003,props_p8750=33},num=1},   --
        {level="3,8,10",re={g={{r1=8059,index=1}},p={{p8750=33,index=2}}},serverreward={gjwf_r1=8059,props_p8750=33},num=1},   --
        {level="3,9,1",re={g={{r1=8121,index=1}},p={{p8750=33,index=2}}},serverreward={gjwf_r1=8121,props_p8750=33},num=1},   --
        {level="3,9,2",re={g={{r1=8178,index=1}},p={{p8750=33,index=2}}},serverreward={gjwf_r1=8178,props_p8750=33},num=1},   --
        {level="3,9,3",re={g={{r1=8236,index=1}},p={{p8750=33,index=2}}},serverreward={gjwf_r1=8236,props_p8750=33},num=1},   --
        {level="3,9,4",re={g={{r1=8294,index=1}},p={{p8750=33,index=2}}},serverreward={gjwf_r1=8294,props_p8750=33},num=1},   --
        {level="3,9,5",re={g={{r1=8352,index=1}},p={{p8750=33,index=2}}},serverreward={gjwf_r1=8352,props_p8750=33},num=1},   --
        {level="3,9,6",re={g={{r1=8410,index=1}},p={{p8750=34,index=2}}},serverreward={gjwf_r1=8410,props_p8750=34},num=1},   --
        {level="3,9,7",re={g={{r1=8467,index=1}},p={{p8750=34,index=2}}},serverreward={gjwf_r1=8467,props_p8750=34},num=1},   --
        {level="3,9,8",re={g={{r1=8525,index=1}},p={{p8750=34,index=2}}},serverreward={gjwf_r1=8525,props_p8750=34},num=1},   --
        {level="3,9,9",re={g={{r1=8583,index=1}},p={{p8750=34,index=2}}},serverreward={gjwf_r1=8583,props_p8750=34},num=1},   --
        {level="3,9,10",re={g={{r1=8641,index=1}},p={{p8750=34,index=2}}},serverreward={gjwf_r1=8641,props_p8750=34},num=1},   --
        {level="3,10,1",re={g={{r1=8706,index=1}},p={{p8750=34,index=2}}},serverreward={gjwf_r1=8706,props_p8750=34},num=1},   --
        {level="3,10,2",re={g={{r1=8765,index=1}},p={{p8750=34,index=2}}},serverreward={gjwf_r1=8765,props_p8750=34},num=1},   --
        {level="3,10,3",re={g={{r1=8825,index=1}},p={{p8750=34,index=2}}},serverreward={gjwf_r1=8825,props_p8750=34},num=1},   --
        {level="3,10,4",re={g={{r1=8885,index=1}},p={{p8750=34,index=2}}},serverreward={gjwf_r1=8885,props_p8750=34},num=1},   --
        {level="3,10,5",re={g={{r1=8945,index=1}},p={{p8750=35,index=2}}},serverreward={gjwf_r1=8945,props_p8750=35},num=1},   --
        {level="3,10,6",re={g={{r1=9005,index=1}},p={{p8750=35,index=2}}},serverreward={gjwf_r1=9005,props_p8750=35},num=1},   --
        {level="3,10,7",re={g={{r1=9064,index=1}},p={{p8750=35,index=2}}},serverreward={gjwf_r1=9064,props_p8750=35},num=1},   --
        {level="3,10,8",re={g={{r1=9124,index=1}},p={{p8750=35,index=2}}},serverreward={gjwf_r1=9124,props_p8750=35},num=1},   --
        {level="3,10,9",re={g={{r1=9184,index=1}},p={{p8750=35,index=2}}},serverreward={gjwf_r1=9184,props_p8750=35},num=1},   --
        {level="3,10,10",re={g={{r1=9244,index=1}},p={{p8750=35,index=2}}},serverreward={gjwf_r1=9244,props_p8750=35},num=1},   --
        {level="4,1,1",re={g={{r1=9310,index=1}},p={{p8750=35,index=2}}},serverreward={gjwf_r1=9310,props_p8750=35},num=1},   --
        {level="4,1,2",re={g={{r1=9371,index=1}},p={{p8750=35,index=2}}},serverreward={gjwf_r1=9371,props_p8750=35},num=1},   --
        {level="4,1,3",re={g={{r1=9433,index=1}},p={{p8750=36,index=2}}},serverreward={gjwf_r1=9433,props_p8750=36},num=1},   --
        {level="4,1,4",re={g={{r1=9495,index=1}},p={{p8750=36,index=2}}},serverreward={gjwf_r1=9495,props_p8750=36},num=1},   --
        {level="4,1,5",re={g={{r1=9556,index=1}},p={{p8750=36,index=2}}},serverreward={gjwf_r1=9556,props_p8750=36},num=1},   --
        {level="4,1,6",re={g={{r1=9618,index=1}},p={{p8750=36,index=2}}},serverreward={gjwf_r1=9618,props_p8750=36},num=1},   --
        {level="4,1,7",re={g={{r1=9679,index=1}},p={{p8750=36,index=2}}},serverreward={gjwf_r1=9679,props_p8750=36},num=1},   --
        {level="4,1,8",re={g={{r1=9741,index=1}},p={{p8750=36,index=2}}},serverreward={gjwf_r1=9741,props_p8750=36},num=1},   --
        {level="4,1,9",re={g={{r1=9803,index=1}},p={{p8750=36,index=2}}},serverreward={gjwf_r1=9803,props_p8750=36},num=1},   --
        {level="4,1,10",re={g={{r1=9864,index=1}},p={{p8750=36,index=2}}},serverreward={gjwf_r1=9864,props_p8750=36},num=1},   --
        {level="4,2,1",re={g={{r1=9931,index=1}},p={{p8750=37,index=2}}},serverreward={gjwf_r1=9931,props_p8750=37},num=1},   --
        {level="4,2,2",re={g={{r1=9995,index=1}},p={{p8750=37,index=2}}},serverreward={gjwf_r1=9995,props_p8750=37},num=1},   --
        {level="4,2,3",re={g={{r1=10058,index=1}},p={{p8750=37,index=2}}},serverreward={gjwf_r1=10058,props_p8750=37},num=1},   --
        {level="4,2,4",re={g={{r1=10121,index=1}},p={{p8750=37,index=2}}},serverreward={gjwf_r1=10121,props_p8750=37},num=1},   --
        {level="4,2,5",re={g={{r1=10184,index=1}},p={{p8750=37,index=2}}},serverreward={gjwf_r1=10184,props_p8750=37},num=1},   --
        {level="4,2,6",re={g={{r1=10247,index=1}},p={{p8750=37,index=2}}},serverreward={gjwf_r1=10247,props_p8750=37},num=1},   --
        {level="4,2,7",re={g={{r1=10311,index=1}},p={{p8750=37,index=2}}},serverreward={gjwf_r1=10311,props_p8750=37},num=1},   --
        {level="4,2,8",re={g={{r1=10374,index=1}},p={{p8750=37,index=2}}},serverreward={gjwf_r1=10374,props_p8750=37},num=1},   --
        {level="4,2,9",re={g={{r1=10437,index=1}},p={{p8750=37,index=2}}},serverreward={gjwf_r1=10437,props_p8750=37},num=1},   --
        {level="4,2,10",re={g={{r1=10500,index=1}},p={{p8750=38,index=2}}},serverreward={gjwf_r1=10500,props_p8750=38},num=1},   --
        {level="4,3,1",re={g={{r1=10570,index=1}},p={{p8750=38,index=2}}},serverreward={gjwf_r1=10570,props_p8750=38},num=1},   --
        {level="4,3,2",re={g={{r1=10636,index=1}},p={{p8750=38,index=2}}},serverreward={gjwf_r1=10636,props_p8750=38},num=1},   --
        {level="4,3,3",re={g={{r1=10701,index=1}},p={{p8750=38,index=2}}},serverreward={gjwf_r1=10701,props_p8750=38},num=1},   --
        {level="4,3,4",re={g={{r1=10766,index=1}},p={{p8750=38,index=2}}},serverreward={gjwf_r1=10766,props_p8750=38},num=1},   --
        {level="4,3,5",re={g={{r1=10831,index=1}},p={{p8750=38,index=2}}},serverreward={gjwf_r1=10831,props_p8750=38},num=1},   --
        {level="4,3,6",re={g={{r1=10896,index=1}},p={{p8750=38,index=2}}},serverreward={gjwf_r1=10896,props_p8750=38},num=1},   --
        {level="4,3,7",re={g={{r1=10962,index=1}},p={{p8750=38,index=2}}},serverreward={gjwf_r1=10962,props_p8750=38},num=1},   --
        {level="4,3,8",re={g={{r1=11027,index=1}},p={{p8750=39,index=2}}},serverreward={gjwf_r1=11027,props_p8750=39},num=1},   --
        {level="4,3,9",re={g={{r1=11092,index=1}},p={{p8750=39,index=2}}},serverreward={gjwf_r1=11092,props_p8750=39},num=1},   --
        {level="4,3,10",re={g={{r1=11157,index=1}},p={{p8750=39,index=2}}},serverreward={gjwf_r1=11157,props_p8750=39},num=1},   --
        {level="4,4,1",re={g={{r1=11167,index=1}},p={{p8750=39,index=2}}},serverreward={gjwf_r1=11167,props_p8750=39},num=1},   --
        {level="4,4,2",re={g={{r1=11177,index=1}},p={{p8750=39,index=2}}},serverreward={gjwf_r1=11177,props_p8750=39},num=1},   --
        {level="4,4,3",re={g={{r1=11187,index=1}},p={{p8750=39,index=2}}},serverreward={gjwf_r1=11187,props_p8750=39},num=1},   --
        {level="4,4,4",re={g={{r1=11197,index=1}},p={{p8750=39,index=2}}},serverreward={gjwf_r1=11197,props_p8750=39},num=1},   --
        {level="4,4,5",re={g={{r1=11207,index=1}},p={{p8750=39,index=2}}},serverreward={gjwf_r1=11207,props_p8750=39},num=1},   --
        {level="4,4,6",re={g={{r1=11217,index=1}},p={{p8750=40,index=2}}},serverreward={gjwf_r1=11217,props_p8750=40},num=1},   --
        {level="4,4,7",re={g={{r1=11227,index=1}},p={{p8750=40,index=2}}},serverreward={gjwf_r1=11227,props_p8750=40},num=1},   --
        {level="4,4,8",re={g={{r1=11237,index=1}},p={{p8750=40,index=2}}},serverreward={gjwf_r1=11237,props_p8750=40},num=1},   --
        {level="4,4,9",re={g={{r1=11247,index=1}},p={{p8750=40,index=2}}},serverreward={gjwf_r1=11247,props_p8750=40},num=1},   --
        {level="4,4,10",re={g={{r1=11257,index=1}},p={{p8750=40,index=2}}},serverreward={gjwf_r1=11257,props_p8750=40},num=1},   --
        {level="4,5,1",re={g={{r1=11267,index=1}},p={{p8750=40,index=2}}},serverreward={gjwf_r1=11267,props_p8750=40},num=1},   --
        {level="4,5,2",re={g={{r1=11277,index=1}},p={{p8750=40,index=2}}},serverreward={gjwf_r1=11277,props_p8750=40},num=1},   --
        {level="4,5,3",re={g={{r1=11287,index=1}},p={{p8750=40,index=2}}},serverreward={gjwf_r1=11287,props_p8750=40},num=1},   --
        {level="4,5,4",re={g={{r1=11297,index=1}},p={{p8750=40,index=2}}},serverreward={gjwf_r1=11297,props_p8750=40},num=1},   --
        {level="4,5,5",re={g={{r1=11307,index=1}},p={{p8750=41,index=2}}},serverreward={gjwf_r1=11307,props_p8750=41},num=1},   --
        {level="4,5,6",re={g={{r1=11317,index=1}},p={{p8750=41,index=2}}},serverreward={gjwf_r1=11317,props_p8750=41},num=1},   --
        {level="4,5,7",re={g={{r1=11327,index=1}},p={{p8750=41,index=2}}},serverreward={gjwf_r1=11327,props_p8750=41},num=1},   --
        {level="4,5,8",re={g={{r1=11337,index=1}},p={{p8750=41,index=2}}},serverreward={gjwf_r1=11337,props_p8750=41},num=1},   --
        {level="4,5,9",re={g={{r1=11347,index=1}},p={{p8750=41,index=2}}},serverreward={gjwf_r1=11347,props_p8750=41},num=1},   --
        {level="4,5,10",re={g={{r1=11357,index=1}},p={{p8750=41,index=2}}},serverreward={gjwf_r1=11357,props_p8750=41},num=1},   --
        {level="4,6,1",re={g={{r1=11367,index=1}},p={{p8750=41,index=2}}},serverreward={gjwf_r1=11367,props_p8750=41},num=1},   --
        {level="4,6,2",re={g={{r1=11377,index=1}},p={{p8750=41,index=2}}},serverreward={gjwf_r1=11377,props_p8750=41},num=1},   --
        {level="4,6,3",re={g={{r1=11387,index=1}},p={{p8750=42,index=2}}},serverreward={gjwf_r1=11387,props_p8750=42},num=1},   --
        {level="4,6,4",re={g={{r1=11397,index=1}},p={{p8750=42,index=2}}},serverreward={gjwf_r1=11397,props_p8750=42},num=1},   --
        {level="4,6,5",re={g={{r1=11407,index=1}},p={{p8750=42,index=2}}},serverreward={gjwf_r1=11407,props_p8750=42},num=1},   --
        {level="4,6,6",re={g={{r1=11417,index=1}},p={{p8750=42,index=2}}},serverreward={gjwf_r1=11417,props_p8750=42},num=1},   --
        {level="4,6,7",re={g={{r1=11427,index=1}},p={{p8750=42,index=2}}},serverreward={gjwf_r1=11427,props_p8750=42},num=1},   --
        {level="4,6,8",re={g={{r1=11437,index=1}},p={{p8750=42,index=2}}},serverreward={gjwf_r1=11437,props_p8750=42},num=1},   --
        {level="4,6,9",re={g={{r1=11447,index=1}},p={{p8750=42,index=2}}},serverreward={gjwf_r1=11447,props_p8750=42},num=1},   --
        {level="4,6,10",re={g={{r1=11457,index=1}},p={{p8750=42,index=2}}},serverreward={gjwf_r1=11457,props_p8750=42},num=1},   --
        {level="4,7,1",re={g={{r1=11467,index=1}},p={{p8750=43,index=2}}},serverreward={gjwf_r1=11467,props_p8750=43},num=1},   --
        {level="4,7,2",re={g={{r1=11477,index=1}},p={{p8750=43,index=2}}},serverreward={gjwf_r1=11477,props_p8750=43},num=1},   --
        {level="4,7,3",re={g={{r1=11487,index=1}},p={{p8750=43,index=2}}},serverreward={gjwf_r1=11487,props_p8750=43},num=1},   --
        {level="4,7,4",re={g={{r1=11497,index=1}},p={{p8750=43,index=2}}},serverreward={gjwf_r1=11497,props_p8750=43},num=1},   --
        {level="4,7,5",re={g={{r1=11507,index=1}},p={{p8750=43,index=2}}},serverreward={gjwf_r1=11507,props_p8750=43},num=1},   --
        {level="4,7,6",re={g={{r1=11517,index=1}},p={{p8750=43,index=2}}},serverreward={gjwf_r1=11517,props_p8750=43},num=1},   --
        {level="4,7,7",re={g={{r1=11527,index=1}},p={{p8750=43,index=2}}},serverreward={gjwf_r1=11527,props_p8750=43},num=1},   --
        {level="4,7,8",re={g={{r1=11537,index=1}},p={{p8750=43,index=2}}},serverreward={gjwf_r1=11537,props_p8750=43},num=1},   --
        {level="4,7,9",re={g={{r1=11547,index=1}},p={{p8750=43,index=2}}},serverreward={gjwf_r1=11547,props_p8750=43},num=1},   --
        {level="4,7,10",re={g={{r1=11557,index=1}},p={{p8750=44,index=2}}},serverreward={gjwf_r1=11557,props_p8750=44},num=1},   --
        {level="4,8,1",re={g={{r1=11567,index=1}},p={{p8750=44,index=2}}},serverreward={gjwf_r1=11567,props_p8750=44},num=1},   --
        {level="4,8,2",re={g={{r1=11577,index=1}},p={{p8750=44,index=2}}},serverreward={gjwf_r1=11577,props_p8750=44},num=1},   --
        {level="4,8,3",re={g={{r1=11587,index=1}},p={{p8750=44,index=2}}},serverreward={gjwf_r1=11587,props_p8750=44},num=1},   --
        {level="4,8,4",re={g={{r1=11597,index=1}},p={{p8750=44,index=2}}},serverreward={gjwf_r1=11597,props_p8750=44},num=1},   --
        {level="4,8,5",re={g={{r1=11607,index=1}},p={{p8750=44,index=2}}},serverreward={gjwf_r1=11607,props_p8750=44},num=1},   --
        {level="4,8,6",re={g={{r1=11617,index=1}},p={{p8750=44,index=2}}},serverreward={gjwf_r1=11617,props_p8750=44},num=1},   --
        {level="4,8,7",re={g={{r1=11627,index=1}},p={{p8750=44,index=2}}},serverreward={gjwf_r1=11627,props_p8750=44},num=1},   --
        {level="4,8,8",re={g={{r1=11637,index=1}},p={{p8750=45,index=2}}},serverreward={gjwf_r1=11637,props_p8750=45},num=1},   --
        {level="4,8,9",re={g={{r1=11647,index=1}},p={{p8750=45,index=2}}},serverreward={gjwf_r1=11647,props_p8750=45},num=1},   --
        {level="4,8,10",re={g={{r1=11657,index=1}},p={{p8750=45,index=2}}},serverreward={gjwf_r1=11657,props_p8750=45},num=1},   --
        {level="4,9,1",re={g={{r1=11667,index=1}},p={{p8750=45,index=2}}},serverreward={gjwf_r1=11667,props_p8750=45},num=1},   --
        {level="4,9,2",re={g={{r1=11677,index=1}},p={{p8750=45,index=2}}},serverreward={gjwf_r1=11677,props_p8750=45},num=1},   --
        {level="4,9,3",re={g={{r1=11687,index=1}},p={{p8750=45,index=2}}},serverreward={gjwf_r1=11687,props_p8750=45},num=1},   --
        {level="4,9,4",re={g={{r1=11697,index=1}},p={{p8750=45,index=2}}},serverreward={gjwf_r1=11697,props_p8750=45},num=1},   --
        {level="4,9,5",re={g={{r1=11707,index=1}},p={{p8750=45,index=2}}},serverreward={gjwf_r1=11707,props_p8750=45},num=1},   --
        {level="4,9,6",re={g={{r1=11717,index=1}},p={{p8750=46,index=2}}},serverreward={gjwf_r1=11717,props_p8750=46},num=1},   --
        {level="4,9,7",re={g={{r1=11727,index=1}},p={{p8750=46,index=2}}},serverreward={gjwf_r1=11727,props_p8750=46},num=1},   --
        {level="4,9,8",re={g={{r1=11737,index=1}},p={{p8750=46,index=2}}},serverreward={gjwf_r1=11737,props_p8750=46},num=1},   --
        {level="4,9,9",re={g={{r1=11747,index=1}},p={{p8750=46,index=2}}},serverreward={gjwf_r1=11747,props_p8750=46},num=1},   --
        {level="4,9,10",re={g={{r1=11757,index=1}},p={{p8750=46,index=2}}},serverreward={gjwf_r1=11757,props_p8750=46},num=1},   --
        {level="4,10,1",re={g={{r1=11767,index=1}},p={{p8750=46,index=2}}},serverreward={gjwf_r1=11767,props_p8750=46},num=1},   --
        {level="4,10,2",re={g={{r1=11777,index=1}},p={{p8750=46,index=2}}},serverreward={gjwf_r1=11777,props_p8750=46},num=1},   --
        {level="4,10,3",re={g={{r1=11787,index=1}},p={{p8750=46,index=2}}},serverreward={gjwf_r1=11787,props_p8750=46},num=1},   --
        {level="4,10,4",re={g={{r1=11797,index=1}},p={{p8750=46,index=2}}},serverreward={gjwf_r1=11797,props_p8750=46},num=1},   --
        {level="4,10,5",re={g={{r1=11807,index=1}},p={{p8750=47,index=2}}},serverreward={gjwf_r1=11807,props_p8750=47},num=1},   --
        {level="4,10,6",re={g={{r1=11817,index=1}},p={{p8750=47,index=2}}},serverreward={gjwf_r1=11817,props_p8750=47},num=1},   --
        {level="4,10,7",re={g={{r1=11827,index=1}},p={{p8750=47,index=2}}},serverreward={gjwf_r1=11827,props_p8750=47},num=1},   --
        {level="4,10,8",re={g={{r1=11837,index=1}},p={{p8750=47,index=2}}},serverreward={gjwf_r1=11837,props_p8750=47},num=1},   --
        {level="4,10,9",re={g={{r1=11847,index=1}},p={{p8750=47,index=2}}},serverreward={gjwf_r1=11847,props_p8750=47},num=1},   --
        {level="4,10,10",re={g={{r1=11857,index=1}},p={{p8750=47,index=2}}},serverreward={gjwf_r1=11857,props_p8750=47},num=1},   --
    },
    
    --离线奖励上限
    -- pool : 池
    -- qz : 权重
    leaverewardpool={
        [1]={pool={1,2,3,6,7,8,11,12,13,16,17,18,22,23,27,28,31,101,102,103,106,107,108,111,112,113,116,117,118,122,123,127,128,131},qz={200,200,200,100,100,100,20,20,20,10,10,10,5,5,4,4,2,200,200,200,100,100,100,20,20,20,10,10,10,5,5,4,4,2}},   --    装备
        [2]={pool={2,3,4,6},qz={0,0,0,0}},   --    技能
        [3]={pool={1,2,3,4,5,6,7,8,9,10},qz={0,0,0,0,0,0,0,0,0,0}},   --    宠物
    },
    
    --功能解锁
    -- unlock : 解锁关卡
    openfunction={
        {unlock={2,2}},   --    装备解锁
        {unlock={5,10,15,20,25,30}},   --    技能技能
        {unlock={6,10,15,20,25}},   --    宠物解锁
        {unlock={15}},   --    特性解锁
        {unlock={2}},   --    装备抽卡
        {unlock={5}},   --    技能抽卡
        {unlock={6}},   --    宠物抽卡
        {unlock={7}},   --    副本1
        {unlock={10}},   --    副本2
    },
    
    --技能抽卡花费
    -- num : 抽取数量
    -- cost : 花费
    skillDrawCost={
        {num=15,cost={g={{p3=15,index=1}}},serverreward={gjwf_p3=15}},   --
        {num=35,cost={g={{p3=35,index=1}}},serverreward={gjwf_p3=35}},   --
    },
    
    --佣兵抽卡花费
    -- num : 抽取数量
    -- cost : 花费
    petDrawCost={
        {num=15,cost={g={{p4=15,index=1}}},serverreward={gjwf_p4=15}},   --
        {num=35,cost={g={{p4=35,index=1}}},serverreward={gjwf_p4=35}},   --
    },
    
    --排行奖励
    -- index : 序号
    -- rank : 排名范围
    -- re : 奖励
    rankList={
        {index=1,rank={1},re={g={{p3=35,index=3},{p4=100,index=4},{r1=10000,index=5}},p={{p8746=1,index=1},{p8749=10,index=2}}},serverreward={props_p8746=1,props_p8749=10,gjwf_p3=35,gjwf_p4=100,gjwf_r1=10000}},   --
        {index=2,rank={2,3},re={g={{p3=20,index=3},{p4=70,index=4},{r1=7500,index=5}},p={{p8746=1,index=1},{p8749=8,index=2}}},serverreward={props_p8746=1,props_p8749=8,gjwf_p3=20,gjwf_p4=70,gjwf_r1=7500}},   --
        {index=3,rank={4,5},re={g={{p3=10,index=3},{p4=35,index=4},{r1=5000,index=5}},p={{p8749=5,index=1},{p8750=200,index=2}}},serverreward={props_p8749=5,props_p8750=200,gjwf_p3=10,gjwf_p4=35,gjwf_r1=5000}},   --
        {index=4,rank={6,20},re={g={{p3=5,index=3},{p4=20,index=4},{r1=4000,index=5}},p={{p8749=3,index=1},{p8750=150,index=2}}},serverreward={props_p8749=3,props_p8750=150,gjwf_p3=5,gjwf_p4=20,gjwf_r1=4000}},   --
        {index=5,rank={21,50},re={g={{p3=3,index=3},{p4=10,index=4},{r1=2500,index=5}},p={{p8749=1,index=1},{p8750=100,index=2}}},serverreward={props_p8749=1,props_p8750=100,gjwf_p3=3,gjwf_p4=10,gjwf_r1=2500}},   --
        {index=6,rank={51,100},re={g={{p3=2,index=2},{p4=5,index=3},{r1=1500,index=4}},p={{p8750=50,index=1}}},serverreward={props_p8750=50,gjwf_p3=2,gjwf_p4=5,gjwf_r1=1500}},   --
    },
    
    --通过x关后上榜
    rankCondition=10,
    
    --排行榜限制
    rankLimit=100,
    
    --技能池
    skillPool={
        {12322},
        {5000,5000,800,800,200,200,100,100,50,50,10,10,1,1},
        {{"gjwf_sz1",1},{"gjwf_sz2",1},{"gjwf_sz3",1},{"gjwf_sz5",1},{"gjwf_sz6",1},{"gjwf_sz9",1},{"gjwf_sz10",1},{"gjwf_sz11",1},{"gjwf_sz12",1},{"gjwf_sz13",1},{"gjwf_sz14",1},{"gjwf_sz16",1},{"gjwf_sz18",1},{"gjwf_sz20",1}}
    },
    
    --佣兵池
    petPool={
        {12450},
        {3000,3000,3000,800,800,800,200,200,200,100,100,100,50,50,20,20,5,5},
        {{"gjwf_tz3",1},{"gjwf_tz4",1},{"gjwf_tz5",1},{"gjwf_tz8",1},{"gjwf_tz9",1},{"gjwf_tz10",1},{"gjwf_tz13",1},{"gjwf_tz14",1},{"gjwf_tz15",1},{"gjwf_tz16",1},{"gjwf_tz18",1},{"gjwf_tz20",1},{"gjwf_tz22",1},{"gjwf_tz25",1},{"gjwf_tz27",1},{"gjwf_tz30",1},{"gjwf_tz32",1},{"gjwf_tz35",1}}
    },
    
    --技能单次抽卡补充钻石
    skillDrawGem=5,
    
    --佣兵单次抽卡补充钻石
    petDrawGem=3,
    
    --战令档位{CN={国内档位,国内VIP点数},GEM={海外档位,海外VIP点数},cost=港台/北美消耗钻石数}
    battlePassPay={
        CN={16,1200},
        GEM={11,1320},
        cost=3500
    },
    
    --战令
    -- level : 关卡（格式：难度,章节,关卡数）
    -- index : 关卡序号
    -- freeReward : 免费奖励
    -- payReward : 付费奖励
    battlePass={
        {level="1,1,10",index=10,freeReward={g={{p3=5,index=1}}},s_freeReward={gjwf_p3=5},payReward={g={{r1=5000,index=2}},gs={{p18=1,index=1}}},s_payReward={gjwf_sz18=1,gjwf_r1=5000}},   --
        {level="1,2,10",index=20,freeReward={g={{p3=5,index=1}}},s_freeReward={gjwf_p3=5},payReward={g={{p3=25,index=1}}},s_payReward={gjwf_p3=25}},   --
        {level="1,3,10",index=30,freeReward={g={{p3=5,index=1}}},s_freeReward={gjwf_p3=5},payReward={g={{p3=25,index=1}}},s_payReward={gjwf_p3=25}},   --
        {level="1,4,10",index=40,freeReward={g={{p3=5,index=1}}},s_freeReward={gjwf_p3=5},payReward={g={{p3=25,index=1}}},s_payReward={gjwf_p3=25}},   --
        {level="1,5,10",index=50,freeReward={g={{p3=5,index=1}}},s_freeReward={gjwf_p3=5},payReward={g={{p3=25,index=1},{r1=8000,index=2}}},s_payReward={gjwf_p3=25,gjwf_r1=8000}},   --
        {level="1,6,10",index=60,freeReward={g={{p3=5,index=1}}},s_freeReward={gjwf_p3=5},payReward={g={{p3=25,index=1}}},s_payReward={gjwf_p3=25}},   --
        {level="1,7,10",index=70,freeReward={g={{p3=5,index=1}}},s_freeReward={gjwf_p3=5},payReward={g={{p3=25,index=1}}},s_payReward={gjwf_p3=25}},   --
        {level="1,8,10",index=80,freeReward={g={{p3=5,index=1}}},s_freeReward={gjwf_p3=5},payReward={g={{p3=25,index=1}}},s_payReward={gjwf_p3=25}},   --
        {level="1,9,10",index=90,freeReward={g={{p3=5,index=1}}},s_freeReward={gjwf_p3=5},payReward={g={{p3=25,index=1}}},s_payReward={gjwf_p3=25}},   --
        {level="1,10,10",index=100,freeReward={g={{p3=5,index=1}}},s_freeReward={gjwf_p3=5},payReward={g={{p3=25,index=1},{r1=10000,index=2}}},s_payReward={gjwf_p3=25,gjwf_r1=10000}},   --
        {level="2,1,10",index=110,freeReward={g={{p3=10,index=1}}},s_freeReward={gjwf_p3=10},payReward={g={{p3=50,index=1}}},s_payReward={gjwf_p3=50}},   --
        {level="2,2,10",index=120,freeReward={g={{p3=10,index=1}}},s_freeReward={gjwf_p3=10},payReward={g={{p3=50,index=1}}},s_payReward={gjwf_p3=50}},   --
        {level="2,3,10",index=130,freeReward={g={{p3=10,index=1}}},s_freeReward={gjwf_p3=10},payReward={g={{p3=50,index=1}}},s_payReward={gjwf_p3=50}},   --
        {level="2,4,10",index=140,freeReward={g={{p3=10,index=1}}},s_freeReward={gjwf_p3=10},payReward={g={{p3=50,index=1}}},s_payReward={gjwf_p3=50}},   --
        {level="2,5,10",index=150,freeReward={g={{p3=10,index=1}}},s_freeReward={gjwf_p3=10},payReward={g={{p3=50,index=1},{r1=12000,index=2}}},s_payReward={gjwf_p3=50,gjwf_r1=12000}},   --
        {level="2,6,10",index=160,freeReward={g={{p3=10,index=1}}},s_freeReward={gjwf_p3=10},payReward={g={{p3=50,index=1}}},s_payReward={gjwf_p3=50}},   --
        {level="2,7,10",index=170,freeReward={g={{p3=10,index=1}}},s_freeReward={gjwf_p3=10},payReward={g={{p3=50,index=1}}},s_payReward={gjwf_p3=50}},   --
        {level="2,8,10",index=180,freeReward={g={{p3=10,index=1}}},s_freeReward={gjwf_p3=10},payReward={g={{p3=50,index=1}}},s_payReward={gjwf_p3=50}},   --
        {level="2,9,10",index=190,freeReward={g={{p3=10,index=1}}},s_freeReward={gjwf_p3=10},payReward={g={{p3=50,index=1}}},s_payReward={gjwf_p3=50}},   --
        {level="2,10,10",index=200,freeReward={g={{p3=10,index=1}}},s_freeReward={gjwf_p3=10},payReward={g={{p3=50,index=1},{r1=15000,index=2}}},s_payReward={gjwf_p3=50,gjwf_r1=15000}},   --
        {level="3,1,10",index=210,freeReward={g={{p3=20,index=1}}},s_freeReward={gjwf_p3=20},payReward={g={{p3=100,index=1}}},s_payReward={gjwf_p3=100}},   --
        {level="3,2,10",index=220,freeReward={g={{p3=20,index=1}}},s_freeReward={gjwf_p3=20},payReward={g={{p3=100,index=1}}},s_payReward={gjwf_p3=100}},   --
        {level="3,3,10",index=230,freeReward={g={{p3=20,index=1}}},s_freeReward={gjwf_p3=20},payReward={g={{p3=100,index=1}}},s_payReward={gjwf_p3=100}},   --
        {level="3,4,10",index=240,freeReward={g={{p3=20,index=1}}},s_freeReward={gjwf_p3=20},payReward={g={{p3=100,index=1}}},s_payReward={gjwf_p3=100}},   --
        {level="3,5,10",index=250,freeReward={p={{p8748=1,index=1}}},s_freeReward={props_p8748=1},payReward={g={{p3=100,index=1},{r1=20000,index=2}}},s_payReward={gjwf_p3=100,gjwf_r1=20000}},   --
        {level="3,6,10",index=260,freeReward={g={{p3=20,index=1}}},s_freeReward={gjwf_p3=20},payReward={g={{p3=100,index=1}}},s_payReward={gjwf_p3=100}},   --
        {level="3,7,10",index=270,freeReward={g={{p3=20,index=1}}},s_freeReward={gjwf_p3=20},payReward={g={{p3=100,index=1}}},s_payReward={gjwf_p3=100}},   --
        {level="3,8,10",index=280,freeReward={g={{p3=20,index=1}}},s_freeReward={gjwf_p3=20},payReward={g={{p3=100,index=1}}},s_payReward={gjwf_p3=100}},   --
        {level="3,9,10",index=290,freeReward={g={{p3=20,index=1}}},s_freeReward={gjwf_p3=20},payReward={g={{p3=100,index=1}}},s_payReward={gjwf_p3=100}},   --
        {level="3,10,10",index=300,freeReward={g={{p3=20,index=1}}},s_freeReward={gjwf_p3=20},payReward={g={{p3=100,index=1},{r1=30000,index=2}}},s_payReward={gjwf_p3=100,gjwf_r1=30000}},   --
        {level="4,1,10",index=310,freeReward={g={{p3=30,index=1}}},s_freeReward={gjwf_p3=30},payReward={g={{p3=150,index=1}}},s_payReward={gjwf_p3=150}},   --
        {level="4,2,10",index=320,freeReward={g={{p3=30,index=1}}},s_freeReward={gjwf_p3=30},payReward={g={{p3=150,index=1}}},s_payReward={gjwf_p3=150}},   --
        {level="4,3,10",index=330,freeReward={g={{p3=30,index=1}}},s_freeReward={gjwf_p3=30},payReward={g={{p3=150,index=1}}},s_payReward={gjwf_p3=150}},   --
        {level="4,4,10",index=340,freeReward={g={{p3=30,index=1}}},s_freeReward={gjwf_p3=30},payReward={g={{p3=150,index=1}}},s_payReward={gjwf_p3=150}},   --
        {level="4,5,10",index=350,freeReward={g={{p3=30,index=1}}},s_freeReward={gjwf_p3=30},payReward={g={{p3=150,index=1},{r1=40000,index=2}}},s_payReward={gjwf_p3=150,gjwf_r1=40000}},   --
        {level="4,6,10",index=360,freeReward={g={{p3=30,index=1}}},s_freeReward={gjwf_p3=30},payReward={g={{p3=150,index=1}}},s_payReward={gjwf_p3=150}},   --
        {level="4,7,10",index=370,freeReward={g={{p3=30,index=1}}},s_freeReward={gjwf_p3=30},payReward={g={{p3=150,index=1}}},s_payReward={gjwf_p3=150}},   --
        {level="4,8,10",index=380,freeReward={g={{p3=30,index=1}}},s_freeReward={gjwf_p3=30},payReward={g={{p3=150,index=1}}},s_payReward={gjwf_p3=150}},   --
        {level="4,9,10",index=390,freeReward={g={{p3=30,index=1}}},s_freeReward={gjwf_p3=30},payReward={g={{p3=150,index=1}}},s_payReward={gjwf_p3=150}},   --
        {level="4,10,10",index=400,freeReward={g={{p3=30,index=1}}},s_freeReward={gjwf_p3=30},payReward={g={{p3=150,index=1},{r1=50000,index=2}}},s_payReward={gjwf_p3=150,gjwf_r1=50000}},   --
    },
    
}

return gjwf
