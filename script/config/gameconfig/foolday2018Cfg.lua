foolday2018Cfg ={
    _isAllianceActivity = true,
    multiSelectType = true,
    cfg1={
        sortid=231,
        type=1,
        --积分需求
        supportNeed={5520,6300,21000},
        --任务刷新消耗（超出次数限制按照最后一个价格消耗）
        refreshCost={0,20,20,20,20,20,20},
        --排行榜上榜限制
        rLimit=32820,
        --分数说明,依次为面具/礼帽/红鼻头
        point={2,5,25},
        --排名区间
        section={{1,1},{2,2},{3,3},{4,5},{6,10}},
        --排行榜排名上限
        rNumLimit=10,
        --任务数量限制
        taskLimit=10,
        --礼包价格
        cost=260,
        --充值额度
        rechargeNum=600,
        --军团任务奖励领取限制
        aTaskLimit=40,
        --排行榜奖励领取限制
        rGetLimit=40,
        rank={
            --排行榜奖励1
            {p={{p4002=8,index=1},{p4877=1,index=2},{p3416=2,index=3},{p3417=2,index=4},{p3418=2,index=5}}},
            
            --排行榜奖励2
            {p={{p4002=5,index=1},{p4876=1,index=2},{p3416=2,index=3},{p3417=2,index=4},{p3418=2,index=5}}},
            
            --排行榜奖励3
            {p={{p4002=3,index=1},{p4875=1,index=2},{p3416=1,index=3},{p3417=1,index=4},{p3418=1,index=5}}},
            
            --排行榜奖励4
            {p={{p4002=2,index=1},{p4874=1,index=2},{p3405=1,index=3},{p3410=1,index=4},{p3415=1,index=5}}},
            
            --排行榜奖励5
            {p={{p4002=2,index=1},{p4874=1,index=2},{p3404=2,index=3},{p3409=2,index=4},{p3414=2,index=5}}},
            
        },
        gift={
            --积分奖励1
            {p={{p3436=15,index=1},{p481=1,index=2},{p447=15,index=3}}},
            
            --积分奖励2
            {e={{p1=12,index=1},{p2=20,index=2},{p3=40,index=3},{p4=4000,index=4}}},
            
            --积分奖励3
            {p={{p4028=10,index=1},{p4027=15,index=2},{p4037=20,index=3},{p4038=20,index=4},{p4039=20,index=5},{p4040=20,index=6}}},
            
            --大奖奖励
            {p={{p4875=2,index=1},{p4874=4,index=2},{p4873=6,index=3}}},
            
        },
        --礼包内容
        recharge1={foolday={{foolday_a3=4,index=1},{foolday_a2=2,index=2},{foolday_a1=10,index=3}}},
        --累计充值达到X钻时奖励（循环）
        recharge2={foolday={{foolday_a3=4,index=1},{foolday_a2=2,index=2},{foolday_a1=5,index=3}}},
        pool={
            --兑换奖池1
            pool1={p={{p19=1,index=2},{p621=1,index=3},{p622=1,index=4},{p623=1,index=5},{p624=1,index=6},{p625=1,index=7},{p626=1,index=8},{p627=1,index=9}},am={{exp=400,index=1}}},
            
            --兑换奖池2
            pool2={f={{e1=400,index=1},{e2=400,index=2},{e3=400,index=3}},p={{p26=3,index=4},{p26=3,index=5},{p26=3,index=6},{p26=3,index=7},{p26=3,index=8}}},
            
            --兑换奖池3
            pool3={o={{a10044=1,index=4},{a10054=1,index=5},{a10064=1,index=6},{a10074=1,index=7},{a10083=1,index=7},{a10094=1,index=7},{a10114=1,index=7},{a10124=1,index=7},{a20154=1,index=7}},p={{p4873=1,index=1},{p4872=1,index=2},{p4871=1,index=3}}},
            
        },
        --任务列表
        taskList={
            --攻打X次世界资源点
            {taskType="pe",num=10,reward={foolday={{foolday_a1=5,index=1}}}},
            --世界地图其他玩家--攻打X次
            {taskType="pp",num=5,reward={foolday={{foolday_a2=2,index=1},{foolday_a1=3,index=2}}}},
            --进行X次配件强化
            {taskType="au",num=5,reward={foolday={{foolday_a1=2,index=1}}}},
            --军事演习进行X次战斗
            {taskType="mb",num=5,reward={foolday={{foolday_a2=4,index=1},{foolday_a1=3,index=2}}}},
            --进行X次军团捐献
            {taskType="ad",num=8,reward={foolday={{foolday_a2=5,index=1},{foolday_a1=1,index=2}}}},
            --充值金币
            {taskType="gb",num=200,reward={foolday={{foolday_a3=3,index=1}}}},
            --攻打X次剧情战役
            {taskType="jq",num=5,reward={foolday={{foolday_a1=5,index=1}}}},
            --攻打X次海盗
            {taskType="fa",num=3,reward={foolday={{foolday_a2=4,index=1},{foolday_a1=2,index=2}}}},
            --攻打X次关卡
            {taskType="cn",num=10,reward={foolday={{foolday_a1=5,index=1}}}},
            --购买X次体力
            {taskType="tl",num=3,reward={foolday={{foolday_a3=2,index=1},{foolday_a2=3,index=2},{foolday_a1=3,index=3}}}},
            --招募x次将领
            {taskType="jz",num=5,reward={foolday={{foolday_a2=2,index=1},{foolday_a1=4,index=2}}}},
            --异星商店中购买X件货物
            {taskType="rs",num=3,reward={foolday={{foolday_a3=2,index=1},{foolday_a2=2,index=2},{foolday_a1=3,index=3}}}},
            --攻打X次远征
            {taskType="ez",num=3,reward={foolday={{foolday_a2=4,index=1},{foolday_a1=3,index=2}}}},
            --攻打X次富矿
            {taskType="rb",num=4,reward={foolday={{foolday_a2=5,index=1}}}},
            --抽取超级装备X次（金币与水晶抽取都算）
            {taskType="fb",num=5,reward={foolday={{foolday_a2=3,index=1},{foolday_a1=3,index=2}}}},
            --攻打X次补给线
            {taskType="ab",num=5,reward={foolday={{foolday_a1=5,index=1}}}},
        },
        --军团任务
        allianceTask={
            {type="cn",num=1350,index=1,reward={foolday={{foolday_a3=4,index=1},{foolday_a2=10,index=2},{foolday_a1=12,index=3}}}},
            {type="tl",num=100,index=2,reward={foolday={{foolday_a3=4,index=1},{foolday_a2=10,index=2},{foolday_a1=12,index=3}}}},
            {type="jq",num=50,index=3,reward={foolday={{foolday_a3=4,index=1},{foolday_a2=10,index=2},{foolday_a1=12,index=3}}}},
            {type="fb",num=200,index=4,reward={foolday={{foolday_a3=4,index=1},{foolday_a2=10,index=2},{foolday_a1=12,index=3}}}},
            {type="ad",num=300,index=5,reward={foolday={{foolday_a3=4,index=1},{foolday_a2=10,index=2},{foolday_a1=12,index=3}}}},
            {type="mb",num=240,index=6,reward={foolday={{foolday_a3=4,index=1},{foolday_a2=10,index=2},{foolday_a1=12,index=3}}}},
        },
    },
    cfg2={
        sortid=231,
        type=1,
        --积分需求
        supportNeed={5500,6200,20900},
        --任务刷新消耗（超出次数限制按照最后一个价格消耗）
        refreshCost={0,20,20,20,20,20,20},
        --排行榜上榜限制
        rLimit=32600,
        --分数说明,依次为面具/礼帽/红鼻头
        point={2,5,25},
        --排名区间
        section={{1,1},{2,2},{3,3},{4,5},{6,10}},
        --排行榜排名上限
        rNumLimit=10,
        --任务数量限制
        taskLimit=10,
        --礼包价格
        cost=260,
        --充值额度
        rechargeNum=600,
        --军团任务奖励领取限制
        aTaskLimit=40,
        --排行榜奖励领取限制
        rGetLimit=40,
        rank={
            --排行榜奖励1
            {f={{e1=30000,index=3}},p={{p4202=10,index=1},{p4878=1,index=2}}},
            
            --排行榜奖励2
            {f={{e1=20000,index=3}},p={{p4202=6,index=1},{p4877=1,index=2}}},
            
            --排行榜奖励3
            {f={{e1=15000,index=3}},p={{p4202=4,index=1},{p4876=1,index=2}}},
            
            --排行榜奖励4
            {f={{e1=10000,index=3}},p={{p4202=3,index=1},{p4875=1,index=2}}},
            
            --排行榜奖励5
            {f={{e1=5000,index=3}},p={{p4202=2,index=1},{p4874=1,index=2}}},
            
        },
        gift={
            --积分奖励1
            {p={{p3436=20,index=1},{p481=1,index=2},{p5300=5,index=3}}},
            
            --积分奖励2
            {e={{p1=15,index=1},{p2=30,index=2},{p3=150,index=3},{p4=7500,index=4},{p6=20,index=5}}},
            
            --积分奖励3
            {p={{p4032=12,index=1},{p4037=30,index=3},{p4038=30,index=4},{p4039=30,index=5},{p4040=30,index=6}},aw={{exp=5000,index=2}}},
            
            --大奖奖励
            {p={{p4202=3,index=1},{p4201=50,index=2}}},
            
        },
        --礼包内容
        recharge1={foolday={{foolday_a3=4,index=1},{foolday_a2=2,index=2},{foolday_a1=10,index=3}}},
        --累计充值达到X钻时奖励（循环）
        recharge2={foolday={{foolday_a3=5,index=1},{foolday_a2=3,index=2},{foolday_a1=5,index=3}}},
        pool={
            --兑换奖池1
            pool1={badge={{mp1=1,index=1},{mp2=1,index=2},{mp3=1,index=3},{mp4=1,index=4},{mp5=1,index=5},{mp6=1,index=6}},aw={{ap1=1,index=3},{ap2=1,index=4},{ap3=1,index=5},{ap4=1,index=6},{ap5=1,index=7}}},
            
            --兑换奖池2
            pool2={f={{e1=200,index=1},{e2=200,index=2},{e3=200,index=3}},am={{exp=300,index=4}},aw={{exp=300,index=5}},badge={{exp=50,index=6}}},
            
            --兑换奖池3
            pool3={o={{a10045=1,index=4},{a20055=1,index=5},{a20065=1,index=6},{a10075=1,index=7},{a10084=1,index=7},{a10095=1,index=7},{a20115=1,index=7},{a20125=1,index=7},{a20155=1,index=7}},p={{p4875=1,index=1},{p4873=1,index=2},{p4854=1,index=3}}},
            
        },
        --任务列表
        taskList={
            --攻打X次世界资源点
            {taskType="pe",num=10,reward={foolday={{foolday_a1=5,index=1}}}},
            --世界地图其他玩家--攻打X次
            {taskType="pp",num=5,reward={foolday={{foolday_a2=2,index=1},{foolday_a1=3,index=2}}}},
            --进行X次配件强化
            {taskType="au",num=5,reward={foolday={{foolday_a1=2,index=1}}}},
            --军事演习进行X次战斗
            {taskType="mb",num=5,reward={foolday={{foolday_a2=4,index=1},{foolday_a1=3,index=2}}}},
            --进行X次军团捐献
            {taskType="ad",num=8,reward={foolday={{foolday_a2=5,index=1},{foolday_a1=1,index=2}}}},
            --充值金币
            {taskType="gb",num=200,reward={foolday={{foolday_a3=3,index=1}}}},
            --攻打X次剧情战役
            {taskType="jq",num=5,reward={foolday={{foolday_a1=5,index=1}}}},
            --攻打X次海盗
            {taskType="fa",num=3,reward={foolday={{foolday_a2=4,index=1},{foolday_a1=2,index=2}}}},
            --攻打X次关卡
            {taskType="cn",num=10,reward={foolday={{foolday_a1=5,index=1}}}},
            --购买X次体力
            {taskType="tl",num=3,reward={foolday={{foolday_a3=2,index=1},{foolday_a2=3,index=2},{foolday_a1=3,index=3}}}},
            --招募x次将领
            {taskType="jz",num=5,reward={foolday={{foolday_a2=2,index=1},{foolday_a1=4,index=2}}}},
            --异星商店中购买X件货物
            {taskType="rs",num=3,reward={foolday={{foolday_a3=2,index=1},{foolday_a2=2,index=2},{foolday_a1=3,index=3}}}},
            --攻打X次远征
            {taskType="ez",num=3,reward={foolday={{foolday_a2=4,index=1},{foolday_a1=3,index=2}}}},
            --攻打X次富矿
            {taskType="rb",num=4,reward={foolday={{foolday_a2=5,index=1}}}},
            --抽取超级装备X次（金币与水晶抽取都算）
            {taskType="fb",num=5,reward={foolday={{foolday_a2=3,index=1},{foolday_a1=3,index=2}}}},
            --攻打X次补给线
            {taskType="ab",num=5,reward={foolday={{foolday_a1=5,index=1}}}},
        },
        --军团任务
        allianceTask={
            {type="cn",num=1350,index=1,reward={foolday={{foolday_a3=4,index=1},{foolday_a2=10,index=2},{foolday_a1=12,index=3}}}},
            {type="tl",num=100,index=2,reward={foolday={{foolday_a3=4,index=1},{foolday_a2=10,index=2},{foolday_a1=12,index=3}}}},
            {type="jq",num=50,index=3,reward={foolday={{foolday_a3=4,index=1},{foolday_a2=10,index=2},{foolday_a1=12,index=3}}}},
            {type="fb",num=200,index=4,reward={foolday={{foolday_a3=4,index=1},{foolday_a2=10,index=2},{foolday_a1=12,index=3}}}},
            {type="ad",num=300,index=5,reward={foolday={{foolday_a3=4,index=1},{foolday_a2=10,index=2},{foolday_a1=12,index=3}}}},
            {type="mb",num=240,index=6,reward={foolday={{foolday_a3=4,index=1},{foolday_a2=10,index=2},{foolday_a1=12,index=3}}}},
        },
    },
    cfg3={
        sortid=231,
        type=1,
        --积分需求
        supportNeed={5500,6200,20900},
        --任务刷新消耗（超出次数限制按照最后一个价格消耗）
        refreshCost={0,20,20,20,20,20,20},
        --排行榜上榜限制
        rLimit=32600,
        --分数说明,依次为面具/礼帽/红鼻头
        point={2,5,25},
        --排名区间
        section={{1,1},{2,2},{3,3},{4,5},{6,10}},
        --排行榜排名上限
        rNumLimit=10,
        --任务数量限制
        taskLimit=10,
        --礼包价格
        cost=260,
        --充值额度
        rechargeNum=600,
        --军团任务奖励领取限制
        aTaskLimit=40,
        --排行榜奖励领取限制
        rGetLimit=40,
        rank={
            --排行榜奖励1
            {f={{e1=30000,index=3}},p={{p4202=10,index=1},{p4878=1,index=2}}},
            
            --排行榜奖励2
            {f={{e1=20000,index=3}},p={{p4202=6,index=1},{p4877=1,index=2}}},
            
            --排行榜奖励3
            {f={{e1=15000,index=3}},p={{p4202=4,index=1},{p4876=1,index=2}}},
            
            --排行榜奖励4
            {f={{e1=10000,index=3}},p={{p4202=3,index=1},{p4875=1,index=2}}},
            
            --排行榜奖励5
            {f={{e1=5000,index=3}},p={{p4202=2,index=1},{p4874=1,index=2}}},
            
        },
        gift={
            --积分奖励1
            {p={{p3436=20,index=1},{p481=1,index=2},{p5300=5,index=3}}},
            
            --积分奖励2
            {e={{p1=15,index=1},{p2=30,index=2},{p3=150,index=3},{p4=7500,index=4},{p6=20,index=5}}},
            
            --积分奖励3
            {p={{p4032=12,index=1},{p4037=30,index=3},{p4038=30,index=4},{p4039=30,index=5},{p4040=30,index=6}},aw={{exp=5000,index=2}}},
            
            --大奖奖励
            {p={{p4202=3,index=1},{p4201=50,index=2}}},
            
        },
        --礼包内容
        recharge1={foolday={{foolday_a3=4,index=1},{foolday_a2=2,index=2},{foolday_a1=10,index=3}}},
        --累计充值达到X钻时奖励（循环）
        recharge2={foolday={{foolday_a3=5,index=1},{foolday_a2=2,index=2},{foolday_a1=5,index=3}}},
        pool={
            --兑换奖池1
            pool1={p={{p601=2,index=1},{p19=1,index=2}},aw={{ap1=1,index=3},{ap2=1,index=4},{ap3=1,index=5},{ap4=1,index=6},{ap5=1,index=7}}},
            
            --兑换奖池2
            pool2={f={{e1=200,index=1},{e2=200,index=2},{e3=200,index=3}},p={{p447=1,index=6}},am={{exp=300,index=4}},aw={{exp=300,index=5}}},
            
            --兑换奖池3
            pool3={o={{a10045=1,index=4},{a20055=1,index=5},{a20065=1,index=6},{a10075=1,index=7},{a10084=1,index=7},{a10095=1,index=7},{a20115=1,index=7},{a20125=1,index=7},{a20155=1,index=7}},p={{p4875=1,index=1},{p4873=1,index=2},{p4854=1,index=3}}},
            
        },
        --任务列表
        taskList={
            --攻打X次世界资源点
            {taskType="pe",num=10,reward={foolday={{foolday_a1=5,index=1}}}},
            --世界地图其他玩家--攻打X次
            {taskType="pp",num=5,reward={foolday={{foolday_a2=2,index=1},{foolday_a1=3,index=2}}}},
            --进行X次配件强化
            {taskType="au",num=5,reward={foolday={{foolday_a1=2,index=1}}}},
            --军事演习进行X次战斗
            {taskType="mb",num=5,reward={foolday={{foolday_a2=4,index=1},{foolday_a1=3,index=2}}}},
            --进行X次军团捐献
            {taskType="ad",num=8,reward={foolday={{foolday_a2=5,index=1},{foolday_a1=1,index=2}}}},
            --充值金币
            {taskType="gb",num=200,reward={foolday={{foolday_a3=3,index=1}}}},
            --攻打X次剧情战役
            {taskType="jq",num=5,reward={foolday={{foolday_a1=5,index=1}}}},
            --攻打X次海盗
            {taskType="fa",num=3,reward={foolday={{foolday_a2=4,index=1},{foolday_a1=2,index=2}}}},
            --攻打X次关卡
            {taskType="cn",num=10,reward={foolday={{foolday_a1=5,index=1}}}},
            --购买X次体力
            {taskType="tl",num=3,reward={foolday={{foolday_a3=2,index=1},{foolday_a2=3,index=2},{foolday_a1=3,index=3}}}},
            --招募x次将领
            {taskType="jz",num=5,reward={foolday={{foolday_a2=2,index=1},{foolday_a1=4,index=2}}}},
            --异星商店中购买X件货物
            {taskType="rs",num=3,reward={foolday={{foolday_a3=2,index=1},{foolday_a2=2,index=2},{foolday_a1=3,index=3}}}},
            --攻打X次远征
            {taskType="ez",num=3,reward={foolday={{foolday_a2=4,index=1},{foolday_a1=3,index=2}}}},
            --攻打X次富矿
            {taskType="rb",num=4,reward={foolday={{foolday_a2=5,index=1}}}},
            --抽取超级装备X次（金币与水晶抽取都算）
            {taskType="fb",num=5,reward={foolday={{foolday_a2=3,index=1},{foolday_a1=3,index=2}}}},
            --攻打X次补给线
            {taskType="ab",num=5,reward={foolday={{foolday_a1=5,index=1}}}},
        },
        --军团任务
        allianceTask={
            {type="cn",num=1350,index=1,reward={foolday={{foolday_a3=4,index=1},{foolday_a2=10,index=2},{foolday_a1=12,index=3}}}},
            {type="tl",num=100,index=2,reward={foolday={{foolday_a3=4,index=1},{foolday_a2=10,index=2},{foolday_a1=12,index=3}}}},
            {type="jq",num=50,index=3,reward={foolday={{foolday_a3=4,index=1},{foolday_a2=10,index=2},{foolday_a1=12,index=3}}}},
            {type="fb",num=200,index=4,reward={foolday={{foolday_a3=4,index=1},{foolday_a2=10,index=2},{foolday_a1=12,index=3}}}},
            {type="ad",num=300,index=5,reward={foolday={{foolday_a3=4,index=1},{foolday_a2=10,index=2},{foolday_a1=12,index=3}}}},
            {type="mb",num=240,index=6,reward={foolday={{foolday_a3=4,index=1},{foolday_a2=10,index=2},{foolday_a1=12,index=3}}}},
        },
    },
}
