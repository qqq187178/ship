levelopenCfg={
    cfg1={
        --外观展示（1-百级，2-110级）
        appear=1,
        --开启等级限制（任务等级以此为起点，每10级增长一次任务参数和奖励）
        levelLimit=20,
        --签到天数
        signDays=7,
        --福利领取次数限制
        welfareLimit=1000,
        --排行榜上榜限制
        rLimit=500,
        --排名区间
        section={{1,1},{2,2},{3,3},{4,5},{6,10}},
        rewardTb={
            --领取福利需求的道具及数量
            welfareCost={"levelopen_a1",10},
            career={
                --签到奖励1
                {p={{p3404=1,index=2},{p4=1,index=3},{p5=1,index=4},{p44=1,index=5}},u={{gems=50,index=1}}},
                
                --签到奖励2
                {p={{p3414=1,index=2},{p4=1,index=3},{p5=1,index=4},{p44=1,index=5}},u={{gems=50,index=1}}},
                
                --签到奖励3
                {p={{p5=1,index=4},{p44=1,index=5}},u={{r1=30000000,index=1},{r2=30000000,index=2},{r3=30000000,index=3}}},
                
                --签到奖励4
                {p={{p3404=1,index=1},{p3409=1,index=2},{p5=1,index=4},{p44=1,index=5}},u={{r4=30000000,index=2}}},
                
                --签到奖励5
                {p={{p49=1,index=1},{p1=1,index=2},{p601=50,index=3},{p5=1,index=4},{p44=1,index=5}}},
                
                --签到奖励6
                {p={{p3414=1,index=1},{p3409=1,index=2},{p5=1,index=4},{p44=1,index=5}},u={{gold=30000000,index=2}}},
                
                --签到奖励7
                {p={{p4804=1,index=1},{p4802=2,index=2},{p4803=2,index=3},{p4801=5,index=4},{p4800=5,index=5}}},
                
            },
            --福利内容
            welfare={p={{p4=2,index=1},{p3403=1,index=2},{p3408=1,index=3},{p3413=1,index=4}}},
            rank={
                --排行榜奖励1
                {p={{p3303=6,index=1},{p3416=3,index=2},{p3417=3,index=3},{p3418=3,index=4}}},
                
                --排行榜奖励2
                {p={{p3303=3,index=1},{p3416=2,index=2},{p3417=2,index=3},{p3418=2,index=4}}},
                
                --排行榜奖励3
                {p={{p3303=3,index=1},{p3416=1,index=2},{p3417=1,index=3},{p3418=1,index=4}}},
                
                --排行榜奖励4
                {p={{p3303=1,index=1},{p3405=1,index=2},{p3410=1,index=3},{p3415=1,index=4}}},
                
                --排行榜奖励5
                {p={{p3303=1,index=1},{p3404=2,index=2},{p3409=2,index=3},{p3414=2,index=4}}},
                
            },
            srank={
                --服务器排行普发奖励1
                {p={{p3302=6,index=1},{p3404=3,index=2},{p3409=3,index=3},{p3414=3,index=4}}},
                
                --服务器排行普发奖励2
                {p={{p3302=3,index=1},{p3404=2,index=2},{p3409=2,index=3},{p3414=2,index=4}}},
                
                --服务器排行普发奖励3
                {p={{p3302=3,index=1},{p3404=1,index=2},{p3409=1,index=3},{p3414=1,index=4}}},
                
                --服务器排行普发奖励4
                {p={{p3302=1,index=1},{p3403=2,index=2},{p3408=2,index=3},{p3413=2,index=4}}},
                
                --服务器排行普发奖励5
                {p={{p3302=1,index=1},{p3403=1,index=2},{p3408=1,index=3},{p3413=1,index=4}}},
                
            },
            --任务（前端pa=参数.标识，参数，奖励）
            taskList={
                --升级{1}级以上的指挥中心1次
                f1={
                    {pa=10,index=1,levelLimit=20,reward={p={{p19=1,index=1}},u={{r1=25000,index=2},{r2=25000,index=3},{r3=25000,index=4}},levelopen={{levelopen_a1=1,index=5}}}},
                    {pa=20,index=2,levelLimit=30,reward={p={{p19=2,index=1}},u={{r1=50000,index=2},{r2=50000,index=3},{r3=50000,index=4}},levelopen={{levelopen_a1=1,index=5}}}},
                    {pa=30,index=3,levelLimit=40,reward={p={{p19=3,index=1}},u={{r1=100000,index=2},{r2=100000,index=3},{r3=100000,index=4}},levelopen={{levelopen_a1=2,index=5}}}},
                    {pa=40,index=4,levelLimit=50,reward={p={{p19=5,index=1}},u={{r1=200000,index=2},{r2=200000,index=3},{r3=200000,index=4}},levelopen={{levelopen_a1=2,index=5}}}},
                    {pa=50,index=5,levelLimit=60,reward={p={{p19=7,index=1}},u={{r1=500000,index=2},{r2=500000,index=3},{r3=500000,index=4}},levelopen={{levelopen_a1=3,index=5}}}},
                    {pa=60,index=6,levelLimit=70,reward={p={{p19=9,index=1}},u={{r1=1000000,index=2},{r2=1000000,index=3},{r3=1000000,index=4}},levelopen={{levelopen_a1=5,index=5}}}},
                    {pa=70,index=7,levelLimit=80,reward={p={{p3302=1,index=1}},u={{r1=2000000,index=2},{r2=2000000,index=3},{r3=2000000,index=4}},levelopen={{levelopen_a1=7,index=5}}}},
                    {pa=90,index=8,levelLimit=90,reward={p={{p3302=5,index=1}},u={{r1=20000000,index=2},{r2=20000000,index=3},{r3=20000000,index=4}},levelopen={{levelopen_a1=20,index=5}}}},
                },
                --获得{1}的人物经验
                f2={
                    {pa=8000,index=1,levelLimit=20,reward={p={{p981=1,index=1}},levelopen={{levelopen_a2=1,index=2}}}},
                    {pa=11000,index=2,levelLimit=30,reward={p={{p981=2,index=1}},levelopen={{levelopen_a2=1,index=2}}}},
                    {pa=26000,index=3,levelLimit=40,reward={p={{p982=1,index=1}},levelopen={{levelopen_a2=2,index=2}}}},
                    {pa=51000,index=4,levelLimit=50,reward={p={{p982=2,index=1}},levelopen={{levelopen_a2=3,index=2}}}},
                    {pa=105000,index=5,levelLimit=60,reward={p={{p983=1,index=1}},levelopen={{levelopen_a2=4,index=2}}}},
                    {pa=200000,index=6,levelLimit=70,reward={p={{p983=2,index=1}},levelopen={{levelopen_a2=7,index=2}}}},
                    {pa=510000,index=7,levelLimit=80,reward={p={{p988=1,index=1}},levelopen={{levelopen_a2=10,index=2}}}},
                    {pa=1800000,index=8,levelLimit=90,reward={p={{p988=2,index=1}},levelopen={{levelopen_a2=30,index=2}}}},
                },
                --升级{1}级以上的科研中心1次
                f3={
                    {pa=10,index=1,levelLimit=20,reward={u={{honors=5,index=1},{r4=10000,index=2}},levelopen={{levelopen_a1=1,index=3}}}},
                    {pa=20,index=2,levelLimit=30,reward={u={{honors=5,index=1},{r4=25000,index=2}},levelopen={{levelopen_a1=1,index=3}}}},
                    {pa=30,index=3,levelLimit=40,reward={u={{honors=10,index=1},{r4=50000,index=2}},levelopen={{levelopen_a1=2,index=3}}}},
                    {pa=40,index=4,levelLimit=50,reward={u={{honors=10,index=1},{r4=100000,index=2}},levelopen={{levelopen_a1=2,index=3}}}},
                    {pa=50,index=5,levelLimit=60,reward={u={{honors=15,index=1},{r4=250000,index=2}},levelopen={{levelopen_a1=3,index=3}}}},
                    {pa=60,index=6,levelLimit=70,reward={u={{honors=15,index=1},{r4=500000,index=2}},levelopen={{levelopen_a1=5,index=3}}}},
                    {pa=70,index=7,levelLimit=80,reward={u={{honors=20,index=1},{r4=1000000,index=2}},levelopen={{levelopen_a1=7,index=3}}}},
                    {pa=90,index=8,levelLimit=90,reward={u={{honors=100,index=1},{r4=10000000,index=2}},levelopen={{levelopen_a1=20,index=3}}}},
                },
                --攻打第{1}章之后的关卡1次
                f4={
                    {pa=1,index=1,levelLimit=20,reward={p={{p20=1,index=1}},levelopen={{levelopen_a2=1,index=2}}}},
                    {pa=2,index=2,levelLimit=30,reward={p={{p20=1,index=1}},levelopen={{levelopen_a2=1,index=2}}}},
                    {pa=3,index=3,levelLimit=40,reward={p={{p20=1,index=1}},levelopen={{levelopen_a2=2,index=2}}}},
                    {pa=5,index=4,levelLimit=50,reward={p={{p20=1,index=1}},levelopen={{levelopen_a2=3,index=2}}}},
                    {pa=7,index=5,levelLimit=60,reward={p={{p20=1,index=1}},levelopen={{levelopen_a2=5,index=2}}}},
                    {pa=9,index=6,levelLimit=70,reward={p={{p20=1,index=1}},levelopen={{levelopen_a2=7,index=2}}}},
                    {pa=11,index=7,levelLimit=80,reward={p={{p20=1,index=1}},levelopen={{levelopen_a2=9,index=2}}}},
                    {pa=15,index=8,levelLimit=90,reward={p={{p20=1,index=1}},levelopen={{levelopen_a2=12,index=2}}}},
                },
                --升级{1}级以上的科技1次
                f5={
                    {pa=10,index=1,levelLimit=20,reward={p={{p12=1,index=1},{p11=1,index=2}},u={{gold=10000,index=3}},levelopen={{levelopen_a1=1,index=4},{levelopen_a2=10,index=5}}}},
                    {pa=20,index=2,levelLimit=30,reward={p={{p12=1,index=1},{p11=1,index=2}},u={{gold=25000,index=3}},levelopen={{levelopen_a1=1,index=4},{levelopen_a2=50,index=5}}}},
                    {pa=30,index=3,levelLimit=40,reward={p={{p12=1,index=1},{p11=1,index=2}},u={{gold=50000,index=3}},levelopen={{levelopen_a1=2,index=4},{levelopen_a2=100,index=5}}}},
                    {pa=40,index=4,levelLimit=50,reward={p={{p12=1,index=1},{p11=1,index=2}},u={{gold=100000,index=3}},levelopen={{levelopen_a1=2,index=4},{levelopen_a2=200,index=5}}}},
                    {pa=50,index=5,levelLimit=60,reward={p={{p12=1,index=1},{p11=1,index=2}},u={{gold=250000,index=3}},levelopen={{levelopen_a1=3,index=4},{levelopen_a2=300,index=5}}}},
                    {pa=60,index=6,levelLimit=70,reward={p={{p12=1,index=1},{p11=1,index=2}},u={{gold=500000,index=3}},levelopen={{levelopen_a1=5,index=4},{levelopen_a2=500,index=5}}}},
                    {pa=70,index=7,levelLimit=80,reward={p={{p42=1,index=1},{p43=1,index=2}},u={{gold=1000000,index=3}},levelopen={{levelopen_a1=7,index=4},{levelopen_a2=700,index=5}}}},
                    {pa=90,index=8,levelLimit=90,reward={p={{p42=5,index=1},{p43=5,index=2}},u={{gold=10000000,index=3}},levelopen={{levelopen_a1=20,index=4},{levelopen_a2=2400,index=5}}}},
                },
            },
        },
    },
    cfg2={
        --外观展示（1-百级，2-110级）
        appear=2,
        --开启等级限制（任务等级以此为起点，每10级增长一次任务参数和奖励）
        levelLimit=20,
        --签到天数
        signDays=7,
        --福利领取次数限制
        welfareLimit=1000,
        --排行榜上榜限制
        rLimit=500,
        --排名区间
        section={{1,1},{2,2},{3,3},{4,5},{6,10}},
        rewardTb={
            --领取福利需求的道具及数量
            welfareCost={"levelopen_a1",10},
            career={
                --签到奖励1
                {p={{p3404=1,index=2},{p4=1,index=3},{p5=1,index=4},{p44=1,index=5}},u={{gems=50,index=1}}},
                
                --签到奖励2
                {p={{p3414=1,index=2},{p4=1,index=3},{p5=1,index=4},{p44=1,index=5}},u={{gems=50,index=1}}},
                
                --签到奖励3
                {p={{p5=1,index=4},{p44=1,index=5}},u={{r1=30000000,index=1},{r2=30000000,index=2},{r3=30000000,index=3}}},
                
                --签到奖励4
                {p={{p3404=1,index=1},{p3409=1,index=2},{p5=1,index=4},{p44=1,index=5}},u={{r4=30000000,index=2}}},
                
                --签到奖励5
                {p={{p49=1,index=1},{p1=1,index=2},{p601=50,index=3},{p5=1,index=4},{p44=1,index=5}}},
                
                --签到奖励6
                {p={{p3414=1,index=1},{p3409=1,index=2},{p5=1,index=4},{p44=1,index=5}},u={{gold=30000000,index=2}}},
                
                --签到奖励7
                {p={{p4804=1,index=1},{p4802=2,index=2},{p4803=2,index=3},{p4801=5,index=4},{p4800=5,index=5}}},
                
            },
            --福利内容
            welfare={p={{p4=2,index=1},{p3403=1,index=2},{p3408=1,index=3},{p3413=1,index=4}}},
            rank={
                --排行榜奖励1
                {p={{p3303=20,index=1},{p3416=3,index=2},{p3417=3,index=3},{p3418=3,index=4}}},
                
                --排行榜奖励2
                {p={{p3303=10,index=1},{p3416=2,index=2},{p3417=2,index=3},{p3418=2,index=4}}},
                
                --排行榜奖励3
                {p={{p3303=8,index=1},{p3416=1,index=2},{p3417=1,index=3},{p3418=1,index=4}}},
                
                --排行榜奖励4
                {p={{p3303=5,index=1},{p3405=1,index=2},{p3410=1,index=3},{p3415=1,index=4}}},
                
                --排行榜奖励5
                {p={{p3303=3,index=1},{p3404=2,index=2},{p3409=2,index=3},{p3414=2,index=4}}},
                
            },
            srank={
                --服务器排行普发奖励1
                {p={{p3302=20,index=1},{p3404=3,index=2},{p3409=3,index=3},{p3414=3,index=4}}},
                
                --服务器排行普发奖励2
                {p={{p3302=10,index=1},{p3404=2,index=2},{p3409=2,index=3},{p3414=2,index=4}}},
                
                --服务器排行普发奖励3
                {p={{p3302=8,index=1},{p3404=1,index=2},{p3409=1,index=3},{p3414=1,index=4}}},
                
                --服务器排行普发奖励4
                {p={{p3302=5,index=1},{p3403=2,index=2},{p3408=2,index=3},{p3413=2,index=4}}},
                
                --服务器排行普发奖励5
                {p={{p3302=3,index=1},{p3403=1,index=2},{p3408=1,index=3},{p3413=1,index=4}}},
                
            },
            --任务（前端pa=参数.标识，参数，奖励）
            taskList={
                --升级{1}级以上的指挥中心1次
                f1={
                    {pa=10,index=1,levelLimit=20,reward={p={{p19=1,index=1}},u={{r1=25000,index=2},{r2=25000,index=3},{r3=25000,index=4}},levelopen={{levelopen_a1=1,index=5}}}},
                    {pa=20,index=2,levelLimit=30,reward={p={{p19=2,index=1}},u={{r1=50000,index=2},{r2=50000,index=3},{r3=50000,index=4}},levelopen={{levelopen_a1=1,index=5}}}},
                    {pa=30,index=3,levelLimit=40,reward={p={{p19=3,index=1}},u={{r1=100000,index=2},{r2=100000,index=3},{r3=100000,index=4}},levelopen={{levelopen_a1=2,index=5}}}},
                    {pa=40,index=4,levelLimit=50,reward={p={{p19=5,index=1}},u={{r1=200000,index=2},{r2=200000,index=3},{r3=200000,index=4}},levelopen={{levelopen_a1=2,index=5}}}},
                    {pa=50,index=5,levelLimit=60,reward={p={{p19=7,index=1}},u={{r1=500000,index=2},{r2=500000,index=3},{r3=500000,index=4}},levelopen={{levelopen_a1=3,index=5}}}},
                    {pa=60,index=6,levelLimit=70,reward={p={{p19=9,index=1}},u={{r1=1000000,index=2},{r2=1000000,index=3},{r3=1000000,index=4}},levelopen={{levelopen_a1=5,index=5}}}},
                    {pa=70,index=7,levelLimit=80,reward={p={{p3302=1,index=1}},u={{r1=2000000,index=2},{r2=2000000,index=3},{r3=2000000,index=4}},levelopen={{levelopen_a1=7,index=5}}}},
                    {pa=90,index=8,levelLimit=90,reward={p={{p3302=5,index=1}},u={{r1=20000000,index=2},{r2=20000000,index=3},{r3=20000000,index=4}},levelopen={{levelopen_a1=20,index=5}}}},
                    {pa=100,index=9,levelLimit=100,reward={p={{p3302=7,index=1}},u={{r1=30000000,index=2},{r2=30000000,index=3},{r3=30000000,index=4}},levelopen={{levelopen_a1=30,index=5}}}},
                },
                --获得{1}的人物经验
                f2={
                    {pa=8000,index=1,levelLimit=20,reward={p={{p981=1,index=1}},levelopen={{levelopen_a2=1,index=2}}}},
                    {pa=11000,index=2,levelLimit=30,reward={p={{p981=2,index=1}},levelopen={{levelopen_a2=1,index=2}}}},
                    {pa=26000,index=3,levelLimit=40,reward={p={{p982=1,index=1}},levelopen={{levelopen_a2=2,index=2}}}},
                    {pa=51000,index=4,levelLimit=50,reward={p={{p982=2,index=1}},levelopen={{levelopen_a2=3,index=2}}}},
                    {pa=105000,index=5,levelLimit=60,reward={p={{p983=1,index=1}},levelopen={{levelopen_a2=4,index=2}}}},
                    {pa=200000,index=6,levelLimit=70,reward={p={{p983=2,index=1}},levelopen={{levelopen_a2=7,index=2}}}},
                    {pa=510000,index=7,levelLimit=80,reward={p={{p988=1,index=1}},levelopen={{levelopen_a2=10,index=2}}}},
                    {pa=1800000,index=8,levelLimit=90,reward={p={{p988=2,index=1}},levelopen={{levelopen_a2=30,index=2}}}},
                    {pa=2700000,index=9,levelLimit=100,reward={p={{p988=3,index=1}},levelopen={{levelopen_a2=50,index=2}}}},
                },
                --升级{1}级以上的科研中心1次
                f3={
                    {pa=10,index=1,levelLimit=20,reward={u={{honors=5,index=1},{r4=10000,index=2}},levelopen={{levelopen_a1=1,index=3}}}},
                    {pa=20,index=2,levelLimit=30,reward={u={{honors=5,index=1},{r4=25000,index=2}},levelopen={{levelopen_a1=1,index=3}}}},
                    {pa=30,index=3,levelLimit=40,reward={u={{honors=10,index=1},{r4=50000,index=2}},levelopen={{levelopen_a1=2,index=3}}}},
                    {pa=40,index=4,levelLimit=50,reward={u={{honors=10,index=1},{r4=100000,index=2}},levelopen={{levelopen_a1=2,index=3}}}},
                    {pa=50,index=5,levelLimit=60,reward={u={{honors=15,index=1},{r4=250000,index=2}},levelopen={{levelopen_a1=3,index=3}}}},
                    {pa=60,index=6,levelLimit=70,reward={u={{honors=15,index=1},{r4=500000,index=2}},levelopen={{levelopen_a1=5,index=3}}}},
                    {pa=70,index=7,levelLimit=80,reward={u={{honors=20,index=1},{r4=1000000,index=2}},levelopen={{levelopen_a1=7,index=3}}}},
                    {pa=90,index=8,levelLimit=90,reward={u={{honors=100,index=1},{r4=10000000,index=2}},levelopen={{levelopen_a1=20,index=3}}}},
                    {pa=100,index=9,levelLimit=100,reward={u={{honors=150,index=1},{r4=15000000,index=2}},levelopen={{levelopen_a1=30,index=3}}}},
                },
                --攻打第{1}章之后的关卡1次
                f4={
                    {pa=1,index=1,levelLimit=20,reward={p={{p20=1,index=1}},levelopen={{levelopen_a2=1,index=2}}}},
                    {pa=2,index=2,levelLimit=30,reward={p={{p20=1,index=1}},levelopen={{levelopen_a2=1,index=2}}}},
                    {pa=3,index=3,levelLimit=40,reward={p={{p20=1,index=1}},levelopen={{levelopen_a2=2,index=2}}}},
                    {pa=5,index=4,levelLimit=50,reward={p={{p20=1,index=1}},levelopen={{levelopen_a2=3,index=2}}}},
                    {pa=7,index=5,levelLimit=60,reward={p={{p20=1,index=1}},levelopen={{levelopen_a2=5,index=2}}}},
                    {pa=9,index=6,levelLimit=70,reward={p={{p20=1,index=1}},levelopen={{levelopen_a2=7,index=2}}}},
                    {pa=11,index=7,levelLimit=80,reward={p={{p20=1,index=1}},levelopen={{levelopen_a2=9,index=2}}}},
                    {pa=15,index=8,levelLimit=90,reward={p={{p20=1,index=1}},levelopen={{levelopen_a2=12,index=2}}}},
                    {pa=19,index=9,levelLimit=100,reward={p={{p20=1,index=1}},levelopen={{levelopen_a2=15,index=2}}}},
                },
                --升级{1}级以上的科技1次
                f5={
                    {pa=10,index=1,levelLimit=20,reward={p={{p12=1,index=1},{p11=1,index=2}},u={{gold=10000,index=3}},levelopen={{levelopen_a1=1,index=4},{levelopen_a2=10,index=5}}}},
                    {pa=20,index=2,levelLimit=30,reward={p={{p12=1,index=1},{p11=1,index=2}},u={{gold=25000,index=3}},levelopen={{levelopen_a1=1,index=4},{levelopen_a2=50,index=5}}}},
                    {pa=30,index=3,levelLimit=40,reward={p={{p12=1,index=1},{p11=1,index=2}},u={{gold=50000,index=3}},levelopen={{levelopen_a1=2,index=4},{levelopen_a2=100,index=5}}}},
                    {pa=40,index=4,levelLimit=50,reward={p={{p12=1,index=1},{p11=1,index=2}},u={{gold=100000,index=3}},levelopen={{levelopen_a1=2,index=4},{levelopen_a2=200,index=5}}}},
                    {pa=50,index=5,levelLimit=60,reward={p={{p12=1,index=1},{p11=1,index=2}},u={{gold=250000,index=3}},levelopen={{levelopen_a1=3,index=4},{levelopen_a2=300,index=5}}}},
                    {pa=60,index=6,levelLimit=70,reward={p={{p12=1,index=1},{p11=1,index=2}},u={{gold=500000,index=3}},levelopen={{levelopen_a1=5,index=4},{levelopen_a2=500,index=5}}}},
                    {pa=70,index=7,levelLimit=80,reward={p={{p42=1,index=1},{p43=1,index=2}},u={{gold=1000000,index=3}},levelopen={{levelopen_a1=7,index=4},{levelopen_a2=700,index=5}}}},
                    {pa=90,index=8,levelLimit=90,reward={p={{p42=5,index=1},{p43=5,index=2}},u={{gold=10000000,index=3}},levelopen={{levelopen_a1=20,index=4},{levelopen_a2=2400,index=5}}}},
                    {pa=100,index=9,levelLimit=100,reward={p={{p42=7,index=1},{p43=7,index=2}},u={{gold=15000000,index=3}},levelopen={{levelopen_a1=30,index=4},{levelopen_a2=3600,index=5}}}},
                },
                --升级{1}级以上的造船厂1次
                f6={
                    {pa=10,index=1,levelLimit=20,reward={p={{p393=1,index=1},{p394=1,index=2},{p395=1,index=3},{p396=1,index=4}},levelopen={{levelopen_a1=1,index=5}}}},
                    {pa=20,index=2,levelLimit=30,reward={p={{p393=2,index=1},{p394=2,index=2},{p395=2,index=3},{p396=2,index=4}},levelopen={{levelopen_a1=1,index=5}}}},
                    {pa=30,index=3,levelLimit=40,reward={p={{p393=3,index=1},{p394=3,index=2},{p395=3,index=3},{p396=3,index=4}},levelopen={{levelopen_a1=2,index=5}}}},
                    {pa=40,index=4,levelLimit=50,reward={p={{p393=4,index=1},{p394=4,index=2},{p395=4,index=3},{p396=4,index=4}},levelopen={{levelopen_a1=2,index=5}}}},
                    {pa=50,index=5,levelLimit=60,reward={p={{p393=5,index=1},{p394=5,index=2},{p395=5,index=3},{p396=5,index=4}},levelopen={{levelopen_a1=3,index=5}}}},
                    {pa=60,index=6,levelLimit=70,reward={p={{p393=6,index=1},{p394=6,index=2},{p395=6,index=3},{p396=6,index=4}},levelopen={{levelopen_a1=5,index=5}}}},
                    {pa=70,index=7,levelLimit=80,reward={p={{p393=7,index=1},{p394=7,index=2},{p395=7,index=3},{p396=7,index=4}},levelopen={{levelopen_a1=7,index=5}}}},
                    {pa=90,index=8,levelLimit=90,reward={p={{p393=9,index=1},{p394=9,index=2},{p395=9,index=3},{p396=9,index=4}},levelopen={{levelopen_a1=20,index=5}}}},
                    {pa=100,index=9,levelLimit=100,reward={p={{p393=11,index=1},{p394=11,index=2},{p395=11,index=3},{p396=11,index=4}},levelopen={{levelopen_a1=30,index=5}}}},
                },
            },
        },
    },
}
