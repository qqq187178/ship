alienWeaponTradingCfg={
    --每日重置时间
    resetTime=0,
    --护航时间('s)
    tradTime={10800},
    --额外收益时间段
    doubleTime={20*3600,21*3600},
    --收益倍率
    rewardRate=2,
    --每天可护航次数
    taskNum=5,
    --队列数
    tradeMaxNum=3,
    --同时行船消耗(档位)
    tradeNumCost={0,18,38},
    --抢夺列表长度
    roblen=5,
    --任务品质,1绿2蓝3蓝4橙
    tradepool={
        {100},
        {60,27,13,0},
        {{"1", 1},{"2", 1},{"3", 1},{"4", 1}},
    },
    --NPC初始化数量
    npcLen=50,
    --失败cd('s)
    loseCD=300,
    --护航时间段
    runTime={8*3600,23*3600},
    --免费掠夺次数
    freeNum=7,
    --买一次给予的攻击次数
    addAttackNum=1,
    --购买攻击机会付费消耗
    robNumCost={5,10,20,40,80,160,240,320,400,500,900,900,900,900,900,900,900,900},
    --vip等级1~10可购买次数
    vip4RobNum={1,2,3,4,5,6,7,8,9,10,11,12,13,14,15,16,17,18},
    --刷新抢夺列表付费梯度
    robCost={2,4,6,8,10,12,14,16,18,20},
    --刷新任务付费梯度
    cost={0,0,0,5,10,25,50,95,190,360,500,800},
    --npc出现的概率,分别为绿,蓝,紫,橙
    addNpcPool={65,34,1,0},
    --抢夺失败的奖池
    loserPool={
        {100},
        {1,1,1,1,1,2,2,2,2,2},
        {{"props_p21",1},{"props_p22",1},{"props_p23",1},{"props_p24",1},{"props_p25",1},{"props_p26",1},{"props_p27",1},{"props_p28",1},{"props_p29",1},{"props_p30",1}},
    },
    troops={
        [30]={
            [1]={tank={{"a10031",200},{"a10001",200},{"a10011",200},{"a10021",200},{"a10031",200},{"a10011",200},},skill={s101=1,s102=1,s103=1,s104=1,},attributeUp={attack=0.4,life=0.6,accurate=0.6,avoid=0.6,critical=0.6,decritical=0.6,},fight=8938},
            [2]={tank={{"a10032",200},{"a10002",200},{"a10012",200},{"a10022",200},{"a10032",200},{"a10012",200},},skill={s101=1,s102=1,s103=1,s104=1,},attributeUp={attack=0.4,life=0.6,accurate=0.6,avoid=0.6,critical=0.6,decritical=0.6,},fight=35752},
            [3]={tank={{"a10033",200},{"a10003",200},{"a10013",200},{"a10023",200},{"a10033",200},{"a10013",200},},skill={s101=1,s102=1,s103=1,s104=1,},attributeUp={attack=0.4,life=0.6,accurate=0.6,avoid=0.6,critical=0.6,decritical=0.6,},fight=83873},
        },
        [40]={
            [1]={tank={{"a10032",350},{"a10002",350},{"a10012",350},{"a10022",350},{"a10032",350},{"a10012",350},},skill={s101=1,s102=1,s103=1,s104=1,},attributeUp={attack=1,life=1,accurate=0.6,avoid=0.6,critical=0.6,decritical=0.6,},fight=65337},
            [2]={tank={{"a10033",300},{"a10003",300},{"a10013",300},{"a10023",300},{"a10033",300},{"a10013",300},},skill={s101=1,s102=1,s103=1,s104=1,},attributeUp={attack=1,life=1,accurate=0.6,avoid=0.6,critical=0.6,decritical=0.6,},fight=137598},
            [3]={tank={{"a10034",420},{"a10004",420},{"a10014",420},{"a10024",420},{"a10034",420},{"a10014",420},},skill={s101=1,s102=1,s103=1,s104=1,},attributeUp={attack=1,life=1,accurate=0.6,avoid=0.6,critical=0.6,decritical=0.6,},fight=361030},
        },
        [50]={
            [1]={tank={{"a10033",400},{"a10003",400},{"a10013",400},{"a10023",400},{"a10033",400},{"a10013",400},},skill={s101=1,s102=1,s103=1,s104=1,},attributeUp={attack=1,life=1,accurate=0.6,avoid=0.6,critical=0.6,decritical=0.6,},fight=168295},
            [2]={tank={{"a10034",450},{"a10004",450},{"a10014",450},{"a10024",450},{"a10034",450},{"a10014",450},},skill={s101=1,s102=1,s103=1,s104=1,},attributeUp={attack=1,life=1,accurate=0.6,avoid=0.6,critical=0.6,decritical=0.6,},fight=378893},
            [3]={tank={{"a10035",500},{"a10005",500},{"a10015",500},{"a10025",500},{"a10035",500},{"a10015",500},},skill={s101=1.5,s102=1.5,s103=1.5,s104=1.5,},attributeUp={attack=1,life=2,accurate=0.6,avoid=0.6,critical=0.6,decritical=0.6,},fight=988170},
        },
        [60]={
            [1]={tank={{"a10034",480},{"a10004",480},{"a10014",480},{"a10024",480},{"a10034",480},{"a10014",480},},skill={s101=1.5,s102=1.5,s103=1.5,s104=1.5,},attributeUp={attack=1.5,life=2,accurate=0.6,avoid=0.6,critical=0.6,decritical=0.6,},fight=673696},
            [2]={tank={{"a10035",550},{"a10005",550},{"a10015",550},{"a10025",550},{"a10035",550},{"a10015",550},},skill={s101=1.5,s102=1.5,s103=1.5,s104=1.5,},attributeUp={attack=1.5,life=2,accurate=0.6,avoid=0.6,critical=0.6,decritical=0.6,},fight=1161982},
            [3]={tank={{"a10043",600},{"a10053",600},{"a10063",600},{"a10073",600},{"a10082",600},{"a10093",600},},skill={s101=2,s102=2,s103=2,s104=1,},attributeUp={attack=1.5,life=3,accurate=0.6,avoid=0.6,critical=0.6,decritical=0.6,},fight=2414077},
        },
        [70]={
            [1]={tank={{"a10035",580},{"a10005",580},{"a10015",580},{"a10025",580},{"a10035",580},{"a10015",580},},skill={s101=1,s102=1,s103=1,s104=1,},attributeUp={attack=1.5,life=3,accurate=0.6,avoid=0.6,critical=0.6,decritical=0.6,},fight=1092795},
            [2]={tank={{"a10063",650},{"a10073",650},{"a10082",650},{"a10093",650},{"a10113",650},{"a10123",650},},skill={s101=2,s102=2,s103=2,s104=2,},attributeUp={attack=1.5,life=3,accurate=0.6,avoid=0.6,critical=0.6,decritical=0.6,},fight=2924622},
            [3]={tank={{"a10036",700},{"a10006",700},{"a10016",700},{"a10026",700},{"a10036",700},{"a10016",700},},skill={s101=3,s102=3,s103=3,s104=3,},attributeUp={attack=1.5,life=4,accurate=0.6,avoid=0.6,critical=0.6,decritical=0.6,},fight=6676693},
        },
        [80]={
            [1]={tank={{"a10053",680},{"a10063",680},{"a10073",680},{"a10082",680},{"a10093",680},{"a10113",680},},skill={s101=2,s102=2,s103=2,s104=2,},attributeUp={attack=2,life=3,accurate=0.6,avoid=0.6,critical=0.6,decritical=0.6,},fight=3271259},
            [2]={tank={{"a10036",750},{"a10006",750},{"a10016",750},{"a10026",750},{"a10036",750},{"a10016",750},},skill={s101=2.5,s102=2.5,s103=2.5,s104=2.5,},attributeUp={attack=2,life=4,accurate=0.6,avoid=0.6,critical=0.6,decritical=0.6,},fight=6181060},
            [3]={tank={{"a10064",1000},{"a10074",1000},{"a10083",1000},{"a10094",1000},{"a10114",1000},{"a10124",1000},},skill={s101=3,s102=3,s103=3,s104=3,},attributeUp={attack=2,life=4,accurate=0.6,avoid=0.6,critical=0.6,decritical=0.6,},fight=12087371},
        },
        [90]={
            [1]={tank={{"a10053",950},{"a10063",950},{"a10073",950},{"a10082",950},{"a10093",950},{"a10113",950},},skill={s101=3,s102=3,s103=3,s104=3,},attributeUp={attack=3,life=6,accurate=0.6,avoid=0.6,critical=0.6,decritical=0.6,},fight=10663812},
            [2]={tank={{"a10036",1150},{"a10006",1150},{"a10016",1150},{"a10026",1150},{"a10036",1150},{"a10016",1150},},skill={s101=3,s102=3,s103=3,s104=3,},attributeUp={attack=3,life=6,accurate=0.6,avoid=0.6,critical=0.6,decritical=0.6,},fight=15035802},
            [3]={tank={{"a10064",1300},{"a10074",1300},{"a10083",1300},{"a10094",1300},{"a10114",1300},{"a10124",1300},},skill={s101=4,s102=4,s103=4,s104=4,},attributeUp={attack=3,life=6,accurate=0.6,avoid=0.6,critical=0.6,decritical=0.6,},fight=31401971},
        },
        [100]={
            [1]={tank={{"a10045",1350},{"a20055",1350},{"a20065",1350},{"a10075",1350},{"a10084",1350},{"a10095",1350},},skill={s101=5,s102=5,s103=5,s104=5,},attributeUp={attack=5,life=7,accurate=0.6,avoid=0.6,critical=0.6,decritical=0.6,},fight=85629745},
            [2]={tank={{"a20115",1450},{"a20125",1450},{"a20155",1450},{"a20065",1450},{"a10075",1450},{"a10084",1450},},skill={s101=5,s102=5,s103=5,s104=5,},attributeUp={attack=5,life=7,accurate=0.6,avoid=0.6,critical=0.6,decritical=0.6,},fight=90021991},
            [3]={tank={{"a10084",1600},{"a10095",1600},{"a10045",1600},{"a20125",1600},{"a20155",1600},{"a20065",1600},},skill={s101=6,s102=6,s103=6,s104=6,},attributeUp={attack=5,life=7,accurate=0.6,avoid=0.6,critical=0.6,decritical=0.6,},fight=135420633},
        },
        [110]={
            [1]={tank={{"a10045",1650},{"a20065",1650},{"a20115",1650},{"a20155",1650},{"a10084",1650},{"a20155",1650},},skill={s101=6,s102=6,s103=6,s104=6,},attributeUp={attack=6,life=8,accurate=0.7,avoid=0.7,critical=0.7,decritical=0.7,},fight=227293336},
            [2]={tank={{"a20125",1750},{"a10075",1750},{"a20055",1750},{"a10084",1750},{"a20155",1750},{"a10095",1750},},skill={s101=6,s102=6,s103=6,s104=6,},attributeUp={attack=6,life=8,accurate=0.7,avoid=0.7,critical=0.7,decritical=0.7,},fight=236850647},
            [3]={tank={{"a10084",1900},{"a20115",1900},{"a20055",1900},{"a10075",1900},{"a20155",1900},{"a20125",1900},},skill={s101=7,s102=7,s103=7,s104=7,},attributeUp={attack=7,life=8,accurate=0.7,avoid=0.7,critical=0.7,decritical=0.7,},fight=378987718},
        },
        [120]={
            [1]={tank={{"a10045",1950},{"a20065",1950},{"a20115",1950},{"a20155",1950},{"a10084",1950},{"a20155",1950},},skill={s101=7,s102=7,s103=7,s104=7,},attributeUp={attack=7,life=9,accurate=0.8,avoid=0.8,critical=0.8,decritical=0.8,},fight=571947917},
            [2]={tank={{"a20125",2050},{"a10075",2050},{"a20055",2050},{"a10084",2050},{"a20155",2050},{"a10095",2050},},skill={s101=7,s102=7,s103=7,s104=7,},attributeUp={attack=7,life=9,accurate=0.8,avoid=0.8,critical=0.8,decritical=0.8,},fight=592324856},
            [3]={tank={{"a10084",2200},{"a20115",2200},{"a20055",2200},{"a10075",2200},{"a20155",2200},{"a20125",2200},},skill={s101=8,s102=8,s103=8,s104=8,},attributeUp={attack=8,life=9,accurate=0.8,avoid=0.8,critical=0.8,decritical=0.8,},fight=925374419},
        },
        [130]={
            [1]={tank={{"a10045",2250},{"a20055",2250},{"a20065",2250},{"a10075",2250},{"a10084",2250},{"a10095",2250},},skill={s101=8,s102=8,s103=8,s104=8,},attributeUp={attack=8,life=10,accurate=0.9,avoid=0.9,critical=0.9,decritical=0.9,},fight=1361672895},
            [2]={tank={{"a20115",2350},{"a20125",2350},{"a20155",2350},{"a20065",2350},{"a10075",2350},{"a10084",2350},},skill={s101=8,s102=8,s103=8,s104=8,},attributeUp={attack=8,life=10,accurate=0.9,avoid=0.9,critical=0.9,decritical=0.9,},fight=1403758935},
            [3]={tank={{"a10084",2500},{"a10095",2500},{"a10045",2500},{"a20125",2500},{"a20155",2500},{"a20065",2500},},skill={s101=9,s102=9,s103=9,s104=9,},attributeUp={attack=9,life=10,accurate=0.9,avoid=0.9,critical=0.9,decritical=0.9,},fight=2186161091},
        },
        [140]={
            [1]={tank={{"a10045",2600},{"a20055",2600},{"a20065",2600},{"a10075",2600},{"a10084",2600},{"a10095",2600},},skill={s101=8,s102=8,s103=8,s104=8,},attributeUp={attack=8,life=10,accurate=0.9,avoid=0.9,critical=0.9,decritical=0.9,},fight=1506698561},
            [2]={tank={{"a20115",2700},{"a20125",2700},{"a20155",2700},{"a20065",2700},{"a10075",2700},{"a10084",2700},},skill={s101=8,s102=8,s103=8,s104=8,},attributeUp={attack=8,life=10,accurate=0.9,avoid=0.9,critical=0.9,decritical=0.9,},fight=1547033310},
            [3]={tank={{"a10084",2800},{"a10095",2800},{"a10045",2800},{"a20125",2800},{"a20155",2800},{"a20065",2800},},skill={s101=9,s102=9,s103=9,s104=9,},attributeUp={attack=9,life=10,accurate=0.9,avoid=0.9,critical=0.9,decritical=0.9,},fight=2366654037},
        },
        [150]={
            [1]={tank={{"a10045",2900},{"a20055",2900},{"a20065",2900},{"a10075",2900},{"a10084",2900},{"a10095",2900},},skill={s101=8,s102=8,s103=8,s104=8,},attributeUp={attack=8,life=10,accurate=0.9,avoid=0.9,critical=0.9,decritical=0.9,},fight=1626386004},
            [2]={tank={{"a20115",3000},{"a20125",3000},{"a20155",3000},{"a20065",3000},{"a10075",3000},{"a10084",3000},},skill={s101=8,s102=8,s103=8,s104=8,},attributeUp={attack=8,life=10,accurate=0.9,avoid=0.9,critical=0.9,decritical=0.9,},fight=1665443516},
            [3]={tank={{"a10084",3100},{"a10095",3100},{"a10045",3100},{"a20125",3100},{"a20155",3100},{"a20065",3100},},skill={s101=9,s102=9,s103=9,s104=9,},attributeUp={attack=9,life=10,accurate=0.9,avoid=0.9,critical=0.9,decritical=0.9,},fight=2541425248},
        },
    },
    --奖励
    tradereward={
        [1]={
            pool={
                {0,100},
                {1,1,1,1},
                {{"aweapon_ap1",3},{"aweapon_ap4",3},{"aweapon_ap3",3},{"aweapon_ap2",3}},
            },
            base={
                props_p4042=2
            },
        },
        [2]={
            pool={
                {0,100},
                {1,1,1,1},
                {{"aweapon_ap1",6},{"aweapon_ap4",6},{"aweapon_ap3",6},{"aweapon_ap2",6}},
            },
            base={
                props_p4043=2
            },
        },
        [3]={
            pool={
                {0,100},
                {1,1,1,1},
                {{"aweapon_ap1",10},{"aweapon_ap4",10},{"aweapon_ap3",10},{"aweapon_ap2",10}},
            },
            base={
                props_p4044=2
            },
        },
    },
    -- 前端任务奖励
    maybeReward={
        {aw={{ap1=3,index=1},{ap4=3,index=2},{ap3=3,index=3},{ap2=3,index=4}}},
        {aw={{ap1=6,index=1},{ap4=6,index=2},{ap3=6,index=3},{ap2=6,index=4}}},
        {aw={{ap1=10,index=1},{ap4=10,index=2},{ap3=10,index=3},{ap2=10,index=4}}},
    },
    -- 前端任务奖励
    boxReward={
        {p={p4042=2}},
        {p={p4043=2}},
        {p={p4044=2}},
    },


    -- 护航相关配置
    protectCfg = {
        -- 海岛坐标
        islandPos = { {x=48,y=238}, {x=55,y=695}, {x=584,y=695}, }, 
        -- 舰队护航起点
        shipStartPos = { {x=237,y=375}, {x=235,y=529}, {x=420,y=530}, }, 
        -- 舰队护航终点
        shipEndPos = { {x=150,y=300}, {x=138,y=605}, {x=495,y=598}, }, 
    },

    -- 掠夺相关配置
    robCfg={
        -- 玩家护航舰队坐标   .       .     .   .       .
        shipPos = { {x=182,y=680},{x=234,y=498},{x=144,y=305},{x=466,y=398},{x=527,y=594}, },
    },
}

