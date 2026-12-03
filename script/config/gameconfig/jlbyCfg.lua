jlbyCfg={
    cfg1={
        type=1,
        _activeCfg=true,
        --活动显示排序（值越小，排序越靠前，新活动或配置，需要更小的值）
        sortId=-8,
        --前端版本（1
        version=1,
        --开启等级
        levelLimit=77,
        --每日免费抽奖次数
        free=1,
        --钻石抽奖1次价格
        dim=120,
        --兑换商店每次随机道具数目
        storep=6,
        --兑换商店免费刷新次数
        frestart=1,
        --商店刷新一次消耗钻石数目（当天超出数目按照最后一个价格，每日重置）
        rdim={20,30,40,50},
        --每次充值x可以获得奖励
        recharge=900,
        --每次抽奖的奖励池子（各随机1）
        pool={"p1","p2"},
        --b1池子权重(对应的线索拥有数目从小到大对应上权重，如果出现数目一样的则随机一个谁在前谁在后（各自0.5概率）)
        b1={500,300,200},
        --b2池子权重
        b2={500,300},
        --权重最低等于
        low=0,
        --抽奖消耗道具及数目
        prop={jlby={{a9=1,index=1}}},
        --充值任务完成一次获取的奖励
        reward={jlby={{a9=10,index=1},{a8=1,index=2}}},
        --万能卡
        card={jlby={{a8=1,index=1}}},
        --道具奖励
        p1={crazytank={{p35=1,index=1},{p34=2,index=5},{p34=1,index=6}},shipFormation={{p3=10,index=2},{p3=5,index=3},{p5=30,index=7},{p5=20,index=8}},p={{p7184=1,index=4}}},
        --线索
        p2={jlby={{a7=1,index=1},{a6=1,index=2},{a5=1,index=3},{a4=1,index=4},{a3=1,index=5},{a2=1,index=6},{a1=1,index=7}}},
        --正常随机池
        a1={jlby={{a1=1,index=1},{a2=1,index=1},{a3=1,index=1}}},
        --
        a2={jlby={{a4=1,index=1},{a5=1,index=1}}},
        --
        a3={jlby={{a6=1,index=1}}},
        --
        a4={jlby={{a7=1,index=1}}},
        --线索道具品质输出：index=排序；quality=品质区分；reward=对应道具道具；
        qua={
            {index=1,quality=1,reward={jlby={{a1=1,index=1}}},},
            {index=7,quality=1,reward={jlby={{a2=1,index=1}}},},
            {index=4,quality=1,reward={jlby={{a3=1,index=1}}},},
            {index=2,quality=2,reward={jlby={{a4=1,index=1}}},},
            {index=5,quality=2,reward={jlby={{a5=1,index=1}}},},
            {index=3,quality=3,reward={jlby={{a6=1,index=1}}},},
            {index=6,quality=4,reward={jlby={{a7=1,index=1}}},},
        },
        --兑换输出：prob=随机到该道具的权重；num1=1品质道具随机次数；type1=随机类型（0-正常随机，按照概率池随机；1非正常随机，按照该品质下线索拥有数目从小到大在概率池排序）；pool1=对应概率池；weight1=每次随机到的道具权重减少数目；num2=2品质道具随机次数；type2=随机类型；pool2=对应概率池；weight2=每次随机到的道具权重减少数目；num3=3品质道具随机次数；type3=随机类型；pool3=对应概率池；weight3=每次随机到的道具权重减少数目；num4=4品质道具随机次数；type4=随机类型；pool4=对应概率池；weight4=每次随机到的道具权重减少数目；
        store={
            {prob=1920,num1=2,type1=1,pool1="b1",weight1=100,reward={shipFormation={{g1=1,index=1}}},},
            {prob=480,num2=1,type2=1,pool2="b2",weight2=30,reward={shipFormation={{g1=1,index=1}}},},
            {prob=960,num1=5,type1=1,pool1="b1",weight1=100,reward={shipFormation={{g2=1,index=1}}},},
            {prob=960,num1=3,type1=1,pool1="b1",weight1=100,num2=1,type2=1,pool2="b2",weight2=30,reward={shipFormation={{g2=1,index=1}}},},
            {prob=600,num1=1,type1=1,pool1="b1",weight1=100,num2=2,type2=1,pool2="b2",weight2=30,reward={shipFormation={{g2=1,index=1}}},},
            {prob=480,num1=1,type1=1,pool1="b1",weight1=100,num3=1,type3=0,pool3="a3",reward={shipFormation={{g2=1,index=1}}},},
            {prob=80,num1=1,type1=1,pool1="b1",weight1=100,num2=1,type2=1,pool2="b2",weight2=30,num3=3,type3=0,pool3="a3",reward={shipFormation={{g3=1,index=1}}},},
            {prob=160,num2=3,type2=1,pool2="b2",weight2=30,num3=2,type3=0,pool3="a3",reward={shipFormation={{g3=1,index=1}}},},
            {prob=160,num1=1,type1=1,pool1="b1",weight1=100,num2=2,type2=1,pool2="b2",weight2=30,num3=1,type3=0,pool3="a3",num4=1,type4=0,pool4="a4",reward={shipFormation={{g3=1,index=1}}},},
            {prob=120,num1=1,type1=1,pool1="b1",weight1=100,num2=1,type2=1,pool2="b2",weight2=30,num4=2,type4=0,pool4="a4",reward={shipFormation={{g3=1,index=1}}},},
            {prob=80,num3=4,type3=0,pool3="a3",reward={shipFormation={{g3=1,index=1}}},},
            {prob=120,num1=3,type1=1,pool1="b1",weight1=100,num4=2,type4=0,pool4="a4",reward={shipFormation={{g3=1,index=1}}},},
            {prob=80,num2=2,type2=1,pool2="b2",weight2=30,num3=1,type3=0,pool3="a3",num4=2,type4=0,pool4="a4",reward={shipFormation={{g4=1,index=1}}},},
            {prob=80,num2=1,type2=1,pool2="b2",weight2=30,num3=3,type3=0,pool3="a3",num4=1,type4=0,pool4="a4",reward={shipFormation={{g4=1,index=1}}},},
            {prob=80,num3=2,type3=0,pool3="a3",num4=2,type4=0,pool4="a4",reward={shipFormation={{g4=1,index=1}}},},
            {prob=80,num1=2,type1=1,pool1="b1",weight1=100,num4=3,type4=0,pool4="a4",reward={shipFormation={{g4=1,index=1}}},},
            {prob=40,num2=4,type2=1,pool2="b2",weight2=30,num3=1,type3=0,pool3="a3",reward={shipFormation={{f311=1,index=1}}},},
            {prob=40,num1=2,type1=1,pool1="b1",weight1=100,num2=1,type2=1,pool2="b2",weight2=30,num3=2,type3=0,pool3="a3",reward={shipFormation={{f311=1,index=1}}},},
            {prob=40,num3=3,type3=0,pool3="a3",reward={shipFormation={{f311=1,index=1}}},},
            {prob=40,num1=2,type1=1,pool1="b1",weight1=100,num3=1,type3=0,pool3="a3",num4=1,type4=0,pool4="a4",reward={shipFormation={{f311=1,index=1}}},},
            {prob=40,num4=2,type4=0,pool4="a4",reward={shipFormation={{f311=1,index=1}}},},
            {prob=40,num2=4,type2=1,pool2="b2",weight2=30,num3=1,type3=0,pool3="a3",reward={shipFormation={{f321=1,index=1}}},},
            {prob=40,num1=2,type1=1,pool1="b1",weight1=100,num2=1,type2=1,pool2="b2",weight2=30,num3=2,type3=0,pool3="a3",reward={shipFormation={{f321=1,index=1}}},},
            {prob=40,num3=3,type3=0,pool3="a3",reward={shipFormation={{f321=1,index=1}}},},
            {prob=40,num1=2,type1=1,pool1="b1",weight1=100,num3=1,type3=0,pool3="a3",num4=1,type4=0,pool4="a4",reward={shipFormation={{f321=1,index=1}}},},
            {prob=40,num4=2,type4=0,pool4="a4",reward={shipFormation={{f321=1,index=1}}},},
            {prob=40,num2=4,type2=1,pool2="b2",weight2=30,num3=1,type3=0,pool3="a3",reward={shipFormation={{f331=1,index=1}}},},
            {prob=40,num1=2,type1=1,pool1="b1",weight1=100,num2=1,type2=1,pool2="b2",weight2=30,num3=2,type3=0,pool3="a3",reward={shipFormation={{f331=1,index=1}}},},
            {prob=40,num3=3,type3=0,pool3="a3",reward={shipFormation={{f331=1,index=1}}},},
            {prob=40,num1=2,type1=1,pool1="b1",weight1=100,num3=1,type3=0,pool3="a3",num4=1,type4=0,pool4="a4",reward={shipFormation={{f331=1,index=1}}},},
            {prob=40,num4=2,type4=0,pool4="a4",reward={shipFormation={{f331=1,index=1}}},},
            {prob=40,num2=4,type2=1,pool2="b2",weight2=30,num3=1,type3=0,pool3="a3",reward={shipFormation={{f341=1,index=1}}},},
            {prob=40,num1=2,type1=1,pool1="b1",weight1=100,num2=1,type2=1,pool2="b2",weight2=30,num3=2,type3=0,pool3="a3",reward={shipFormation={{f341=1,index=1}}},},
            {prob=40,num3=3,type3=0,pool3="a3",reward={shipFormation={{f341=1,index=1}}},},
            {prob=40,num1=2,type1=1,pool1="b1",weight1=100,num3=1,type3=0,pool3="a3",num4=1,type4=0,pool4="a4",reward={shipFormation={{f341=1,index=1}}},},
            {prob=40,num4=2,type4=0,pool4="a4",reward={shipFormation={{f341=1,index=1}}},},
            {prob=40,num2=4,type2=1,pool2="b2",weight2=30,num3=1,type3=0,pool3="a3",reward={shipFormation={{f351=1,index=1}}},},
            {prob=40,num1=2,type1=1,pool1="b1",weight1=100,num2=1,type2=1,pool2="b2",weight2=30,num3=2,type3=0,pool3="a3",reward={shipFormation={{f351=1,index=1}}},},
            {prob=40,num3=3,type3=0,pool3="a3",reward={shipFormation={{f351=1,index=1}}},},
            {prob=40,num1=2,type1=1,pool1="b1",weight1=100,num3=1,type3=0,pool3="a3",num4=1,type4=0,pool4="a4",reward={shipFormation={{f351=1,index=1}}},},
            {prob=40,num4=2,type4=0,pool4="a4",reward={shipFormation={{f351=1,index=1}}},},
            {prob=40,num2=4,type2=1,pool2="b2",weight2=30,num3=1,type3=0,pool3="a3",reward={shipFormation={{f361=1,index=1}}},},
            {prob=40,num1=2,type1=1,pool1="b1",weight1=100,num2=1,type2=1,pool2="b2",weight2=30,num3=2,type3=0,pool3="a3",reward={shipFormation={{f361=1,index=1}}},},
            {prob=40,num3=3,type3=0,pool3="a3",reward={shipFormation={{f361=1,index=1}}},},
            {prob=40,num1=2,type1=1,pool1="b1",weight1=100,num3=1,type3=0,pool3="a3",num4=1,type4=0,pool4="a4",reward={shipFormation={{f361=1,index=1}}},},
            {prob=40,num4=2,type4=0,pool4="a4",reward={shipFormation={{f361=1,index=1}}},},
            {prob=10,num1=1,type1=1,pool1="b1",weight1=100,num2=1,type2=1,pool2="b2",weight2=30,num3=3,type3=0,pool3="a3",reward={shipFormation={{f411=1,index=1}}},},
            {prob=10,num2=3,type2=1,pool2="b2",weight2=30,num3=2,type3=0,pool3="a3",reward={shipFormation={{f411=1,index=1}}},},
            {prob=40,num1=1,type1=1,pool1="b1",weight1=100,num2=2,type2=1,pool2="b2",weight2=30,num3=1,type3=0,pool3="a3",num4=1,type4=0,pool4="a4",reward={shipFormation={{f411=1,index=1}}},},
            {prob=80,num1=1,type1=1,pool1="b1",weight1=100,num2=1,type2=1,pool2="b2",weight2=30,num4=2,type4=0,pool4="a4",reward={shipFormation={{f411=1,index=1}}},},
            {prob=16,num3=4,type3=0,pool3="a3",reward={shipFormation={{f411=1,index=1}}},},
            {prob=80,num1=3,type1=1,pool1="b1",weight1=100,num4=2,type4=0,pool4="a4",reward={shipFormation={{f411=1,index=1}}},},
            {prob=10,num1=1,type1=1,pool1="b1",weight1=100,num2=1,type2=1,pool2="b2",weight2=30,num3=3,type3=0,pool3="a3",reward={shipFormation={{f421=1,index=1}}},},
            {prob=10,num2=3,type2=1,pool2="b2",weight2=30,num3=2,type3=0,pool3="a3",reward={shipFormation={{f421=1,index=1}}},},
            {prob=30,num1=1,type1=1,pool1="b1",weight1=100,num2=2,type2=1,pool2="b2",weight2=30,num3=1,type3=0,pool3="a3",num4=1,type4=0,pool4="a4",reward={shipFormation={{f421=1,index=1}}},},
            {prob=36,num1=1,type1=1,pool1="b1",weight1=100,num2=1,type2=1,pool2="b2",weight2=30,num4=2,type4=0,pool4="a4",reward={shipFormation={{f421=1,index=1}}},},
            {prob=16,num3=4,type3=0,pool3="a3",reward={shipFormation={{f421=1,index=1}}},},
            {prob=36,num1=3,type1=1,pool1="b1",weight1=100,num4=2,type4=0,pool4="a4",reward={shipFormation={{f421=1,index=1}}},},
            {prob=10,num1=1,type1=1,pool1="b1",weight1=100,num2=1,type2=1,pool2="b2",weight2=30,num3=3,type3=0,pool3="a3",reward={shipFormation={{f431=1,index=1}}},},
            {prob=10,num2=3,type2=1,pool2="b2",weight2=30,num3=2,type3=0,pool3="a3",reward={shipFormation={{f431=1,index=1}}},},
            {prob=30,num1=1,type1=1,pool1="b1",weight1=100,num2=2,type2=1,pool2="b2",weight2=30,num3=1,type3=0,pool3="a3",num4=1,type4=0,pool4="a4",reward={shipFormation={{f431=1,index=1}}},},
            {prob=36,num1=1,type1=1,pool1="b1",weight1=100,num2=1,type2=1,pool2="b2",weight2=30,num4=2,type4=0,pool4="a4",reward={shipFormation={{f431=1,index=1}}},},
            {prob=16,num3=4,type3=0,pool3="a3",reward={shipFormation={{f431=1,index=1}}},},
            {prob=36,num1=3,type1=1,pool1="b1",weight1=100,num4=2,type4=0,pool4="a4",reward={shipFormation={{f431=1,index=1}}},},
            {prob=10,num1=1,type1=1,pool1="b1",weight1=100,num2=1,type2=1,pool2="b2",weight2=30,num3=3,type3=0,pool3="a3",reward={shipFormation={{f441=1,index=1}}},},
            {prob=10,num2=3,type2=1,pool2="b2",weight2=30,num3=2,type3=0,pool3="a3",reward={shipFormation={{f441=1,index=1}}},},
            {prob=30,num1=1,type1=1,pool1="b1",weight1=100,num2=2,type2=1,pool2="b2",weight2=30,num3=1,type3=0,pool3="a3",num4=1,type4=0,pool4="a4",reward={shipFormation={{f441=1,index=1}}},},
            {prob=36,num1=1,type1=1,pool1="b1",weight1=100,num2=1,type2=1,pool2="b2",weight2=30,num4=2,type4=0,pool4="a4",reward={shipFormation={{f441=1,index=1}}},},
            {prob=16,num3=4,type3=0,pool3="a3",reward={shipFormation={{f441=1,index=1}}},},
            {prob=36,num1=3,type1=1,pool1="b1",weight1=100,num4=2,type4=0,pool4="a4",reward={shipFormation={{f441=1,index=1}}},},
            {prob=10,num1=1,type1=1,pool1="b1",weight1=100,num2=1,type2=1,pool2="b2",weight2=30,num3=3,type3=0,pool3="a3",reward={shipFormation={{f451=1,index=1}}},},
            {prob=10,num2=3,type2=1,pool2="b2",weight2=30,num3=2,type3=0,pool3="a3",reward={shipFormation={{f451=1,index=1}}},},
            {prob=30,num1=1,type1=1,pool1="b1",weight1=100,num2=2,type2=1,pool2="b2",weight2=30,num3=1,type3=0,pool3="a3",num4=1,type4=0,pool4="a4",reward={shipFormation={{f451=1,index=1}}},},
            {prob=36,num1=1,type1=1,pool1="b1",weight1=100,num2=1,type2=1,pool2="b2",weight2=30,num4=2,type4=0,pool4="a4",reward={shipFormation={{f451=1,index=1}}},},
            {prob=16,num3=4,type3=0,pool3="a3",reward={shipFormation={{f451=1,index=1}}},},
            {prob=36,num1=3,type1=1,pool1="b1",weight1=100,num4=2,type4=0,pool4="a4",reward={shipFormation={{f451=1,index=1}}},},
            {prob=10,num1=1,type1=1,pool1="b1",weight1=100,num2=1,type2=1,pool2="b2",weight2=30,num3=3,type3=0,pool3="a3",reward={shipFormation={{f461=1,index=1}}},},
            {prob=10,num2=3,type2=1,pool2="b2",weight2=30,num3=2,type3=0,pool3="a3",reward={shipFormation={{f461=1,index=1}}},},
            {prob=30,num1=1,type1=1,pool1="b1",weight1=100,num2=2,type2=1,pool2="b2",weight2=30,num3=1,type3=0,pool3="a3",num4=1,type4=0,pool4="a4",reward={shipFormation={{f461=1,index=1}}},},
            {prob=36,num1=1,type1=1,pool1="b1",weight1=100,num2=1,type2=1,pool2="b2",weight2=30,num4=2,type4=0,pool4="a4",reward={shipFormation={{f461=1,index=1}}},},
            {prob=16,num3=4,type3=0,pool3="a3",reward={shipFormation={{f461=1,index=1}}},},
            {prob=36,num1=3,type1=1,pool1="b1",weight1=100,num4=2,type4=0,pool4="a4",reward={shipFormation={{f461=1,index=1}}},},
        },
    },
}



























