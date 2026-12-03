serverCompetitionCfg={
    cfg1={
        sortid=231,
        type=1,
        --开启等级限制（新服配置）
        levelLimit=10,
        --比拼结束时间（此时间后停止获得积分并进入结算时间，结算时间为半个小时，结算后进入领奖时间，领奖时间持续到活动结束）
        deadline=22,
        --个人积分需求比例
        personalScore={0.2,0.5,1},
        --服务器积分需求比例
        serverScore={0.2,0.5,1},
        --可转赠排名限制
        givenLimit={1,20},
        --全服奖励领取积分限制
        sGetLimit=99,
        --被转赠玩家积分限制
        givenScore=200,
        --排行榜上榜限制
        rLimit=500,
        --前端排名区间
        section={1,2,3,{4,5},{6,10},{11,20},{21,50},{51,100}},
        --服务器积分奖励领取限制
        sGiftLimit={200,500,1200},
        pgift={
            --个人积分奖励1
            {p={{p275=5,index=1},{p276=10,index=2},{p278=1,index=3}}},
            
            --个人积分奖励2
            {p={{p275=10,index=1},{p276=20,index=2},{p278=2,index=3}}},
            
            --个人积分奖励3
            {p={{p275=20,index=1},{p276=40,index=2},{p278=5,index=3}}},
            
        },
        sgift={
            --服务器积分奖励1
            {p={{p277=50,index=1},{p282=5,index=2},{p279=5,index=3}}},
            
            --服务器积分奖励2
            {p={{p277=100,index=1},{p282=10,index=2},{p279=10,index=3}}},
            
            --服务器积分奖励3
            {p={{p277=200,index=1},{p282=20,index=2},{p279=25,index=3}}},
            
        },
        rank={
            --排行榜奖励1
            {p={{p588=2,index=1},{p230=1,index=2},{p4917=2,index=3},{p881=100,index=4}}},
            
            --排行榜奖励2
            {p={{p587=2,index=1},{p230=1,index=2},{p4917=2,index=3},{p881=80,index=4}}},
            
            --排行榜奖励3
            {p={{p586=2,index=1},{p4917=2,index=2},{p881=60,index=3}}},
            
            --排行榜奖励4
            {p={{p585=2,index=1},{p4917=1,index=2},{p881=40,index=3}}},
            
            --排行榜奖励5
            {p={{p584=2,index=1},{p4917=1,index=2},{p881=30,index=3}}},
            
            --排行榜奖励6
            {p={{p267=2,index=1},{p881=20,index=2}}},
            
            --排行榜奖励7
            {p={{p267=1,index=1},{p881=10,index=2}}},
            
            --排行榜奖励8
            {p={{p807=1,index=1},{p881=5,index=2}}},
            
        },
        srank={u={{r1=10000000,index=1},{r2=10000000,index=2},{r3=10000000,index=3},{r4=10000000,index=4},{gold=10000000,index=5}}},
        --任务（前端pa=参数.标识，参数，奖励）
        taskList={
            --采集{1}的资源（钢铝钛油土）
            f1={num=600000,index=1,tType=1,pa=5},
            --消耗{1}点体力
            f2={num=1,index=2,tType=1,pa=10},
            --充值{1}钻
            f3={num=10,index=3,tType=1,pa=30},
            --消费{1}钻
            f4={num=10,index=4,tType=1,pa=20},
            --指挥中心升级{1}级（参数：等级）
            f5={num=1,index=5,tType=2,pa={{min=10,max=19,score=20},{min=20,max=29,score=160},{min=30,max=39,score=400},{min=40,max=49,score=700},{min=50,max=59,score=1200},{min=60,max=69,score=1800},{min=70,max=100,score=2600}}},
            --科研中心升级{1}级（参数：等级）
            f6={num=1,index=6,tType=2,pa={{min=10,max=19,score=20},{min=20,max=29,score=160},{min=30,max=39,score=400},{min=40,max=49,score=700},{min=50,max=59,score=1200},{min=60,max=69,score=1800},{min=70,max=100,score=2600}}},
            --生产{1}艘战舰（参数：等级）
            f7={num=10,index=7,tType=6,pa={{key=2,value=7},{key=3,value=60},{key=4,value=135},{key=5,value=285},{key=6,value=810}}},
            --改装{1}艘战舰（参数：等级）
            f8={num=10,index=8,tType=6,pa={{key=3,value=52},{key=4,value=75},{key=5,value=150},{key=6,value=525},{key=6.5,value=562},{key=7,value=675},{key=7.5,value=712}}},
            --击杀{1}艘{2}~{3}级海盗的战舰获得{4}积分（参数：等级）
            f9={num=100,index=9,tType=5,pa={{min=1,max=2,score=5},{min=3,max=4,score=7},{min=5,max=6,score=9},{min=7,max=8,score=11},{min=9,max=10,score=13},{min=11,max=12,score=15},{min=13,max=15,score=17}}},
            --获得{1}个超级装备（参数：color）
            f10={num=1,index=10,tType=4,pa={{key=2,value=1},{key=3,value=8},{key=4,value=50},{key=5,value=300}}},
            --进行{1}次海域探索
            f11={num=1,index=11,tType=1,pa=20},
            --进行{1}次贸易护航（参数：品质）
            f12={num=1,index=12,tType=4,pa={{key=2,value=100},{key=3,value=150},{key=4,value=200}}},
            --掠夺{1}次贸易船队（参数：品质）
            f13={num=1,index=13,tType=4,pa={{key=2,value=30},{key=3,value=70},{key=4,value=100}}},
            --合成产出{1}次异星宝石（产出宝石等级，失败不算）
            f14={num=1,index=14,tType=3,pa={{key=3,value=15},{key=4,value=30},{key=5,value=60},{key=6,value=150},{key=7,value=450},{key=8,value=1200},{key=9,value=3000},{key=10,value=7500}}},
        },
    },
    cfg2={
        sortid=231,
        type=1,
        --开启等级限制（老服配置）
        levelLimit=30,
        --比拼结束时间（此时间后停止获得积分并进入结算时间，结算时间为半个小时，结算后进入领奖时间，领奖时间持续到活动结束）
        deadline=22,
        --个人积分需求比例
        personalScore={0.2,0.5,1},
        --服务器积分需求比例
        serverScore={0.2,0.5,1},
        --可转赠排名限制
        givenLimit={1,20},
        --全服奖励领取积分限制
        sGetLimit=99,
        --被转赠玩家积分限制
        givenScore=200,
        --排行榜上榜限制
        rLimit=500,
        --前端排名区间
        section={1,2,3,{4,5},{6,10},{11,20},{21,50},{51,100}},
        --服务器积分奖励领取限制
        sGiftLimit={200,500,1200},
        pgift={
            --个人积分奖励1
            {p={{p275=10,index=1},{p276=20,index=2}}},
            
            --个人积分奖励2
            {p={{p585=1,index=1},{p278=10,index=2}}},
            
            --个人积分奖励3
            {p={{p586=1,index=2},{p969=10,index=3},{p970=10,index=4}}},
            
        },
        sgift={
            --服务器积分奖励1
            {p={{p277=100,index=1},{p282=10,index=2}}},
            
            --服务器积分奖励2
            {p={{p585=1,index=1},{p278=10,index=2}}},
            
            --服务器积分奖励3
            {p={{p586=1,index=2},{p971=10,index=3},{p972=10,index=4}}},
            
        },
        rank={
            --排行榜奖励1
            {p={{p4703=2,index=1},{p230=1,index=2},{p4917=2,index=3},{p881=200,index=4}}},
            
            --排行榜奖励2
            {p={{p4702=2,index=1},{p230=1,index=2},{p4917=2,index=3},{p881=160,index=4}}},
            
            --排行榜奖励3
            {p={{p4701=2,index=1},{p4917=2,index=2},{p881=120,index=3}}},
            
            --排行榜奖励4
            {p={{p4700=2,index=1},{p4917=1,index=2},{p881=100,index=3}}},
            
            --排行榜奖励5
            {p={{p816=2,index=1},{p4917=1,index=2},{p881=80,index=3}}},
            
            --排行榜奖励6
            {p={{p813=2,index=1},{p881=60,index=2}}},
            
            --排行榜奖励7
            {p={{p810=2,index=1},{p881=50,index=2}}},
            
            --排行榜奖励8
            {p={{p267=1,index=1},{p881=40,index=2}}},
            
        },
        srank={p={{p275=20,index=1},{p276=40,index=2},{p277=200,index=3},{p282=20,index=4},{p279=20,index=5}},u={{gold=30000000,index=6}}},
        --任务（前端pa=参数.标识，参数，奖励）
        taskList={
            --采集{1}的资源（钢铝钛油土）
            f1={num=3000000,index=1,tType=1,pa=5},
            --消耗{1}点体力
            f2={num=1,index=2,tType=1,pa=10},
            --充值{1}钻
            f3={num=10,index=3,tType=1,pa=30},
            --消费{1}钻
            f4={num=10,index=4,tType=1,pa=20},
            --指挥中心升级{1}级（参数：等级）
            f5={num=1,index=5,tType=2,pa={{min=30,max=39,score=400},{min=40,max=49,score=700},{min=50,max=59,score=1200},{min=60,max=69,score=1800},{min=70,max=79,score=2600},{min=80,max=89,score=3500},{min=90,max=100,score=4800}}},
            --科研中心升级{1}级（参数：等级）
            f6={num=1,index=6,tType=2,pa={{min=30,max=39,score=400},{min=40,max=49,score=700},{min=50,max=59,score=1200},{min=60,max=69,score=1800},{min=70,max=79,score=2600},{min=80,max=89,score=3500},{min=90,max=100,score=4800}}},
            --生产{1}艘战舰（参数：等级）
            f7={num=10,index=7,tType=6,pa={{key=3,value=15},{key=4,value=37},{key=5,value=75},{key=6,value=225}}},
            --改装{1}艘战舰（参数：等级）
            f8={num=10,index=8,tType=6,pa={{key=4,value=22},{key=5,value=37},{key=6,value=150},{key=6.5,value=165},{key=7,value=225},{key=7.5,value=240}}},
            --击杀{1}艘{2}~{3}级海盗的战舰获得{4}积分（参数：等级）
            f9={num=500,index=9,tType=5,pa={{min=1,max=4,score=10},{min=5,max=8,score=30},{min=9,max=12,score=50},{min=13,max=15,score=70}}},
            --获得{1}个超级装备（参数：color）
            f10={num=1,index=10,tType=4,pa={{key=2,value=1},{key=3,value=8},{key=4,value=50},{key=5,value=300}}},
            --进行{1}次海域探索
            f11={num=1,index=11,tType=1,pa=20},
            --进行{1}次贸易护航（参数：品质）
            f12={num=1,index=12,tType=4,pa={{key=2,value=100},{key=3,value=150},{key=4,value=200}}},
            --掠夺{1}次贸易船队（参数：品质）
            f13={num=1,index=13,tType=4,pa={{key=2,value=30},{key=3,value=70},{key=4,value=100}}},
            --合成产出{1}次异星宝石（产出宝石等级，失败不算）
            f14={num=1,index=14,tType=3,pa={{key=4,value=30},{key=5,value=60},{key=6,value=150},{key=7,value=450},{key=8,value=1200},{key=9,value=3000},{key=10,value=7500}}},
        },
    },
    cfg3={
        sortid=231,
        type=1,
        --开启等级限制（老服配置）
        levelLimit=30,
        --比拼结束时间（此时间后停止获得积分并进入结算时间，结算时间为半个小时，结算后进入领奖时间，领奖时间持续到活动结束）
        deadline=22,
        --个人积分需求比例
        personalScore={0.2,0.5,1},
        --服务器积分需求比例
        serverScore={0.2,0.5,1},
        --可转赠排名限制
        givenLimit={1,20},
        --全服奖励领取积分限制
        sGetLimit=99,
        --被转赠玩家积分限制
        givenScore=200,
        --排行榜上榜限制
        rLimit=500,
        --前端排名区间
        section={1,2,3,{4,5},{6,10},{11,20},{21,50},{51,100}},
        --服务器积分奖励领取限制
        sGiftLimit={200,500,1200},
        pgift={
            --个人积分奖励1
            {p={{p275=15,index=1},{p276=30,index=2}}},
            
            --个人积分奖励2
            {p={{p4820=10,index=1},{p278=15,index=2}}},
            
            --个人积分奖励3
            {p={{p4821=10,index=2},{p969=20,index=3},{p970=20,index=4}}},
            
        },
        sgift={
            --服务器积分奖励1
            {p={{p277=150,index=1},{p282=15,index=2}}},
            
            --服务器积分奖励2
            {p={{p4820=10,index=1},{p278=15,index=2}}},
            
            --服务器积分奖励3
            {p={{p4821=10,index=2},{p971=20,index=3},{p972=20,index=4}}},
            
        },
        rank={
            --排行榜奖励1
            {p={{p4705=2,index=1},{p230=1,index=2},{p4917=5,index=3},{p881=300,index=4}}},
            
            --排行榜奖励2
            {p={{p4704=2,index=1},{p230=1,index=2},{p4917=3,index=3},{p881=250,index=4}}},
            
            --排行榜奖励3
            {p={{p4703=2,index=1},{p4917=3,index=2},{p881=200,index=3}}},
            
            --排行榜奖励4
            {p={{p4702=2,index=1},{p4917=2,index=2},{p881=150,index=3}}},
            
            --排行榜奖励5
            {p={{p4702=1,index=1},{p4917=2,index=2},{p881=100,index=3}}},
            
            --排行榜奖励6
            {p={{p4830=15,index=1},{p4917=1,index=2},{p881=80,index=3}}},
            
            --排行榜奖励7
            {p={{p4830=15,index=1},{p881=50,index=2}}},
            
            --排行榜奖励8
            {p={{p4830=10,index=1},{p881=40,index=2}}},
            
        },
        srank={p={{p275=25,index=1},{p276=50,index=2},{p277=300,index=3},{p282=30,index=4},{p279=30,index=5}},u={{gold=50000000,index=6}}},
        --任务（前端pa=参数.标识，参数，奖励）
        taskList={
            --采集{1}的资源（钢铝钛油土）
            f1={num=3000000,index=1,tType=1,pa=5},
            --消耗{1}点体力
            f2={num=1,index=2,tType=1,pa=10},
            --充值{1}钻
            f3={num=10,index=3,tType=1,pa=30},
            --消费{1}钻
            f4={num=10,index=4,tType=1,pa=20},
            --指挥中心升级{1}级（参数：等级）
            f5={num=1,index=5,tType=2,pa={{min=30,max=39,score=400},{min=40,max=49,score=700},{min=50,max=59,score=1200},{min=60,max=69,score=1800},{min=70,max=79,score=2600},{min=80,max=89,score=3500},{min=90,max=100,score=4800}}},
            --科研中心升级{1}级（参数：等级）
            f6={num=1,index=6,tType=2,pa={{min=30,max=39,score=400},{min=40,max=49,score=700},{min=50,max=59,score=1200},{min=60,max=69,score=1800},{min=70,max=79,score=2600},{min=80,max=89,score=3500},{min=90,max=100,score=4800}}},
            --生产{1}艘战舰（参数：等级）
            f7={num=10,index=7,tType=6,pa={{key=3,value=15},{key=4,value=37},{key=5,value=75},{key=6,value=225}}},
            --改装{1}艘战舰（参数：等级）
            f8={num=10,index=8,tType=6,pa={{key=4,value=22},{key=5,value=37},{key=6,value=150},{key=6.5,value=165},{key=7,value=225},{key=7.5,value=240}}},
            --击杀{1}艘{2}~{3}级海盗的战舰获得{4}积分（参数：等级）
            f9={num=500,index=9,tType=5,pa={{min=1,max=4,score=10},{min=5,max=8,score=30},{min=9,max=12,score=50},{min=13,max=15,score=70}}},
            --获得{1}个超级装备（参数：color）
            f10={num=1,index=10,tType=4,pa={{key=2,value=1},{key=3,value=8},{key=4,value=50},{key=5,value=300}}},
            --进行{1}次海域探索
            f11={num=1,index=11,tType=1,pa=20},
            --进行{1}次贸易护航（参数：品质）
            f12={num=1,index=12,tType=4,pa={{key=2,value=100},{key=3,value=150},{key=4,value=200}}},
            --掠夺{1}次贸易船队（参数：品质）
            f13={num=1,index=13,tType=4,pa={{key=2,value=30},{key=3,value=70},{key=4,value=100}}},
            --合成产出{1}次异星宝石（产出宝石等级，失败不算）
            f14={num=1,index=14,tType=3,pa={{key=4,value=30},{key=5,value=60},{key=6,value=150},{key=7,value=450},{key=8,value=1200},{key=9,value=3000},{key=10,value=7500}}},
            --军演获得X场胜利
            f15={num=1,index=15,tType=1,pa=20},
            --生产AI部队x次（领取奖励x次）
            f16={num=1,index=16,tType=4,pa={{key=7,value=50},{key=8,value=60},{key=9,value=100},{key=10,value=150}}},
            --任意内政官升级一次
            f17={num=1,index=17,tType=2,pa={{min=1,max=9,score=80},{min=10,max=29,score=200},{min=30,max=50,score=400}}},
            --副官升级x次
            f18={num=1,index=18,tType=2,pa={{min=1,max=3,score=150},{min=4,max=6,score=300},{min=7,max=10,score=600}}},
        },
    },
    cfg4={
        sortid=231,
        type=1,
        --开启等级限制（老服配置）
        levelLimit=30,
        --比拼结束时间（此时间后停止获得积分并进入结算时间，结算时间为半个小时，结算后进入领奖时间，领奖时间持续到活动结束）
        deadline=22,
        --个人积分需求比例
        personalScore={0.2,0.5,1},
        --服务器积分需求比例
        serverScore={0.2,0.5,1},
        --可转赠排名限制
        givenLimit={1,20},
        --全服奖励领取积分限制
        sGetLimit=99,
        --被转赠玩家积分限制
        givenScore=200,
        --排行榜上榜限制
        rLimit=500,
        --前端排名区间
        section={1,2,3,{4,5},{6,10},{11,15},{16,20},{21,30},{31,50},{51,75},{76,100}},
        --服务器积分奖励领取限制
        sGiftLimit={200,500,1200},
        pgift={
            --个人积分奖励1
            {e={{p1=10,index=1},{p2=20,index=2},{p3=100,index=3},{p4=5000,index=4}}},
            
            --个人积分奖励2
            {e={{p1=20,index=2},{p2=40,index=3},{p3=200,index=4},{p4=10000,index=5}},p={{p4822=5,index=1}}},
            
            --个人积分奖励3
            {e={{p1=30,index=3},{p2=60,index=4},{p3=300,index=5},{p4=15000,index=6}},p={{p4822=25,index=1},{p419=1,index=2}}},
            
        },
        sgift={
            --服务器积分奖励1
            {e={{p1=10,index=1},{p2=20,index=2},{p3=100,index=3},{p4=5000,index=4}}},
            
            --服务器积分奖励2
            {e={{p1=15,index=2},{p2=30,index=3},{p3=150,index=4},{p4=7500,index=5}},p={{p4821=5,index=1}}},
            
            --服务器积分奖励3
            {e={{p1=20,index=2},{p2=40,index=3},{p3=200,index=4},{p4=10000,index=5}},p={{p4821=15,index=1}}},
            
        },
        rank={
            --排行榜奖励1
            {p={{p6483=2,index=1},{p6151=1,index=2},{p6332=100,index=4},{p6333=60,index=5}},aum={{p9=6000,index=3}}},
            
            --排行榜奖励2
            {p={{p6483=1,index=1},{p6151=2,index=2},{p6332=75,index=4},{p6333=45,index=5}},aum={{p9=4500,index=3}}},
            
            --排行榜奖励3
            {p={{p6483=1,index=1},{p6151=1,index=2},{p6332=50,index=4},{p6333=30,index=5}},aum={{p9=3000,index=3}}},
            
            --排行榜奖励4
            {p={{p6151=2,index=1},{p6332=50,index=3},{p6333=30,index=4}},aum={{p9=3000,index=2}}},
            
            --排行榜奖励5
            {p={{p6151=1,index=1},{p6332=40,index=3},{p6333=24,index=4}},aum={{p9=2400,index=2}}},
            
            --排行榜奖励6
            {p={{p6332=30,index=3},{p6333=18,index=4}},aum={{p9=1800,index=2}}},
            
            --排行榜奖励7
            {p={{p6332=25,index=2},{p6333=15,index=3}},aum={{p9=1500,index=1}}},
            
            --排行榜奖励8
            {p={{p6332=20,index=2},{p6333=12,index=3}},aum={{p9=1200,index=1}}},
            
            --排行榜奖励9
            {p={{p6332=15,index=2},{p6333=9,index=3}},aum={{p9=900,index=1}}},
            
            --排行榜奖励10
            {p={{p6332=12,index=2},{p6333=7,index=3}},aum={{p9=720,index=1}}},
            
            --排行榜奖励11
            {p={{p6332=10,index=2},{p6333=6,index=3}},aum={{p9=600,index=1}}},
            
        },
        srank={e={{p1=10,index=2},{p2=20,index=3},{p3=100,index=4},{p4=5000,index=5}},p={{p4820=10,index=1}}},
        --任务（前端pa=参数.标识，参数，奖励）
        taskList={
            --采集{1}的资源（钢铝钛油土）
            f1={num=3000000,index=1,tType=1,pa=5},
            --消耗{1}点体力
            f2={num=1,index=2,tType=1,pa=10},
            --充值{1}钻
            f3={num=10,index=3,tType=1,pa=30},
            --消费{1}钻
            f4={num=10,index=4,tType=1,pa=20},
            --指挥中心升级{1}级（参数：等级）
            f5={num=1,index=5,tType=2,pa={{min=30,max=39,score=400},{min=40,max=49,score=700},{min=50,max=59,score=1200},{min=60,max=69,score=1800},{min=70,max=79,score=2600},{min=80,max=89,score=3500},{min=90,max=100,score=4800}}},
            --科研中心升级{1}级（参数：等级）
            f6={num=1,index=6,tType=2,pa={{min=30,max=39,score=400},{min=40,max=49,score=700},{min=50,max=59,score=1200},{min=60,max=69,score=1800},{min=70,max=79,score=2600},{min=80,max=89,score=3500},{min=90,max=100,score=4800}}},
            --生产{1}艘战舰（参数：等级）
            f7={num=10,index=7,tType=6,pa={{key=3,value=15},{key=4,value=37},{key=5,value=75},{key=6,value=225}}},
            --改装{1}艘战舰（参数：等级）
            f8={num=10,index=8,tType=6,pa={{key=4,value=22},{key=5,value=37},{key=6,value=150},{key=6.5,value=165},{key=7,value=225},{key=7.5,value=240}}},
            --击杀{1}艘{2}~{3}级海盗的战舰获得{4}积分（参数：等级）
            f9={num=500,index=9,tType=5,pa={{min=1,max=4,score=10},{min=5,max=8,score=30},{min=9,max=12,score=50},{min=13,max=15,score=70}}},
            --获得{1}个超级装备（参数：color）
            f10={num=1,index=10,tType=4,pa={{key=2,value=1},{key=3,value=8},{key=4,value=50},{key=5,value=300}}},
            --进行{1}次海域探索
            f11={num=1,index=11,tType=1,pa=20},
            --进行{1}次贸易护航（参数：品质）
            f12={num=1,index=12,tType=4,pa={{key=2,value=100},{key=3,value=150},{key=4,value=200}}},
            --掠夺{1}次贸易船队（参数：品质）
            f13={num=1,index=13,tType=4,pa={{key=2,value=30},{key=3,value=70},{key=4,value=100}}},
            --合成产出{1}次异星宝石（产出宝石等级，失败不算）
            f14={num=1,index=14,tType=3,pa={{key=4,value=30},{key=5,value=60},{key=6,value=150},{key=7,value=450},{key=8,value=1200},{key=9,value=3000},{key=10,value=7500}}},
            --军演获得X场胜利
            f15={num=1,index=15,tType=1,pa=20},
            --生产AI部队x次（领取奖励x次）
            f16={num=1,index=16,tType=4,pa={{key=7,value=50},{key=8,value=60},{key=9,value=100},{key=10,value=150}}},
            --任意内政官升级一次
            f17={num=1,index=17,tType=2,pa={{min=1,max=9,score=80},{min=10,max=29,score=200},{min=30,max=50,score=400}}},
            --副官升级x次
            f18={num=1,index=18,tType=2,pa={{min=1,max=3,score=150},{min=4,max=6,score=300},{min=7,max=10,score=600}}},
        },
    },
    cfg5={
        sortid=231,
        type=1,
        --开启等级限制（老服配置）
        levelLimit=30,
        --比拼结束时间（此时间后停止获得积分并进入结算时间，结算时间为半个小时，结算后进入领奖时间，领奖时间持续到活动结束）
        deadline=22,
        --个人积分需求比例
        personalScore={0.2,0.5,1},
        --服务器积分需求比例
        serverScore={0.2,0.5,1},
        --可转赠排名限制
        givenLimit={1,20},
        --全服奖励领取积分限制
        sGetLimit=99,
        --被转赠玩家积分限制
        givenScore=200,
        --排行榜上榜限制
        rLimit=500,
        --前端排名区间
        section={1,2,3,{4,5},{6,10},{11,15},{16,20},{21,30},{31,50},{51,75},{76,100}},
        --服务器积分奖励领取限制
        sGiftLimit={200,500,1200},
        pgift={
            --个人积分奖励1
            {e={{p1=10,index=1},{p2=20,index=2},{p3=100,index=3},{p4=5000,index=4}}},
            
            --个人积分奖励2
            {e={{p1=20,index=2},{p2=40,index=3},{p3=200,index=4},{p4=10000,index=5}},p={{p4822=5,index=1}}},
            
            --个人积分奖励3
            {e={{p1=30,index=3},{p2=60,index=4},{p3=300,index=5},{p4=15000,index=6}},p={{p4822=25,index=1},{p419=1,index=2}}},
            
        },
        sgift={
            --服务器积分奖励1
            {e={{p1=10,index=1},{p2=20,index=2},{p3=100,index=3},{p4=5000,index=4}}},
            
            --服务器积分奖励2
            {e={{p1=15,index=2},{p2=30,index=3},{p3=150,index=4},{p4=7500,index=5}},p={{p4821=5,index=1}}},
            
            --服务器积分奖励3
            {e={{p1=20,index=2},{p2=40,index=3},{p3=200,index=4},{p4=10000,index=5}},p={{p4821=15,index=1}}},
            
        },
        rank={
            --排行榜奖励1
            {p={{p6484=2,index=1},{p6151=1,index=2},{p6332=100,index=4},{p6333=60,index=5}},aum={{p9=6000,index=3}}},
            
            --排行榜奖励2
            {p={{p6484=1,index=1},{p6151=2,index=2},{p6332=75,index=4},{p6333=45,index=5}},aum={{p9=4500,index=3}}},
            
            --排行榜奖励3
            {p={{p6484=1,index=1},{p6151=1,index=2},{p6332=50,index=4},{p6333=30,index=5}},aum={{p9=3000,index=3}}},
            
            --排行榜奖励4
            {p={{p6151=2,index=1},{p6332=50,index=3},{p6333=30,index=4}},aum={{p9=3000,index=2}}},
            
            --排行榜奖励5
            {p={{p6151=1,index=1},{p6332=40,index=3},{p6333=24,index=4}},aum={{p9=2400,index=2}}},
            
            --排行榜奖励6
            {p={{p6332=30,index=3},{p6333=18,index=4}},aum={{p9=1800,index=2}}},
            
            --排行榜奖励7
            {p={{p6332=25,index=2},{p6333=15,index=3}},aum={{p9=1500,index=1}}},
            
            --排行榜奖励8
            {p={{p6332=20,index=2},{p6333=12,index=3}},aum={{p9=1200,index=1}}},
            
            --排行榜奖励9
            {p={{p6332=15,index=2},{p6333=9,index=3}},aum={{p9=900,index=1}}},
            
            --排行榜奖励10
            {p={{p6332=12,index=2},{p6333=7,index=3}},aum={{p9=720,index=1}}},
            
            --排行榜奖励11
            {p={{p6332=10,index=2},{p6333=6,index=3}},aum={{p9=600,index=1}}},
            
        },
        srank={e={{p1=10,index=2},{p2=20,index=3},{p3=100,index=4},{p4=5000,index=5}},p={{p4820=10,index=1}}},
        --任务（前端pa=参数.标识，参数，奖励）
        taskList={
            --采集{1}的资源（钢铝钛油土）
            f1={num=3000000,index=1,tType=1,pa=5},
            --消耗{1}点体力
            f2={num=1,index=2,tType=1,pa=10},
            --充值{1}钻
            f3={num=10,index=3,tType=1,pa=30},
            --消费{1}钻
            f4={num=10,index=4,tType=1,pa=20},
            --指挥中心升级{1}级（参数：等级）
            f5={num=1,index=5,tType=2,pa={{min=30,max=39,score=400},{min=40,max=49,score=700},{min=50,max=59,score=1200},{min=60,max=69,score=1800},{min=70,max=79,score=2600},{min=80,max=89,score=3500},{min=90,max=100,score=4800}}},
            --科研中心升级{1}级（参数：等级）
            f6={num=1,index=6,tType=2,pa={{min=30,max=39,score=400},{min=40,max=49,score=700},{min=50,max=59,score=1200},{min=60,max=69,score=1800},{min=70,max=79,score=2600},{min=80,max=89,score=3500},{min=90,max=100,score=4800}}},
            --生产{1}艘战舰（参数：等级）
            f7={num=10,index=7,tType=6,pa={{key=3,value=15},{key=4,value=37},{key=5,value=75},{key=6,value=225}}},
            --改装{1}艘战舰（参数：等级）
            f8={num=10,index=8,tType=6,pa={{key=4,value=22},{key=5,value=37},{key=6,value=150},{key=6.5,value=165},{key=7,value=225},{key=7.5,value=240}}},
            --击杀{1}艘{2}~{3}级海盗的战舰获得{4}积分（参数：等级）
            f9={num=500,index=9,tType=5,pa={{min=1,max=4,score=10},{min=5,max=8,score=30},{min=9,max=12,score=50},{min=13,max=15,score=70}}},
            --获得{1}个超级装备（参数：color）
            f10={num=1,index=10,tType=4,pa={{key=2,value=1},{key=3,value=8},{key=4,value=50},{key=5,value=300}}},
            --进行{1}次海域探索
            f11={num=1,index=11,tType=1,pa=20},
            --进行{1}次贸易护航（参数：品质）
            f12={num=1,index=12,tType=4,pa={{key=2,value=100},{key=3,value=150},{key=4,value=200}}},
            --掠夺{1}次贸易船队（参数：品质）
            f13={num=1,index=13,tType=4,pa={{key=2,value=30},{key=3,value=70},{key=4,value=100}}},
            --合成产出{1}次异星宝石（产出宝石等级，失败不算）
            f14={num=1,index=14,tType=3,pa={{key=4,value=30},{key=5,value=60},{key=6,value=150},{key=7,value=450},{key=8,value=1200},{key=9,value=3000},{key=10,value=7500}}},
            --军演获得X场胜利
            f15={num=1,index=15,tType=1,pa=20},
            --生产AI部队x次（领取奖励x次）
            f16={num=1,index=16,tType=4,pa={{key=7,value=50},{key=8,value=60},{key=9,value=100},{key=10,value=150}}},
            --任意内政官升级一次
            f17={num=1,index=17,tType=2,pa={{min=1,max=9,score=80},{min=10,max=29,score=200},{min=30,max=50,score=400}}},
            --副官升级x次
            f18={num=1,index=18,tType=2,pa={{min=1,max=3,score=150},{min=4,max=6,score=300},{min=7,max=10,score=600}}},
        },
    },
    cfg6={
        sortid=231,
        type=1,
        --开启等级限制（老服配置）
        levelLimit=30,
        --比拼结束时间（此时间后停止获得积分并进入结算时间，结算时间为半个小时，结算后进入领奖时间，领奖时间持续到活动结束）
        deadline=22,
        --个人积分需求比例
        personalScore={0.2,0.5,1},
        --服务器积分需求比例
        serverScore={0.2,0.5,1},
        --可转赠排名限制
        givenLimit={1,20},
        --全服奖励领取积分限制
        sGetLimit=99,
        --被转赠玩家积分限制
        givenScore=200,
        --排行榜上榜限制
        rLimit=500,
        --前端排名区间
        section={1,2,3,{4,5},{6,10},{11,15},{16,20},{21,30},{31,50},{51,75},{76,100}},
        --服务器积分奖励领取限制
        sGiftLimit={200,500,1200},
        pgift={
            --个人积分奖励1
            {e={{p1=10,index=1},{p2=20,index=2},{p3=100,index=3},{p4=5000,index=4}}},
            
            --个人积分奖励2
            {e={{p1=20,index=2},{p2=40,index=3},{p3=200,index=4},{p4=10000,index=5}},p={{p4822=5,index=1}}},
            
            --个人积分奖励3
            {e={{p1=30,index=3},{p2=60,index=4},{p3=300,index=5},{p4=15000,index=6}},p={{p4822=25,index=1},{p419=1,index=2}}},
            
        },
        sgift={
            --服务器积分奖励1
            {e={{p1=10,index=1},{p2=20,index=2},{p3=100,index=3},{p4=5000,index=4}}},
            
            --服务器积分奖励2
            {e={{p1=15,index=2},{p2=30,index=3},{p3=150,index=4},{p4=7500,index=5}},p={{p4821=5,index=1}}},
            
            --服务器积分奖励3
            {e={{p1=20,index=2},{p2=40,index=3},{p3=200,index=4},{p4=10000,index=5}},p={{p4821=15,index=1}}},
            
        },
        rank={
            --排行榜奖励1
            {p={{p6485=2,index=1},{p6151=1,index=2},{p6332=100,index=4},{p6333=60,index=5}},aum={{p9=6000,index=3}}},
            
            --排行榜奖励2
            {p={{p6485=1,index=1},{p6151=2,index=2},{p6332=75,index=4},{p6333=45,index=5}},aum={{p9=4500,index=3}}},
            
            --排行榜奖励3
            {p={{p6485=1,index=1},{p6151=1,index=2},{p6332=50,index=4},{p6333=30,index=5}},aum={{p9=3000,index=3}}},
            
            --排行榜奖励4
            {p={{p6151=2,index=1},{p6332=50,index=3},{p6333=30,index=4}},aum={{p9=3000,index=2}}},
            
            --排行榜奖励5
            {p={{p6151=1,index=1},{p6332=40,index=3},{p6333=24,index=4}},aum={{p9=2400,index=2}}},
            
            --排行榜奖励6
            {p={{p6332=30,index=3},{p6333=18,index=4}},aum={{p9=1800,index=2}}},
            
            --排行榜奖励7
            {p={{p6332=25,index=2},{p6333=15,index=3}},aum={{p9=1500,index=1}}},
            
            --排行榜奖励8
            {p={{p6332=20,index=2},{p6333=12,index=3}},aum={{p9=1200,index=1}}},
            
            --排行榜奖励9
            {p={{p6332=15,index=2},{p6333=9,index=3}},aum={{p9=900,index=1}}},
            
            --排行榜奖励10
            {p={{p6332=12,index=2},{p6333=7,index=3}},aum={{p9=720,index=1}}},
            
            --排行榜奖励11
            {p={{p6332=10,index=2},{p6333=6,index=3}},aum={{p9=600,index=1}}},
            
        },
        srank={e={{p1=10,index=2},{p2=20,index=3},{p3=100,index=4},{p4=5000,index=5}},p={{p4820=10,index=1}}},
        --任务（前端pa=参数.标识，参数，奖励）
        taskList={
            --采集{1}的资源（钢铝钛油土）
            f1={num=3000000,index=1,tType=1,pa=5},
            --消耗{1}点体力
            f2={num=1,index=2,tType=1,pa=10},
            --充值{1}钻
            f3={num=10,index=3,tType=1,pa=30},
            --消费{1}钻
            f4={num=10,index=4,tType=1,pa=20},
            --指挥中心升级{1}级（参数：等级）
            f5={num=1,index=5,tType=2,pa={{min=30,max=39,score=400},{min=40,max=49,score=700},{min=50,max=59,score=1200},{min=60,max=69,score=1800},{min=70,max=79,score=2600},{min=80,max=89,score=3500},{min=90,max=100,score=4800}}},
            --科研中心升级{1}级（参数：等级）
            f6={num=1,index=6,tType=2,pa={{min=30,max=39,score=400},{min=40,max=49,score=700},{min=50,max=59,score=1200},{min=60,max=69,score=1800},{min=70,max=79,score=2600},{min=80,max=89,score=3500},{min=90,max=100,score=4800}}},
            --生产{1}艘战舰（参数：等级）
            f7={num=10,index=7,tType=6,pa={{key=3,value=15},{key=4,value=37},{key=5,value=75},{key=6,value=225}}},
            --改装{1}艘战舰（参数：等级）
            f8={num=10,index=8,tType=6,pa={{key=4,value=22},{key=5,value=37},{key=6,value=150},{key=6.5,value=165},{key=7,value=225},{key=7.5,value=240}}},
            --击杀{1}艘{2}~{3}级海盗的战舰获得{4}积分（参数：等级）
            f9={num=500,index=9,tType=5,pa={{min=1,max=4,score=10},{min=5,max=8,score=30},{min=9,max=12,score=50},{min=13,max=15,score=70}}},
            --获得{1}个超级装备（参数：color）
            f10={num=1,index=10,tType=4,pa={{key=2,value=1},{key=3,value=8},{key=4,value=50},{key=5,value=300}}},
            --进行{1}次海域探索
            f11={num=1,index=11,tType=1,pa=20},
            --进行{1}次贸易护航（参数：品质）
            f12={num=1,index=12,tType=4,pa={{key=2,value=100},{key=3,value=150},{key=4,value=200}}},
            --掠夺{1}次贸易船队（参数：品质）
            f13={num=1,index=13,tType=4,pa={{key=2,value=30},{key=3,value=70},{key=4,value=100}}},
            --合成产出{1}次异星宝石（产出宝石等级，失败不算）
            f14={num=1,index=14,tType=3,pa={{key=4,value=30},{key=5,value=60},{key=6,value=150},{key=7,value=450},{key=8,value=1200},{key=9,value=3000},{key=10,value=7500}}},
            --军演获得X场胜利
            f15={num=1,index=15,tType=1,pa=20},
            --生产AI部队x次（领取奖励x次）
            f16={num=1,index=16,tType=4,pa={{key=7,value=50},{key=8,value=60},{key=9,value=100},{key=10,value=150}}},
            --任意内政官升级一次
            f17={num=1,index=17,tType=2,pa={{min=1,max=9,score=80},{min=10,max=29,score=200},{min=30,max=50,score=400}}},
            --副官升级x次
            f18={num=1,index=18,tType=2,pa={{min=1,max=3,score=150},{min=4,max=6,score=300},{min=7,max=10,score=600}}},
        },
    },
    cfg7={
        sortid=231,
        type=1,
        --开启等级限制（老服配置）
        levelLimit=30,
        --比拼结束时间（此时间后停止获得积分并进入结算时间，结算时间为半个小时，结算后进入领奖时间，领奖时间持续到活动结束）
        deadline=22,
        --个人积分需求比例
        personalScore={0.2,0.5,1},
        --服务器积分需求比例
        serverScore={0.2,0.5,1},
        --可转赠排名限制
        givenLimit={1,20},
        --全服奖励领取积分限制
        sGetLimit=99,
        --被转赠玩家积分限制
        givenScore=200,
        --排行榜上榜限制
        rLimit=500,
        --前端排名区间
        section={1,2,3,{4,5},{6,10},{11,15},{16,20},{21,30},{31,50},{51,75},{76,100}},
        --服务器积分奖励领取限制
        sGiftLimit={200,500,1200},
        pgift={
            --个人积分奖励1
            {e={{p1=10,index=1},{p2=20,index=2},{p3=100,index=3},{p4=5000,index=4}}},
            
            --个人积分奖励2
            {e={{p1=20,index=2},{p2=40,index=3},{p3=200,index=4},{p4=10000,index=5}},p={{p4822=5,index=1}}},
            
            --个人积分奖励3
            {e={{p1=30,index=3},{p2=60,index=4},{p3=300,index=5},{p4=15000,index=6}},p={{p4822=25,index=1},{p419=1,index=2}}},
            
        },
        sgift={
            --服务器积分奖励1
            {e={{p1=10,index=1},{p2=20,index=2},{p3=100,index=3},{p4=5000,index=4}}},
            
            --服务器积分奖励2
            {e={{p1=15,index=2},{p2=30,index=3},{p3=150,index=4},{p4=7500,index=5}},p={{p4821=5,index=1}}},
            
            --服务器积分奖励3
            {e={{p1=20,index=2},{p2=40,index=3},{p3=200,index=4},{p4=10000,index=5}},p={{p4821=15,index=1}}},
            
        },
        rank={
            --排行榜奖励1
            {p={{p6486=2,index=1},{p6151=1,index=2},{p6332=100,index=4},{p6333=60,index=5}},aum={{p9=6000,index=3}}},
            
            --排行榜奖励2
            {p={{p6486=1,index=1},{p6151=2,index=2},{p6332=75,index=4},{p6333=45,index=5}},aum={{p9=4500,index=3}}},
            
            --排行榜奖励3
            {p={{p6486=1,index=1},{p6151=1,index=2},{p6332=50,index=4},{p6333=30,index=5}},aum={{p9=3000,index=3}}},
            
            --排行榜奖励4
            {p={{p6151=2,index=1},{p6332=50,index=3},{p6333=30,index=4}},aum={{p9=3000,index=2}}},
            
            --排行榜奖励5
            {p={{p6151=1,index=1},{p6332=40,index=3},{p6333=24,index=4}},aum={{p9=2400,index=2}}},
            
            --排行榜奖励6
            {p={{p6332=30,index=3},{p6333=18,index=4}},aum={{p9=1800,index=2}}},
            
            --排行榜奖励7
            {p={{p6332=25,index=2},{p6333=15,index=3}},aum={{p9=1500,index=1}}},
            
            --排行榜奖励8
            {p={{p6332=20,index=2},{p6333=12,index=3}},aum={{p9=1200,index=1}}},
            
            --排行榜奖励9
            {p={{p6332=15,index=2},{p6333=9,index=3}},aum={{p9=900,index=1}}},
            
            --排行榜奖励10
            {p={{p6332=12,index=2},{p6333=7,index=3}},aum={{p9=720,index=1}}},
            
            --排行榜奖励11
            {p={{p6332=10,index=2},{p6333=6,index=3}},aum={{p9=600,index=1}}},
            
        },
        srank={e={{p1=10,index=2},{p2=20,index=3},{p3=100,index=4},{p4=5000,index=5}},p={{p4820=10,index=1}}},
        --任务（前端pa=参数.标识，参数，奖励）
        taskList={
            --采集{1}的资源（钢铝钛油土）
            f1={num=3000000,index=1,tType=1,pa=5},
            --消耗{1}点体力
            f2={num=1,index=2,tType=1,pa=10},
            --充值{1}钻
            f3={num=10,index=3,tType=1,pa=30},
            --消费{1}钻
            f4={num=10,index=4,tType=1,pa=20},
            --指挥中心升级{1}级（参数：等级）
            f5={num=1,index=5,tType=2,pa={{min=30,max=39,score=400},{min=40,max=49,score=700},{min=50,max=59,score=1200},{min=60,max=69,score=1800},{min=70,max=79,score=2600},{min=80,max=89,score=3500},{min=90,max=100,score=4800}}},
            --科研中心升级{1}级（参数：等级）
            f6={num=1,index=6,tType=2,pa={{min=30,max=39,score=400},{min=40,max=49,score=700},{min=50,max=59,score=1200},{min=60,max=69,score=1800},{min=70,max=79,score=2600},{min=80,max=89,score=3500},{min=90,max=100,score=4800}}},
            --生产{1}艘战舰（参数：等级）
            f7={num=10,index=7,tType=6,pa={{key=3,value=15},{key=4,value=37},{key=5,value=75},{key=6,value=225}}},
            --改装{1}艘战舰（参数：等级）
            f8={num=10,index=8,tType=6,pa={{key=4,value=22},{key=5,value=37},{key=6,value=150},{key=6.5,value=165},{key=7,value=225},{key=7.5,value=240}}},
            --击杀{1}艘{2}~{3}级海盗的战舰获得{4}积分（参数：等级）
            f9={num=500,index=9,tType=5,pa={{min=1,max=4,score=10},{min=5,max=8,score=30},{min=9,max=12,score=50},{min=13,max=15,score=70}}},
            --获得{1}个超级装备（参数：color）
            f10={num=1,index=10,tType=4,pa={{key=2,value=1},{key=3,value=8},{key=4,value=50},{key=5,value=300}}},
            --进行{1}次海域探索
            f11={num=1,index=11,tType=1,pa=20},
            --进行{1}次贸易护航（参数：品质）
            f12={num=1,index=12,tType=4,pa={{key=2,value=100},{key=3,value=150},{key=4,value=200}}},
            --掠夺{1}次贸易船队（参数：品质）
            f13={num=1,index=13,tType=4,pa={{key=2,value=30},{key=3,value=70},{key=4,value=100}}},
            --合成产出{1}次异星宝石（产出宝石等级，失败不算）
            f14={num=1,index=14,tType=3,pa={{key=4,value=30},{key=5,value=60},{key=6,value=150},{key=7,value=450},{key=8,value=1200},{key=9,value=3000},{key=10,value=7500}}},
            --军演获得X场胜利
            f15={num=1,index=15,tType=1,pa=20},
            --生产AI部队x次（领取奖励x次）
            f16={num=1,index=16,tType=4,pa={{key=7,value=50},{key=8,value=60},{key=9,value=100},{key=10,value=150}}},
            --任意内政官升级一次
            f17={num=1,index=17,tType=2,pa={{min=1,max=9,score=80},{min=10,max=29,score=200},{min=30,max=50,score=400}}},
            --副官升级x次
            f18={num=1,index=18,tType=2,pa={{min=1,max=3,score=150},{min=4,max=6,score=300},{min=7,max=10,score=600}}},
        },
    },
}
