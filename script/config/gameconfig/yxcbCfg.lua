yxcbCfg={
    cfg1={
        type=1,
        _activeCfg=true,
        --活动显示排序（值越小，排序越靠前，新活动或配置，需要更小的值）
        sortId=-8,
        --前端版本 1元宵 2德国绿帽
        version=1,
        --开启等级
        levelLimit=30,
        --建筑随机范围
        bulidRange=10,
        --建筑建造初始时间 （秒）
        initTime=1800,
        --帮助建造时间缩短系数 剩余时间=initTime/timeShort
        timeShort=1.6,
        --每个建筑可被建造次数限制
        helpLimit=5,
        --每人每天可帮助别人建造次数
        helpTimes=20,
        --建筑建造完成后持续时间 （秒）
        duration=1800,
        --每个建筑奖励上限
        rewardLimit=10,
        --每人每天可领取建筑奖励次数限制
        personLimt=50,
        --四个箱子id （绿 蓝 橙 红）背包道具
        boxId={"p8564","p8565","p8566","p8567"},
        --宝箱进度条 （参考军旅宿舍）
        boxLoading={{"p8564","p8565","p8566","p8567","p8565","p8566","p8567","p8566","p8567"},{10,20,30,40,80,100,70,50,100}},
        --分别产出的进度道具数量(绿,蓝,橙,红)
        getPoint={1,5,10,30},
        --分别产出的炮仗
        getUpProp={1,5,10,30},
        --升级道具
        upProp={yxcb={{p1=1,index=1}}},
        --进度道具
        progressProp={yxcb={{p2=1,index=1}}},
        --城堡道具
        bulidProp={p={{p8563=1,index=1}}},
        --帮助建造奖励奖池
        p1={p={{p6330=1,index=1},{p6329=1,index=2},{p8120=5,index=5}},shipFormation={{p3=5,index=3}},tac={{r3=10,index=4}}},
        --建筑奖励奖池
        p2={p={{p8567=3,index=1},{p8567=2,index=2},{p8567=1,index=3},{p8566=5,index=4},{p8566=3,index=5},{p8566=2,index=6},{p8566=1,index=7},{p8565=10,index=8},{p8565=8,index=9},{p8565=5,index=10},{p8565=2,index=11},{p8565=1,index=12},{p8564=10,index=13},{p8564=8,index=14},{p8564=6,index=15},{p8564=5,index=16},{p8564=2,index=17},{p8564=1,index=18}}},
        --灯笼升级奖励输出：lv=等级 （默认0级）；n=升到本级需要炮仗数；r=奖励内容；
        upRewardList={
            {lv=1,n=100,r={p={{p8118=1,index=1},{p4613=5,index=3}},shipFormation={{p4=2,index=2}}}},
            {lv=2,n=200,r={p={{p8118=1,index=1},{p4613=5,index=3}},shipFormation={{p4=2,index=2},{p3=100,index=4}}}},
            {lv=3,n=500,r={p={{p8118=2,index=1},{p4613=10,index=3}},shipFormation={{p4=5,index=2},{p3=150,index=4}}}},
            {lv=4,n=1000,r={p={{p8118=5,index=1},{p4613=15,index=3}},shipFormation={{p4=8,index=2},{p3=200,index=4}}}},
            {lv=5,n=2000,r={p={{p8118=5,index=1},{p4613=20,index=3},{p8120=250,index=5}},shipFormation={{p4=8,index=2},{p3=250,index=4}}}},
            {lv=6,n=4000,r={p={{p4527=1,index=1},{p4613=20,index=3},{p8120=300,index=5}},shipFormation={{p4=10,index=2},{p3=300,index=4}}}},
            {lv=7,n=6500,r={p={{p8118=10,index=1},{p4613=20,index=3},{p8120=350,index=5}},shipFormation={{p4=10,index=2},{p3=350,index=4}}}},
            {lv=8,n=10000,r={p={{p4527=1,index=1},{p4613=20,index=3},{p8120=400,index=5}},shipFormation={{p4=10,index=2},{p3=400,index=4}}}},
            {lv=9,n=15000,r={p={{p8118=15,index=1},{p4613=20,index=3},{p8120=450,index=5}},shipFormation={{p4=15,index=2},{p3=450,index=4}}}},
            {lv=10,n=20000,r={p={{p8591=1,index=1},{p4527=2,index=2},{p8120=500,index=5}},shipFormation={{p4=15,index=3},{p3=500,index=4}}}},
        },
    },
    cfg2={
        type=1,
        _activeCfg=true,
        --活动显示排序（值越小，排序越靠前，新活动或配置，需要更小的值）
        sortId=-8,
        --前端版本 1元宵 2德国绿帽
        version=2,
        --开启等级
        levelLimit=30,
        --建筑随机范围
        bulidRange=10,
        --建筑建造初始时间 （秒）
        initTime=1800,
        --帮助建造时间缩短系数 剩余时间=initTime/timeShort
        timeShort=1.6,
        --每个建筑可被建造次数限制
        helpLimit=5,
        --每人每天可帮助别人建造次数
        helpTimes=20,
        --建筑建造完成后持续时间 （秒）
        duration=1800,
        --每个建筑奖励上限
        rewardLimit=10,
        --每人每天可领取建筑奖励次数限制
        personLimt=50,
        --四个箱子id （绿 蓝 橙 红）背包道具
        boxId={"p8577","p8578","p8579","p8580"},
        --宝箱进度条 （参考军旅宿舍）
        boxLoading={{"p8577","p8578","p8579","p8580","p8578","p8579","p8580","p8579","p8580"},{10,20,30,40,80,100,70,50,100}},
        --分别产出的进度道具数量(绿,蓝,橙,红)
        getPoint={1,5,10,30},
        --分别产出的炮仗
        getUpProp={1,5,10,30},
        --升级道具
        upProp={yxcb={{p3=1,index=1}}},
        --进度道具
        progressProp={yxcb={{p4=1,index=1}}},
        --城堡道具
        bulidProp={p={{p8576=1,index=1}}},
        --帮助建造奖励奖池
        p1={p={{p6330=1,index=1},{p6329=1,index=2},{p8120=5,index=5}},shipFormation={{p3=5,index=3}},tac={{r3=10,index=4}}},
        --建筑奖励奖池
        p2={p={{p8580=3,index=1},{p8580=2,index=2},{p8580=1,index=3},{p8579=5,index=4},{p8579=3,index=5},{p8579=2,index=6},{p8579=1,index=7},{p8578=10,index=8},{p8578=8,index=9},{p8578=5,index=10},{p8578=2,index=11},{p8578=1,index=12},{p8577=10,index=13},{p8577=8,index=14},{p8577=6,index=15},{p8577=5,index=16},{p8577=2,index=17},{p8577=1,index=18}}},
        --灯笼升级奖励输出：lv=等级 （默认0级）；n=升到本级需要炮仗数；r=奖励内容；
        upRewardList={
            {lv=1,n=100,r={p={{p8118=1,index=1},{p4613=5,index=3}},shipFormation={{p4=2,index=2}}}},
            {lv=2,n=200,r={p={{p8118=1,index=1},{p4613=8,index=3}},shipFormation={{p4=2,index=2},{p3=100,index=4}}}},
            {lv=3,n=500,r={p={{p8118=2,index=1},{p4613=10,index=3}},shipFormation={{p4=5,index=2},{p3=150,index=4}}}},
            {lv=4,n=1000,r={p={{p8118=5,index=1},{p4613=12,index=3}},shipFormation={{p4=10,index=2},{p3=200,index=4}}}},
            {lv=5,n=2000,r={p={{p8118=5,index=1},{p4613=14,index=3},{p8120=250,index=5}},shipFormation={{p4=10,index=2},{p3=250,index=4}}}},
            {lv=6,n=3000,r={p={{p4533=1,index=1},{p4613=16,index=3},{p8120=300,index=5}},shipFormation={{p4=15,index=2},{p3=300,index=4}}}},
            {lv=7,n=4500,r={p={{p8118=10,index=1},{p4613=18,index=3},{p8120=350,index=5}},shipFormation={{p4=15,index=2},{p3=350,index=4}}}},
            {lv=8,n=6000,r={p={{p4533=1,index=1},{p4613=20,index=3},{p8120=400,index=5}},shipFormation={{p4=20,index=2},{p3=400,index=4}}}},
            {lv=9,n=8000,r={p={{p8118=15,index=1},{p4613=22,index=3},{p8120=450,index=5}},shipFormation={{p4=20,index=2},{p3=450,index=4}}}},
            {lv=10,n=10000,r={p={{p8591=1,index=1},{p4527=2,index=2},{p8120=500,index=5}},shipFormation={{p4=15,index=3},{p3=500,index=4}}}},
        },
    },
}
