yxrhlCfg={
    cfg1={
        type=1,
        _activeCfg=true,
        --活动显示排序（值越小，排序越靠前，新活动或配置，需要更小的值）
        sortId=-8,
        --前端版本（1
        version=1,
        --开启等级
        levelLimit=30,
        --三种道具补充时对应的价格
        cost={8,15,22},
        --合成时可选择的奖励
        choosepool={p={{p5955=3,index=6},{p5306=3,index=7},{p5953=2,index=8},{p5308=2,index=9},{p5309=1,index=10}},r={{r1=3600,index=1},{r2=1800,index=2},{r4=450,index=3},{r5=410,index=4},{r6=45,index=5}}},
        --异星金属a
        activeprop1={yxrhl={{p1=1,index=1}}},
        --异星金属b
        activeprop2={yxrhl={{p2=1,index=1}}},
        --异星金属c
        activeprop3={yxrhl={{p3=1,index=1}}},
        --合成消耗的道具
        comcost={yxrhl={{p1=1,index=1},{p2=1,index=2},{p3=1,index=3}}},
        --任务奖励池
        p1={yxrhl={{p1=1,index=1},{p2=1,index=2},{p3=1,index=3}}},
        --
        p2={yxrhl={{p1=1,index=1},{p2=1,index=2},{p3=1,index=3}}},
        --
        p3={yxrhl={{p1=1,index=1},{p2=1,index=2},{p3=1,index=3}}},
        --任务：index=排序；key=任务key；para1=参数1；para2=参数2；pool2=完成一次给的奖励对应池子；
        task={
            ---在异星科技中消耗{1}个{2}道具
            {index=1,key="yxx",para1=13000,para2="r1",pool2="p1"},
            {index=2,key="yxx",para1=6500,para2="r2",pool2="p1"},
            {index=3,key="yxx",para1=1200,para2="r4",pool2="p2"},
            {index=4,key="yxx",para1=1200,para2="r5",pool2="p2"},
            {index=5,key="yxx",para1=110,para2="r6",pool2="p3"},
        },
    },
}







