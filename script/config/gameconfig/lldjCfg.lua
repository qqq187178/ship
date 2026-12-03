lldjCfg={
    multiSelectType = true,
    [1]={
        --备注
        --主题持续时间，活动开启时开始计算；主题任务持续时间、竞技场主题持续时间、竞技排行榜周期持续时间由该字段控制
        --主题持续时间到期后，活动主题刷新切换至一下主题，由生效系统切换时间字段控制切换至，最后一个主题持续至活动结束；主题刷新后，任务组及进度奖励更换，竞技场生效系统更换，竞技排行榜结算，挑战次数重置
        --积分找回持续时间，改字段只控制允许积分找回的时间段，不涉及奖励找回
        
        --活动类型
        _activeCfg=true,
        
        --活动排序id
        sortId=233,
        
        --活动类型
        type=1,
        
        --活动预告时间
        yg=86400,
        
        --活动开启天数
        kf=8,
        
        --是否可选择主题（1可选，0不可选）
        kx=1,
        
        --玩家参与等级限制
        lv=65,
        
        --积分排行榜积分限制（上榜门槛）
        Jk=1000,
        
        --竞技排行榜积分限制（上榜门槛）
        mk=1000,
        
        --兑换商店开启时间点（从活动开始时计算；商店开启时间点前，玩家仅可预览商店）
        skq=172800,
        
        --兑换商店兑换时间（秒，从兑换商店开启时计算；期间内玩家可自有兑换商品）
        dh=518400,
        
        --初始挑战次数
        tz=10,
        
        --每恢复一次挑战次数所需时间（秒）
        hf=7200,
        
        --购买挑战次数上限
        gm=-1,
        
        --单次购买挑战次数
        atz=5,
        
        --购买挑战次数价格
        mtz={100,300,500,800,1100,1500},
        
        --换一批CD时间（单位：秒）
        hyp=5,
        
        --带兵基数
        dbl=1000,
        
        --兑兵比例（1：x）填入值为x
        exchange=200,
        
        --可上阵最低等级战舰
        troopLevel=5.5,
        
        --单次匹配对手数量
        pp=5,
        
        --初始积分
        initScore=1000,
        
        --奖励预览
        -- zt : 主题
        -- r : 奖励
        yl={
            {zt={1},r={p={{p6756=0,index=1},{p6759=0,index=2},{p419=0,index=3},{p6620=0,index=4},{p5861=0,index=5},{p6663=0,index=6},{p4608=0,index=7}},am={{exp=0,index=8}}}},
            {zt={2},r={p={{p6757=0,index=1},{p6760=0,index=2},{p419=0,index=3},{p6620=0,index=4},{p5861=0,index=5},{p6663=0,index=6}},r={{r6=0,index=7},{r4=0,index=8},{r5=0,index=9}}}},
            {zt={3},r={p={{p55=0,index=1},{p6620=0,index=2},{p5861=0,index=3},{p6663=0,index=4},{p6065=0,index=5}}}},
        },
        --本期生效系统（1=海兵方阵，2=异星科技）
        -- id : 生效系统
        -- r : 选择奖励
        ti={
            {id={1},r={am={{exp=20000,index=1}}}},
            {id={2},r={r={{r6=100,index=1}}}},
            {id={1,2},r={p={{p20=20,index=1}}}},
        },
        --任务排序（仅前端数据统计使用）
        rwg={
            [1]={"lt1","lt2","lt3","lt4"},
            [2]={"lt1","lt2","lt3","lt4"},
            [3]={"lt1","lt2","lt3","lt4"},
        },
        
        --历练任务（lt1=在本主题下挑战x次；lt2=在本主题下累计胜利x次；lt3=在本主题下连续胜利x次；lt4=在本主题下购买x次任意特惠礼包）
        -- num : 参数1
        -- value2 : 参数2（特殊任务会包含2个参数)
        -- xj : 推荐星级
        -- zt : 主题图（icon1-竞技场任务主题图，icon2-坦克兵种任务主题图，icon3-通用任务主题图，icon4-付费任务主题图）
        -- point : 积分
        -- r : 奖励
        rw={
            [1]={
                lt1={
                    {num=1,xj=1,zt="icon1",point=5,r={p={{p6663=8,index=2}},lldj={{j1=5,index=1}},am={{exp=4000,index=3}}}},
                    {num=3,xj=1,zt="icon1",point=10,r={p={{p6663=8,index=2}},lldj={{j1=10,index=1}},am={{exp=4000,index=3}}}},
                    {num=5,xj=1,zt="icon1",point=15,r={p={{p6663=8,index=2}},lldj={{j1=15,index=1}},am={{exp=4000,index=3}}}},
                    {num=10,xj=2,zt="icon1",point=20,r={p={{p6663=10,index=2}},lldj={{j1=20,index=1}},am={{exp=5000,index=3}}}},
                    {num=15,xj=2,zt="icon1",point=25,r={p={{p6663=15,index=2}},lldj={{j1=25,index=1}},am={{exp=6000,index=3}}}},
                    {num=20,xj=2,zt="icon1",point=30,r={p={{p6663=18,index=2}},lldj={{j1=30,index=1}},am={{exp=7000,index=3}}}},
                    {num=25,xj=3,zt="icon1",point=35,r={p={{p6663=20,index=2}},lldj={{j1=35,index=1}},am={{exp=8000,index=3}}}},
                    {num=30,xj=3,zt="icon1",point=40,r={p={{p6663=20,index=2}},lldj={{j1=40,index=1}},am={{exp=9000,index=3}}}},
                    {num=40,xj=3,zt="icon1",point=45,r={p={{p6663=22,index=2}},lldj={{j1=45,index=1}},am={{exp=10000,index=3}}}},
                    {num=50,xj=3,zt="icon1",point=50,r={p={{p6663=22,index=2}},lldj={{j1=50,index=1}},am={{exp=10000,index=3}}}},
                },
                lt2={
                    {num=1,xj=2,zt="icon2",point=5,r={p={{p6663=8,index=2}},lldj={{j1=5,index=1}},am={{exp=4000,index=3}}}},
                    {num=2,xj=2,zt="icon2",point=10,r={p={{p6663=8,index=2}},lldj={{j1=10,index=1}},am={{exp=4000,index=3}}}},
                    {num=3,xj=2,zt="icon2",point=15,r={p={{p6663=8,index=2}},lldj={{j1=15,index=1}},am={{exp=4000,index=3}}}},
                    {num=5,xj=3,zt="icon2",point=20,r={p={{p6663=10,index=2}},lldj={{j1=20,index=1}},am={{exp=5000,index=3}}}},
                    {num=8,xj=3,zt="icon2",point=25,r={p={{p6663=15,index=2}},lldj={{j1=25,index=1}},am={{exp=6000,index=3}}}},
                    {num=10,xj=3,zt="icon2",point=30,r={p={{p6663=18,index=2}},lldj={{j1=30,index=1}},am={{exp=7000,index=3}}}},
                    {num=15,xj=4,zt="icon2",point=35,r={p={{p6663=20,index=2}},lldj={{j1=35,index=1}},am={{exp=8000,index=3}}}},
                    {num=20,xj=4,zt="icon2",point=40,r={p={{p6663=20,index=2}},lldj={{j1=40,index=1}},am={{exp=9000,index=3}}}},
                    {num=25,xj=4,zt="icon2",point=45,r={p={{p6663=22,index=2}},lldj={{j1=45,index=1}},am={{exp=10000,index=3}}}},
                    {num=30,xj=4,zt="icon2",point=50,r={p={{p6663=22,index=2}},lldj={{j1=50,index=1}},am={{exp=10000,index=3}}}},
                },
                lt3={
                    {num=1,xj=3,zt="icon3",point=20,r={p={{p6663=12,index=2}},lldj={{j1=20,index=1}},am={{exp=6000,index=3}}}},
                    {num=2,xj=3,zt="icon3",point=20,r={p={{p6663=12,index=2}},lldj={{j1=20,index=1}},am={{exp=7000,index=3}}}},
                    {num=3,xj=4,zt="icon3",point=20,r={p={{p6663=12,index=2}},lldj={{j1=20,index=1}},am={{exp=8000,index=3}}}},
                    {num=5,xj=4,zt="icon3",point=40,r={p={{p6663=18,index=2}},lldj={{j1=40,index=1}},am={{exp=9000,index=3}}}},
                    {num=8,xj=5,zt="icon3",point=60,r={p={{p6663=22,index=2}},lldj={{j1=60,index=1}},am={{exp=10000,index=3}}}},
                    {num=10,xj=5,zt="icon3",point=40,r={p={{p6663=30,index=2}},lldj={{j1=40,index=1}},am={{exp=12000,index=3}}}},
                },
                lt4={
                    {num=1,xj=5,zt="icon4",point=100,r={p={{p6663=15,index=2},{p5955=5,index=3}},lldj={{j1=100,index=1}}}},
                    {num=2,xj=5,zt="icon4",point=100,r={p={{p6663=15,index=2},{p5953=5,index=3}},lldj={{j1=100,index=1}}}},
                    {num=3,xj=5,zt="icon4",point=100,r={p={{p6663=15,index=2},{p5953=5,index=3}},lldj={{j1=100,index=1}}}},
                    {num=4,xj=5,zt="icon4",point=100,r={p={{p6663=15,index=2},{p5953=5,index=3}},lldj={{j1=100,index=1}}}},
                    {num=6,xj=5,zt="icon4",point=100,r={p={{p6663=30,index=2},{p5861=10,index=3}},lldj={{j1=100,index=1}}}},
                    {num=8,xj=5,zt="icon4",point=100,r={p={{p6663=30,index=2},{p5861=10,index=3}},lldj={{j1=100,index=1}}}},
                    {num=10,xj=5,zt="icon4",point=100,r={p={{p6663=30,index=2},{p5861=10,index=3}},lldj={{j1=100,index=1}}}},
                },
            },
            [2]={
                lt1={
                    {num=1,xj=1,zt="icon1",point=5,r={p={{p6663=8,index=2}},r={{r2=500,index=3},{r1=200,index=4}},lldj={{j1=5,index=1}}}},
                    {num=3,xj=1,zt="icon1",point=10,r={p={{p6663=8,index=2}},r={{r2=500,index=3},{r1=200,index=4}},lldj={{j1=10,index=1}}}},
                    {num=5,xj=1,zt="icon1",point=15,r={p={{p6663=8,index=2}},r={{r2=500,index=3},{r1=200,index=4}},lldj={{j1=15,index=1}}}},
                    {num=10,xj=2,zt="icon1",point=20,r={p={{p6663=10,index=2}},r={{r2=600,index=3},{r1=300,index=4}},lldj={{j1=20,index=1}}}},
                    {num=15,xj=2,zt="icon1",point=25,r={p={{p6663=15,index=2}},r={{r2=700,index=3},{r1=350,index=4}},lldj={{j1=25,index=1}}}},
                    {num=20,xj=2,zt="icon1",point=30,r={p={{p6663=18,index=2}},r={{r2=800,index=3},{r1=400,index=4}},lldj={{j1=30,index=1}}}},
                    {num=25,xj=3,zt="icon1",point=35,r={p={{p6663=20,index=2}},r={{r2=900,index=3},{r1=500,index=4}},lldj={{j1=35,index=1}}}},
                    {num=30,xj=3,zt="icon1",point=40,r={p={{p6663=20,index=2}},r={{r2=1000,index=3},{r1=500,index=4}},lldj={{j1=40,index=1}}}},
                    {num=40,xj=3,zt="icon1",point=45,r={p={{p6663=22,index=2}},r={{r2=1100,index=3},{r1=500,index=4}},lldj={{j1=45,index=1}}}},
                    {num=50,xj=3,zt="icon1",point=50,r={p={{p6663=22,index=2}},r={{r2=1200,index=3},{r1=500,index=4}},lldj={{j1=50,index=1}}}},
                },
                lt2={
                    {num=1,xj=2,zt="icon2",point=5,r={p={{p6663=8,index=2}},r={{r2=500,index=3},{r1=200,index=4}},lldj={{j1=5,index=1}}}},
                    {num=2,xj=2,zt="icon2",point=10,r={p={{p6663=8,index=2}},r={{r2=500,index=3},{r1=200,index=4}},lldj={{j1=10,index=1}}}},
                    {num=3,xj=2,zt="icon2",point=15,r={p={{p6663=8,index=2}},r={{r2=500,index=3},{r1=200,index=4}},lldj={{j1=15,index=1}}}},
                    {num=5,xj=3,zt="icon2",point=20,r={p={{p6663=10,index=2}},r={{r2=600,index=3},{r1=300,index=4}},lldj={{j1=20,index=1}}}},
                    {num=8,xj=3,zt="icon2",point=25,r={p={{p6663=15,index=2}},r={{r2=700,index=3},{r1=350,index=4}},lldj={{j1=25,index=1}}}},
                    {num=10,xj=3,zt="icon2",point=30,r={p={{p6663=18,index=2}},r={{r2=800,index=3},{r1=400,index=4}},lldj={{j1=30,index=1}}}},
                    {num=15,xj=4,zt="icon2",point=35,r={p={{p6663=20,index=2}},r={{r2=900,index=3},{r1=500,index=4}},lldj={{j1=35,index=1}}}},
                    {num=20,xj=4,zt="icon2",point=40,r={p={{p6663=20,index=2}},r={{r2=1000,index=3},{r1=500,index=4}},lldj={{j1=40,index=1}}}},
                    {num=25,xj=4,zt="icon2",point=45,r={p={{p6663=22,index=2}},r={{r2=1100,index=3},{r1=500,index=4}},lldj={{j1=45,index=1}}}},
                    {num=30,xj=4,zt="icon2",point=50,r={p={{p6663=22,index=2}},r={{r2=1200,index=3},{r1=500,index=4}},lldj={{j1=50,index=1}}}},
                },
                lt3={
                    {num=1,xj=3,zt="icon3",point=20,r={p={{p6663=12,index=2}},r={{r4=100,index=3},{r5=100,index=4}},lldj={{j1=20,index=1}}}},
                    {num=2,xj=3,zt="icon3",point=20,r={p={{p6663=12,index=2}},r={{r4=110,index=3},{r5=110,index=4}},lldj={{j1=20,index=1}}}},
                    {num=3,xj=4,zt="icon3",point=20,r={p={{p6663=12,index=2}},r={{r4=120,index=3},{r5=120,index=4}},lldj={{j1=20,index=1}}}},
                    {num=5,xj=4,zt="icon3",point=40,r={p={{p6663=18,index=2}},r={{r4=130,index=3},{r5=130,index=4}},lldj={{j1=40,index=1}}}},
                    {num=8,xj=5,zt="icon3",point=60,r={p={{p6663=22,index=2}},r={{r4=140,index=3},{r5=140,index=4}},lldj={{j1=60,index=1}}}},
                    {num=10,xj=5,zt="icon3",point=40,r={p={{p6663=30,index=2}},r={{r4=150,index=3},{r5=150,index=4}},lldj={{j1=40,index=1}}}},
                },
                lt4={
                    {num=1,xj=5,zt="icon4",point=100,r={p={{p6663=15,index=2},{p5955=5,index=3}},lldj={{j1=100,index=1}}}},
                    {num=2,xj=5,zt="icon4",point=100,r={p={{p6663=15,index=2},{p5953=5,index=3}},lldj={{j1=100,index=1}}}},
                    {num=3,xj=5,zt="icon4",point=100,r={p={{p6663=15,index=2},{p5953=5,index=3}},lldj={{j1=100,index=1}}}},
                    {num=4,xj=5,zt="icon4",point=100,r={p={{p6663=15,index=2},{p5953=5,index=3}},lldj={{j1=100,index=1}}}},
                    {num=6,xj=5,zt="icon4",point=100,r={p={{p6663=30,index=2},{p5861=10,index=3}},lldj={{j1=100,index=1}}}},
                    {num=8,xj=5,zt="icon4",point=100,r={p={{p6663=30,index=2},{p5861=10,index=3}},lldj={{j1=100,index=1}}}},
                    {num=10,xj=5,zt="icon4",point=100,r={p={{p6663=30,index=2},{p5861=10,index=3}},lldj={{j1=100,index=1}}}},
                },
            },
            [3]={
                lt1={
                    {num=1,xj=1,zt="icon1",point=5,r={p={{p6663=8,index=2},{p5935=1,index=3}},lldj={{j1=5,index=1}}}},
                    {num=3,xj=1,zt="icon1",point=10,r={p={{p6663=8,index=2},{p5935=1,index=3}},lldj={{j1=10,index=1}}}},
                    {num=5,xj=1,zt="icon1",point=15,r={p={{p6663=8,index=2},{p5935=1,index=3}},lldj={{j1=15,index=1}}}},
                    {num=10,xj=2,zt="icon1",point=20,r={p={{p6663=10,index=2},{p5935=1,index=3},{p6065=2,index=4}},lldj={{j1=20,index=1}}}},
                    {num=15,xj=2,zt="icon1",point=25,r={p={{p6663=15,index=2},{p5935=1,index=3},{p6065=2,index=4}},lldj={{j1=25,index=1}}}},
                    {num=20,xj=2,zt="icon1",point=30,r={p={{p6663=18,index=2},{p5935=1,index=3},{p6065=2,index=4}},lldj={{j1=30,index=1}}}},
                    {num=25,xj=3,zt="icon1",point=35,r={p={{p6663=20,index=2},{p5954=1,index=3},{p6065=3,index=4}},lldj={{j1=35,index=1}}}},
                    {num=30,xj=3,zt="icon1",point=40,r={p={{p6663=20,index=2},{p5954=1,index=3},{p6065=4,index=4}},lldj={{j1=40,index=1}}}},
                    {num=40,xj=3,zt="icon1",point=45,r={p={{p6663=22,index=2},{p5954=1,index=3},{p6065=5,index=4}},lldj={{j1=45,index=1}}}},
                    {num=50,xj=3,zt="icon1",point=50,r={p={{p6663=22,index=2},{p5954=1,index=3},{p6065=5,index=4}},lldj={{j1=50,index=1}}}},
                },
                lt2={
                    {num=1,xj=2,zt="icon2",point=5,r={p={{p6663=8,index=2},{p5935=1,index=3}},lldj={{j1=5,index=1}}}},
                    {num=2,xj=2,zt="icon2",point=10,r={p={{p6663=8,index=2},{p5935=1,index=3}},lldj={{j1=10,index=1}}}},
                    {num=3,xj=2,zt="icon2",point=15,r={p={{p6663=8,index=2},{p5935=1,index=3}},lldj={{j1=15,index=1}}}},
                    {num=5,xj=3,zt="icon2",point=20,r={p={{p6663=10,index=2},{p5935=1,index=3},{p6065=2,index=4}},lldj={{j1=20,index=1}}}},
                    {num=8,xj=3,zt="icon2",point=25,r={p={{p6663=15,index=2},{p5935=1,index=3},{p6065=2,index=4}},lldj={{j1=25,index=1}}}},
                    {num=10,xj=3,zt="icon2",point=30,r={p={{p6663=18,index=2},{p5935=1,index=3},{p6065=2,index=4}},lldj={{j1=30,index=1}}}},
                    {num=15,xj=4,zt="icon2",point=35,r={p={{p6663=20,index=2},{p5954=1,index=3},{p6065=3,index=4}},lldj={{j1=35,index=1}}}},
                    {num=20,xj=4,zt="icon2",point=40,r={p={{p6663=20,index=2},{p5954=1,index=3},{p6065=4,index=4}},lldj={{j1=40,index=1}}}},
                    {num=25,xj=4,zt="icon2",point=45,r={p={{p6663=22,index=2},{p5954=1,index=3},{p6065=5,index=4}},lldj={{j1=45,index=1}}}},
                    {num=30,xj=4,zt="icon2",point=50,r={p={{p6663=22,index=2},{p5954=1,index=3},{p6065=5,index=4}},lldj={{j1=50,index=1}}}},
                },
                lt3={
                    {num=1,xj=3,zt="icon3",point=20,r={p={{p6663=12,index=2},{p5935=1,index=3},{p6065=2,index=4}},lldj={{j1=20,index=1}}}},
                    {num=2,xj=3,zt="icon3",point=20,r={p={{p6663=12,index=2},{p5935=1,index=3},{p6065=3,index=4}},lldj={{j1=20,index=1}}}},
                    {num=3,xj=4,zt="icon3",point=20,r={p={{p6663=12,index=2},{p5935=1,index=3},{p6065=4,index=4}},lldj={{j1=20,index=1}}}},
                    {num=5,xj=4,zt="icon3",point=40,r={p={{p6663=18,index=2},{p5954=1,index=3},{p6065=5,index=4}},lldj={{j1=40,index=1}}}},
                    {num=8,xj=5,zt="icon3",point=60,r={p={{p6663=22,index=2},{p5954=1,index=3},{p6065=5,index=4}},lldj={{j1=60,index=1}}}},
                    {num=10,xj=5,zt="icon3",point=40,r={p={{p6663=30,index=2},{p5954=2,index=3},{p6065=5,index=4}},lldj={{j1=40,index=1}}}},
                },
                lt4={
                    {num=1,xj=5,zt="icon4",point=100,r={p={{p6663=15,index=2},{p5955=5,index=3}},lldj={{j1=100,index=1}}}},
                    {num=2,xj=5,zt="icon4",point=100,r={p={{p6663=15,index=2},{p5953=5,index=3}},lldj={{j1=100,index=1}}}},
                    {num=3,xj=5,zt="icon4",point=100,r={p={{p6663=15,index=2},{p5953=5,index=3}},lldj={{j1=100,index=1}}}},
                    {num=4,xj=5,zt="icon4",point=100,r={p={{p6663=15,index=2},{p5953=5,index=3}},lldj={{j1=100,index=1}}}},
                    {num=6,xj=5,zt="icon4",point=100,r={p={{p6663=30,index=2},{p5861=10,index=3}},lldj={{j1=100,index=1}}}},
                    {num=8,xj=5,zt="icon4",point=100,r={p={{p6663=30,index=2},{p5861=10,index=3}},lldj={{j1=100,index=1}}}},
                    {num=10,xj=5,zt="icon4",point=100,r={p={{p6663=30,index=2},{p5861=10,index=3}},lldj={{j1=100,index=1}}}},
                },
            },
        },
        --进度奖励
        -- mb : 目标积分
        -- id : buff
        -- value : 加成值（百分比）
        -- zs : 是否展示首个道具
        -- r : 奖励
        jd={
            [1]={
                {mb=100,id="dmg",value=0.05,zs=0,r={p={{p6663=30,index=1},{p4604=1,index=2},{p6331=5,index=3}},lldj={{b1=1,index=4}}}},
                {mb=200,id="dmg",value=0.06,zs=0,r={p={{p6663=40,index=1},{p4606=1,index=2},{p8011=5,index=3},{p6331=10,index=4}},lldj={{b2=1,index=5}}}},
                {mb=350,id="dmg",value=0.07,zs=1,r={p={{p6663=55,index=2},{p4606=2,index=3},{p8011=5,index=4},{p6333=10,index=5}},lldj={{p1=1,index=1},{b3=1,index=6}}}},
                {mb=500,id="dmg",value=0.08,zs=1,r={p={{p6663=70,index=2},{p4607=1,index=3},{p8011=10,index=4},{p6333=15,index=5}},lldj={{p2=1,index=1},{b4=1,index=6}}}},
                {mb=750,id="dmg",value=0.09,zs=1,r={p={{p6663=100,index=2},{p4607=2,index=3},{p8011=10,index=4},{p6333=20,index=5}},lldj={{p3=1,index=1},{b5=1,index=6}}}},
                {mb=1000,id="dmg",value=0.1,zs=1,r={p={{p6759=1,index=1},{p6663=120,index=3},{p4608=1,index=4},{p8011=20,index=5},{p6333=30,index=6}},lldj={{p4=1,index=2},{b6=1,index=7}}}},
            },
            [2]={
                {mb=100,id="dmg_reduce",value=0.05,zs=0,r={p={{p6663=30,index=1},{p6331=5,index=3}},r={{r6=150,index=2}},lldj={{b7=1,index=4}}}},
                {mb=200,id="dmg_reduce",value=0.06,zs=0,r={p={{p6663=40,index=1},{p5955=5,index=2},{p8011=5,index=3},{p6331=5,index=5}},r={{r6=200,index=4}},lldj={{b8=1,index=6}}}},
                {mb=350,id="dmg_reduce",value=0.07,zs=1,r={p={{p6663=55,index=2},{p5953=10,index=3},{p8011=5,index=4},{p6333=10,index=6}},r={{r6=250,index=5}},lldj={{p1=1,index=1},{b9=1,index=7}}}},
                {mb=500,id="dmg_reduce",value=0.08,zs=1,r={p={{p6663=70,index=2},{p5861=10,index=3},{p8011=10,index=4},{p6333=10,index=6}},r={{r6=300,index=5}},lldj={{p2=1,index=1},{b10=1,index=7}}}},
                {mb=750,id="dmg_reduce",value=0.09,zs=1,r={p={{p6663=100,index=2},{p5861=15,index=3},{p8011=10,index=4},{p6333=15,index=6}},r={{r6=400,index=5}},lldj={{p3=1,index=1},{b11=1,index=7}}}},
                {mb=1000,id="dmg_reduce",value=0.1,zs=1,r={p={{p6760=1,index=1},{p6663=120,index=3},{p5861=20,index=4},{p8011=20,index=6}},r={{r6=500,index=5}},lldj={{p4=1,index=2},{b12=1,index=7}}}},
            },
            [3]={
                {mb=100,zs=0,r={p={{p6663=30,index=1},{p6066=50,index=2},{p6331=5,index=3}}}},
                {mb=200,zs=0,r={p={{p6663=40,index=1},{p8011=10,index=2},{p5955=10,index=3},{p6066=60,index=4},{p6331=5,index=5}}}},
                {mb=350,zs=1,r={p={{p6663=55,index=2},{p8011=10,index=3},{p5953=10,index=4},{p6066=70,index=5},{p6333=10,index=6}},lldj={{p1=1,index=1}}}},
                {mb=500,zs=1,r={p={{p6663=70,index=2},{p8011=20,index=3},{p5861=15,index=4},{p6066=80,index=5},{p6333=10,index=6}},lldj={{p2=1,index=1}}}},
                {mb=750,zs=1,r={p={{p6663=100,index=2},{p8011=20,index=3},{p5861=20,index=4},{p6066=90,index=5},{p6333=15,index=6}},lldj={{p3=1,index=1}}}},
                {mb=1000,zs=1,r={p={{p6663=120,index=2},{p8011=40,index=3},{p5861=25,index=4},{p6066=100,index=5},{p6333=20,index=6}},lldj={{p4=1,index=1}}}},
            },
        },
        --前端buff参数展示输出
        itemValueTb={
            b100={0,0},
            b200={0,0},
            b1={1,0.05},
            b2={2,0.06},
            b3={3,0.07},
            b4={4,0.08},
            b5={5,0.09},
            b6={6,0.1},
            b7={1,0.05},
            b8={2,0.06},
            b9={3,0.07},
            b10={4,0.08},
            b11={5,0.09},
            b12={6,0.1},
            p1={cn={8,7},gem={8,1}},
            p2={cn={11,10},gem={2,9}},
            p3={cn={14,13},gem={3,7}},
            p4={cn={17,16},gem={4,3}},
        },
        
        --竞技场排行榜奖励(51及51名后的玩家均为统一档奖励）
        -- mc : 名次
        -- r : 奖励
        pre={
            [1]={
                {mc={1,1},r={p={{p6663=1400,index=1},{p6756=1,index=2},{p419=5,index=3},{p6620=5,index=4},{p3302=30,index=5},{p19=500,index=6}}}},
                {mc={2,3},r={p={{p6663=1200,index=1},{p6756=1,index=2},{p419=3,index=3},{p6620=3,index=4},{p3302=20,index=5},{p19=500,index=6}}}},
                {mc={4,5},r={p={{p6663=1170,index=1},{p6756=1,index=2},{p419=2,index=3},{p6620=1,index=4},{p3302=18,index=5},{p19=500,index=6}}}},
                {mc={6,10},r={p={{p6663=980,index=1},{p419=1,index=2},{p3302=15,index=3},{p19=500,index=4}}}},
                {mc={11,20},r={p={{p6663=700,index=1},{p6480=1,index=2},{p19=500,index=3}}}},
                {mc={21,30},r={p={{p6663=560,index=1},{p418=3,index=2},{p19=450,index=3}}}},
                {mc={31,50},r={p={{p6663=420,index=1},{p418=1,index=2},{p19=400,index=3}}}},
                {mc={51,100},r={p={{p6663=336,index=1},{p19=300,index=2}}}},
                {mc={101,200},r={p={{p6663=280,index=1},{p19=250,index=2}}}},
                {mc={201,999999},r={p={{p6663=140,index=1},{p19=150,index=2}}}},
            },
            [2]={
                {mc={1,1},r={p={{p6663=1400,index=1},{p6757=1,index=2},{p419=5,index=3},{p6620=5,index=4},{p3302=30,index=5},{p19=500,index=6}}}},
                {mc={2,3},r={p={{p6663=1200,index=1},{p6757=1,index=2},{p419=3,index=3},{p6620=3,index=4},{p3302=20,index=5},{p19=500,index=6}}}},
                {mc={4,5},r={p={{p6663=1170,index=1},{p6757=1,index=2},{p419=2,index=3},{p6620=1,index=4},{p3302=18,index=5},{p19=500,index=6}}}},
                {mc={6,10},r={p={{p6663=980,index=1},{p419=1,index=2},{p3302=15,index=3},{p19=500,index=4}}}},
                {mc={11,20},r={p={{p6663=700,index=1},{p6480=1,index=2},{p19=500,index=3}}}},
                {mc={21,30},r={p={{p6663=560,index=1},{p418=3,index=2},{p19=450,index=3}}}},
                {mc={31,50},r={p={{p6663=420,index=1},{p418=1,index=2},{p19=400,index=3}}}},
                {mc={51,100},r={p={{p6663=336,index=1},{p19=300,index=2}}}},
                {mc={101,200},r={p={{p6663=280,index=1},{p19=250,index=2}}}},
                {mc={201,999999},r={p={{p6663=140,index=1},{p19=150,index=2}}}},
            },
            [3]={
                {mc={1,1},r={p={{p6663=1400,index=1},{p55=2,index=2},{p6620=5,index=3},{p8010=100,index=4},{p3302=30,index=5},{p19=500,index=6}}}},
                {mc={2,3},r={p={{p6663=1200,index=1},{p55=1,index=2},{p6620=3,index=3},{p8010=80,index=4},{p3302=20,index=5},{p19=500,index=6}}}},
                {mc={4,5},r={p={{p6663=1170,index=1},{p419=2,index=2},{p6620=1,index=3},{p8010=60,index=4},{p3302=18,index=5},{p19=500,index=6}}}},
                {mc={6,10},r={p={{p6663=980,index=1},{p419=1,index=2},{p8010=40,index=3},{p3302=15,index=4},{p19=500,index=5}}}},
                {mc={11,20},r={p={{p6663=700,index=1},{p6480=1,index=2},{p8010=30,index=3},{p19=500,index=4}}}},
                {mc={21,50},r={p={{p6663=560,index=1},{p418=3,index=2},{p8010=20,index=3},{p19=450,index=4}}}},
                {mc={51,100},r={p={{p6663=420,index=1},{p418=1,index=2},{p8010=10,index=3},{p19=400,index=4}}}},
                {mc={101,200},r={p={{p6663=336,index=1},{p19=300,index=2}}}},
                {mc={201,500},r={p={{p6663=280,index=1},{p19=250,index=2}}}},
                {mc={501,999999},r={p={{p6663=140,index=1},{p19=150,index=2}}}},
            },
        },
        --礼包(jf-任务积分到达num分,前端显示折扣数为后RMB/折扣前RMB）
        -- index : 
        -- chargeTypeCN : 国内购买方式（1=直购，2=消耗钻石）
        -- chargeCN : 国内档位
        -- chargeTypeGEM : 德国购买方式（1=直购，2=消耗钻石）
        -- chargeGEM : 德国档位
        -- max : 限购次数
        -- enum : 拥有折扣次数（0-不展示，1-展示；6号宝箱固定展示宝箱内首个道具）
        -- tj : 任务参数（折扣卷获取条件）
        -- value : 任务参数
        -- pool : 定制池
        -- poolG : 定制池（德国）
        th={
            [1]={
                {index=1,chargeTypeCN=1,chargeCN={8,7},chargeTypeGEM=1,chargeGEM={8,1},max=3,enum=1,tj="jf",value=350,pool={1,2},poolG={15,16}},
                {index=2,chargeTypeCN=1,chargeCN={11,10},chargeTypeGEM=1,chargeGEM={2,9},max=3,enum=1,tj="jf",value=500,pool={3,4,5},poolG={3,4,5}},
                {index=3,chargeTypeCN=1,chargeCN={14,13},chargeTypeGEM=1,chargeGEM={3,7},max=3,enum=1,tj="jf",value=750,pool={6,7,8},poolG={6,7,8}},
                {index=4,chargeTypeCN=1,chargeCN={17,16},chargeTypeGEM=1,chargeGEM={4,3},max=3,enum=1,tj="jf",value=1000,pool={9,10,11},poolG={9,10,11}},
                {index=5,chargeTypeCN=1,chargeCN={21},chargeTypeGEM=1,chargeGEM={6},max=2,enum=0,pool={12,13,14},poolG={12,13,14}},
            },
            [2]={
                {index=1,chargeTypeCN=1,chargeCN={8,7},chargeTypeGEM=1,chargeGEM={8,1},max=3,enum=1,tj="jf",value=350,pool={17,18},poolG={31,32}},
                {index=2,chargeTypeCN=1,chargeCN={11,10},chargeTypeGEM=1,chargeGEM={2,9},max=3,enum=1,tj="jf",value=500,pool={19,20,21},poolG={19,20,21}},
                {index=3,chargeTypeCN=1,chargeCN={14,13},chargeTypeGEM=1,chargeGEM={3,7},max=3,enum=1,tj="jf",value=750,pool={22,23,24},poolG={22,23,24}},
                {index=4,chargeTypeCN=1,chargeCN={17,16},chargeTypeGEM=1,chargeGEM={4,3},max=3,enum=1,tj="jf",value=1000,pool={25,26,27},poolG={25,26,27}},
                {index=5,chargeTypeCN=1,chargeCN={21},chargeTypeGEM=1,chargeGEM={6},max=2,enum=0,pool={28,29,30},poolG={28,29,30}},
            },
            [3]={
                {index=1,chargeTypeCN=1,chargeCN={8,7},chargeTypeGEM=1,chargeGEM={8,1},max=3,enum=1,tj="jf",value=350,pool={33,34},poolG={47,48}},
                {index=2,chargeTypeCN=1,chargeCN={11,10},chargeTypeGEM=1,chargeGEM={2,9},max=3,enum=1,tj="jf",value=500,pool={35,36,37},poolG={35,36,37}},
                {index=3,chargeTypeCN=1,chargeCN={14,13},chargeTypeGEM=1,chargeGEM={3,7},max=3,enum=1,tj="jf",value=750,pool={38,39,40},poolG={38,39,40}},
                {index=4,chargeTypeCN=1,chargeCN={17,16},chargeTypeGEM=1,chargeGEM={4,3},max=3,enum=1,tj="jf",value=1000,pool={41,42,43},poolG={41,42,43}},
                {index=5,chargeTypeCN=1,chargeCN={21},chargeTypeGEM=1,chargeGEM={6},max=2,enum=0,pool={44,45,46},poolG={44,45,46}},
            },
        },
        --礼包定制池
        -- num : 可选道具数量
        -- res : 是否可重复选择(0-否，1-是)
        -- prop : 选择内容
        pool1={
            [1]={num=1,res=0,prop={p={{p5955=10,index=1}},am={{exp=35000,index=2}}}},
            [2]={num=1,res=0,prop={p={{p20=5,index=1},{p19=20,index=2}}}},
            [3]={num=1,res=0,prop={p={{p4606=1,index=1},{p5955=25,index=2}},am={{exp=120000,index=3}}}},
            [4]={num=1,res=0,prop={p={{p3403=2,index=1},{p3408=2,index=2},{p3413=2,index=3},{p6362=2,index=4}}}},
            [5]={num=1,res=0,prop={p={{p20=25,index=1},{p19=100,index=2}}}},
            [6]={num=1,res=0,prop={p={{p4608=1,index=1},{p5953=50,index=2}},am={{exp=360000,index=3}}}},
            [7]={num=1,res=0,prop={p={{p3403=10,index=1},{p3408=10,index=2},{p3413=10,index=3},{p6362=10,index=4}}}},
            [8]={num=1,res=0,prop={p={{p20=100,index=1},{p3302=20,index=2},{p19=350,index=3}}}},
            [9]={num=1,res=0,prop={p={{p4608=3,index=1},{p5861=100,index=2}},am={{exp=1100000,index=3}}}},
            [10]={num=1,res=0,prop={p={{p3404=5,index=1},{p3409=5,index=2},{p3414=5,index=3},{p6363=5,index=4}}}},
            [11]={num=1,res=0,prop={p={{p20=250,index=1},{p3303=5,index=2},{p3302=50,index=3},{p19=900,index=4}}}},
            [12]={num=1,res=0,prop={p={{p4608=12,index=1},{p5861=400,index=2}},am={{exp=4000000,index=3}}}},
            [13]={num=1,res=0,prop={p={{p3405=5,index=1},{p3410=5,index=2},{p3415=5,index=3},{p6364=5,index=4}}}},
            [14]={num=1,res=0,prop={p={{p20=1000,index=1},{p3303=20,index=2},{p3302=200,index=3},{p19=3500,index=4}}}},
            [15]={num=1,res=0,prop={p={{p5955=25,index=1}},am={{exp=125000,index=2}}}},
            [16]={num=1,res=0,prop={p={{p20=10,index=1},{p19=40,index=2}}}},
            [17]={num=1,res=0,prop={r={{r4=1000,index=1},{r5=900,index=2},{r6=100,index=3}}}},
            [18]={num=1,res=0,prop={p={{p5955=5,index=1}},r={{r2=3000,index=2},{r1=6000,index=3}}}},
            [19]={num=1,res=0,prop={r={{r4=3000,index=1},{r5=2700,index=2},{r6=300,index=3}}}},
            [20]={num=1,res=0,prop={p={{p5955=15,index=1}},r={{r2=8000,index=2},{r1=16000,index=3}}}},
            [21]={num=1,res=0,prop={p={{p3403=2,index=1},{p3408=2,index=2},{p3413=2,index=3},{p6362=2,index=4}}}},
            [22]={num=1,res=0,prop={r={{r4=10000,index=1},{r5=9000,index=2},{r6=1000,index=3}}}},
            [23]={num=1,res=0,prop={p={{p5953=30,index=1}},r={{r2=25000,index=2},{r1=50000,index=3}}}},
            [24]={num=1,res=0,prop={p={{p3403=10,index=1},{p3408=10,index=2},{p3413=10,index=3},{p6362=10,index=4}}}},
            [25]={num=1,res=0,prop={r={{r4=25000,index=1},{r5=22500,index=2},{r6=2500,index=3}}}},
            [26]={num=1,res=0,prop={p={{p5861=50,index=1}},r={{r2=60000,index=2},{r1=120000,index=3}}}},
            [27]={num=1,res=0,prop={p={{p3404=5,index=1},{p3409=5,index=2},{p3414=5,index=3},{p6363=5,index=4}}}},
            [28]={num=1,res=0,prop={r={{r4=100000,index=1},{r5=90000,index=2},{r6=10000,index=3}}}},
            [29]={num=1,res=0,prop={p={{p5861=200,index=1}},r={{r2=250000,index=2},{r1=500000,index=3}}}},
            [30]={num=1,res=0,prop={p={{p3405=5,index=1},{p3410=5,index=2},{p3415=5,index=3},{p6364=5,index=4}}}},
            [31]={num=1,res=0,prop={r={{r4=2500,index=1},{r5=2250,index=2},{r6=250,index=3}}}},
            [32]={num=1,res=0,prop={p={{p5955=10,index=1}},r={{r2=5000,index=2},{r1=10000,index=3}}}},
            [33]={num=1,res=0,prop={p={{p5955=5,index=1}},r={{r2=3000,index=3},{r1=6000,index=4}},am={{exp=25000,index=2}}}},
            [34]={num=1,res=0,prop={r={{r4=1000,index=1},{r5=900,index=2},{r6=100,index=3}}}},
            [35]={num=1,res=0,prop={p={{p4606=1,index=1},{p5955=25,index=2}},am={{exp=120000,index=3}}}},
            [36]={num=1,res=0,prop={r={{r4=2000,index=1},{r5=1800,index=2},{r6=200,index=3},{r2=8000,index=4},{r1=16000,index=5}}}},
            [37]={num=1,res=0,prop={p={{p3403=2,index=1},{p3408=2,index=2},{p3413=2,index=3},{p6362=2,index=4}}}},
            [38]={num=1,res=0,prop={p={{p4608=1,index=1},{p5953=50,index=2}},am={{exp=360000,index=3}}}},
            [39]={num=1,res=0,prop={r={{r4=7500,index=1},{r5=6750,index=2},{r6=750,index=3},{r2=30000,index=4},{r1=60000,index=5}}}},
            [40]={num=1,res=0,prop={p={{p3403=10,index=1},{p3408=10,index=2},{p3413=10,index=3},{p6362=10,index=4}}}},
            [41]={num=1,res=0,prop={p={{p4608=2,index=1},{p5861=60,index=2}},am={{exp=700000,index=3}}}},
            [42]={num=1,res=0,prop={r={{r4=20000,index=1},{r5=18000,index=2},{r6=2000,index=3},{r2=75000,index=4},{r1=150000,index=5}}}},
            [43]={num=1,res=0,prop={p={{p3404=5,index=1},{p3409=5,index=2},{p3414=5,index=3},{p6363=5,index=4}}}},
            [44]={num=1,res=0,prop={p={{p4608=8,index=1},{p5861=300,index=2}},am={{exp=3000000,index=3}}}},
            [45]={num=1,res=0,prop={r={{r4=80000,index=1},{r5=72000,index=2},{r6=8000,index=3},{r2=300000,index=4},{r1=600000,index=5}}}},
            [46]={num=1,res=0,prop={p={{p3405=5,index=1},{p3410=5,index=2},{p3415=5,index=3},{p6364=5,index=4}}}},
            [47]={num=1,res=0,prop={p={{p5955=10,index=1}},r={{r2=5000,index=3},{r1=10000,index=4}},am={{exp=50000,index=2}}}},
            [48]={num=1,res=0,prop={r={{r4=2500,index=1},{r5=2250,index=2},{r6=250,index=3}}}},
        },
        --兑换商店商品
        -- id : 
        -- type : 消耗类型（1-历练币，2-金币）
        -- dj : 消耗道具
        -- db : 价格
        -- max : 限购次数
        -- rank : 限购条件（积分排行榜名次在rank以内含rank，若没有排名限制，则填0）
        -- warTech : 解锁兑换需要天梯科技对应科技id（不填表示初始就存在，与天梯科技无关）
        -- r : 奖励
        sp={
            {id=1,type=1,dj="p6663",db=999,max=3,rank=50,r={p={{p6618=1,index=1}}}},
            {id=2,type=1,dj="p6663",db=350,max=5,rank=100,r={p={{p230=1,index=1}}}},
            {id=3,type=1,dj="p6663",db=99,max=1,rank=200,r={p={{p6762=1,index=1}}}},
            {id=4,type=1,dj="p6663",db=99,max=1,rank=200,r={p={{p6763=1,index=1}}}},
            {id=5,type=1,dj="p6663",db=120,max=20,rank=200,r={p={{p4917=1,index=1}}}},
            {id=6,type=1,dj="p6663",db=400,max=10,rank=200,r={p={{p4002=5,index=1}}}},
            {id=7,type=1,dj="p6663",db=300,max=10,rank=200,r={p={{p4202=5,index=1}}}},
            {id=8,type=1,dj="p6663",db=200,max=10,rank=200,r={uniadj={{p2=10,index=1}}}},
            {id=9,type=1,dj="p6663",db=140,max=10,rank=200,warTech="t2002",r={p={{p8010=5,index=1}}}},
            {id=10,type=1,dj="p6663",db=60,max=40,rank=200,warTech="t2002",r={p={{p8011=10,index=1}}}},
            {id=11,type=1,dj="p6663",db=500,max=1,rank=0,r={p={{p4525=1,index=1}}}},
            {id=12,type=1,dj="p6663",db=500,max=1,rank=0,r={p={{p4526=1,index=1}}}},
            {id=13,type=1,dj="p6663",db=500,max=1,rank=0,r={p={{p4527=1,index=1}}}},
            {id=14,type=1,dj="p6663",db=500,max=1,rank=0,r={p={{p4528=1,index=1}}}},
            {id=15,type=1,dj="p6663",db=500,max=1,rank=0,r={p={{p4529=1,index=1}}}},
            {id=16,type=1,dj="p6663",db=500,max=1,rank=0,r={p={{p4530=1,index=1}}}},
            {id=17,type=1,dj="p6663",db=5,max=500,rank=0,r={r={{r6=10,index=1}}}},
            {id=18,type=1,dj="p6663",db=3,max=500,rank=0,r={r={{r5=45,index=1}}}},
            {id=19,type=1,dj="p6663",db=3,max=500,rank=0,r={r={{r4=50,index=1}}}},
            {id=20,type=1,dj="p6663",db=1,max=999,rank=0,r={r={{r2=60,index=1}}}},
            {id=21,type=1,dj="p6663",db=1,max=999,rank=0,r={r={{r1=120,index=1}}}},
            {id=22,type=1,dj="p6663",db=1,max=999,rank=0,r={am={{exp=300,index=1}}}},
        },
    },
    [2]={
        --备注
        --主题持续时间，活动开启时开始计算；主题任务持续时间、竞技场主题持续时间、竞技排行榜周期持续时间由该字段控制
        --主题持续时间到期后，活动主题刷新切换至一下主题，由生效系统切换时间字段控制切换至，最后一个主题持续至活动结束；主题刷新后，任务组及进度奖励更换，竞技场生效系统更换，竞技排行榜结算，挑战次数重置
        --积分找回持续时间，改字段只控制允许积分找回的时间段，不涉及奖励找回
        
        --活动类型
        _activeCfg=true,
        
        --活动排序id
        sortId=233,
        
        --活动类型
        type=1,
        
        --活动预告时间
        yg=86400,
        
        --活动开启天数
        kf=8,
        
        --是否可选择主题（1可选，0不可选）
        kx=1,
        
        --玩家参与等级限制
        lv=65,
        
        --积分排行榜积分限制（上榜门槛）
        Jk=1000,
        
        --竞技排行榜积分限制（上榜门槛）
        mk=1000,
        
        --兑换商店开启时间点（从活动开始时计算；商店开启时间点前，玩家仅可预览商店）
        skq=172800,
        
        --兑换商店兑换时间（秒，从兑换商店开启时计算；期间内玩家可自有兑换商品）
        dh=518400,
        
        --初始挑战次数
        tz=10,
        
        --每恢复一次挑战次数所需时间（秒）
        hf=7200,
        
        --购买挑战次数上限
        gm=-1,
        
        --单次购买挑战次数
        atz=5,
        
        --购买挑战次数价格
        mtz={100,300,500,800,1100,1500},
        
        --换一批CD时间（单位：秒）
        hyp=5,
        
        --带兵基数
        dbl=1000,
        
        --兑兵比例（1：x）填入值为x
        exchange=200,
        
        --可上阵最低等级战舰
        troopLevel=5.5,
        
        --单次匹配对手数量
        pp=5,
        
        --初始积分
        initScore=1000,
        
        --奖励预览
        -- zt : 主题
        -- r : 奖励
        yl={
            {zt={1},r={p={{p6812=0,index=1},{p6814=0,index=2},{p419=0,index=3},{p6620=0,index=4},{p5861=0,index=5},{p6663=0,index=6},{p4879=0,index=7},{p4853=0,index=8},{p4854=0,index=9},{p5194=0,index=10}}}},
            {zt={2},r={p={{p6813=0,index=1},{p6815=0,index=2},{p419=0,index=3},{p6620=0,index=4},{p5861=0,index=5},{p6663=0,index=6},{p5273=0,index=7},{p5293=0,index=8},{p5294=0,index=9},{p5295=0,index=10}}}},
            {zt={3},r={p={{p55=0,index=1},{p6620=0,index=2},{p5861=0,index=3},{p6663=0,index=4},{p6065=0,index=5}}}},
        },
        --本期生效系统（1=海兵方阵，2=异星科技，3=异星武器+宝石，4=异星战略）
        -- id : 生效系统
        -- r : 选择奖励
        ti={
            {id={3},r={aw={{exp=60000,index=1}}}},
            {id={4},r={p={{p5293=40,index=1}}}},
            {id={3,4},r={p={{p20=20,index=1}}}},
        },
        --任务排序（仅前端数据统计使用）
        rwg={
            [1]={"lt1","lt2","lt3","lt4"},
            [2]={"lt1","lt2","lt3","lt4"},
            [3]={"lt1","lt2","lt3","lt4"},
        },
        
        --历练任务（lt1=在本主题下挑战x次；lt2=在本主题下累计胜利x次；lt3=在本主题下连续胜利x次；lt4=在本主题下购买x次任意特惠礼包）
        -- num : 参数1
        -- value2 : 参数2（特殊任务会包含2个参数)
        -- xj : 推荐星级
        -- zt : 主题图（icon1-竞技场任务主题图，icon2-坦克兵种任务主题图，icon3-通用任务主题图，icon4-付费任务主题图）
        -- point : 积分
        -- r : 奖励
        rw={
            [1]={
                lt1={
                    {num=1,xj=1,zt="icon1",point=5,r={p={{p6663=8,index=2}},lldj={{j1=5,index=1}},aw={{exp=1500,index=3}}}},
                    {num=3,xj=1,zt="icon1",point=10,r={p={{p6663=8,index=2}},lldj={{j1=10,index=1}},aw={{exp=1500,index=3}}}},
                    {num=5,xj=1,zt="icon1",point=15,r={p={{p6663=8,index=2}},lldj={{j1=15,index=1}},aw={{exp=1500,index=3}}}},
                    {num=10,xj=2,zt="icon1",point=20,r={p={{p6663=10,index=2}},lldj={{j1=20,index=1}},aw={{exp=2000,index=3}}}},
                    {num=15,xj=2,zt="icon1",point=25,r={p={{p6663=15,index=2}},lldj={{j1=25,index=1}},aw={{exp=2000,index=3}}}},
                    {num=20,xj=2,zt="icon1",point=30,r={p={{p6663=18,index=2}},lldj={{j1=30,index=1}},aw={{exp=2500,index=3}}}},
                    {num=25,xj=3,zt="icon1",point=35,r={p={{p6663=20,index=2}},lldj={{j1=35,index=1}},aw={{exp=3000,index=3}}}},
                    {num=30,xj=3,zt="icon1",point=40,r={p={{p6663=20,index=2}},lldj={{j1=40,index=1}},aw={{exp=3000,index=3}}}},
                    {num=40,xj=3,zt="icon1",point=45,r={p={{p6663=22,index=2}},lldj={{j1=45,index=1}},aw={{exp=3000,index=3}}}},
                    {num=50,xj=3,zt="icon1",point=50,r={p={{p6663=22,index=2}},lldj={{j1=50,index=1}},aw={{exp=3000,index=3}}}},
                },
                lt2={
                    {num=1,xj=2,zt="icon2",point=5,r={p={{p6663=8,index=2},{p4853=3,index=3}},lldj={{j1=5,index=1}}}},
                    {num=2,xj=2,zt="icon2",point=10,r={p={{p6663=8,index=2},{p4853=3,index=3}},lldj={{j1=10,index=1}}}},
                    {num=3,xj=2,zt="icon2",point=15,r={p={{p6663=8,index=2},{p4853=3,index=3}},lldj={{j1=15,index=1}}}},
                    {num=5,xj=3,zt="icon2",point=20,r={p={{p6663=10,index=2},{p4853=4,index=3}},lldj={{j1=20,index=1}}}},
                    {num=8,xj=3,zt="icon2",point=25,r={p={{p6663=15,index=2},{p4853=5,index=3}},lldj={{j1=25,index=1}}}},
                    {num=10,xj=3,zt="icon2",point=30,r={p={{p6663=18,index=2},{p4853=6,index=3}},lldj={{j1=30,index=1}}}},
                    {num=15,xj=4,zt="icon2",point=35,r={p={{p6663=20,index=2},{p4853=7,index=3}},lldj={{j1=35,index=1}}}},
                    {num=20,xj=4,zt="icon2",point=40,r={p={{p6663=20,index=2},{p4853=8,index=3}},lldj={{j1=40,index=1}}}},
                    {num=25,xj=4,zt="icon2",point=45,r={p={{p6663=22,index=2},{p4853=9,index=3}},lldj={{j1=45,index=1}}}},
                    {num=30,xj=4,zt="icon2",point=50,r={p={{p6663=22,index=2},{p4853=9,index=3}},lldj={{j1=50,index=1}}}},
                },
                lt3={
                    {num=1,xj=3,zt="icon3",point=20,r={p={{p6663=12,index=2},{p4045=30,index=3}},lldj={{j1=20,index=1}}}},
                    {num=2,xj=3,zt="icon3",point=20,r={p={{p6663=12,index=2},{p4045=30,index=3}},lldj={{j1=20,index=1}}}},
                    {num=3,xj=4,zt="icon3",point=20,r={p={{p6663=12,index=2},{p4045=30,index=3}},lldj={{j1=20,index=1}}}},
                    {num=5,xj=4,zt="icon3",point=40,r={p={{p6663=18,index=2},{p4045=40,index=3}},lldj={{j1=40,index=1}}}},
                    {num=8,xj=5,zt="icon3",point=60,r={p={{p6663=22,index=2},{p4045=40,index=3}},lldj={{j1=60,index=1}}}},
                    {num=10,xj=5,zt="icon3",point=40,r={p={{p6663=30,index=2},{p4045=40,index=3}},lldj={{j1=40,index=1}}}},
                },
                lt4={
                    {num=1,xj=5,zt="icon4",point=100,r={p={{p6663=15,index=2},{p5955=5,index=3}},lldj={{j1=100,index=1}}}},
                    {num=2,xj=5,zt="icon4",point=100,r={p={{p6663=15,index=2},{p5953=5,index=3}},lldj={{j1=100,index=1}}}},
                    {num=3,xj=5,zt="icon4",point=100,r={p={{p6663=15,index=2},{p5953=5,index=3}},lldj={{j1=100,index=1}}}},
                    {num=4,xj=5,zt="icon4",point=100,r={p={{p6663=15,index=2},{p5953=5,index=3}},lldj={{j1=100,index=1}}}},
                    {num=6,xj=5,zt="icon4",point=100,r={p={{p6663=30,index=2},{p5861=10,index=3}},lldj={{j1=100,index=1}}}},
                    {num=8,xj=5,zt="icon4",point=100,r={p={{p6663=30,index=2},{p5861=10,index=3}},lldj={{j1=100,index=1}}}},
                    {num=10,xj=5,zt="icon4",point=100,r={p={{p6663=30,index=2},{p5861=10,index=3}},lldj={{j1=100,index=1}}}},
                },
            },
            [2]={
                lt1={
                    {num=1,xj=1,zt="icon1",point=5,r={p={{p6663=8,index=2},{p5293=3,index=3}},lldj={{j1=5,index=1}}}},
                    {num=3,xj=1,zt="icon1",point=10,r={p={{p6663=8,index=2},{p5293=3,index=3}},lldj={{j1=10,index=1}}}},
                    {num=5,xj=1,zt="icon1",point=15,r={p={{p6663=8,index=2},{p5293=3,index=3}},lldj={{j1=15,index=1}}}},
                    {num=10,xj=2,zt="icon1",point=20,r={p={{p6663=10,index=2},{p5293=4,index=3}},lldj={{j1=20,index=1}}}},
                    {num=15,xj=2,zt="icon1",point=25,r={p={{p6663=15,index=2},{p5293=5,index=3}},lldj={{j1=25,index=1}}}},
                    {num=20,xj=2,zt="icon1",point=30,r={p={{p6663=18,index=2},{p5293=6,index=3}},lldj={{j1=30,index=1}}}},
                    {num=25,xj=3,zt="icon1",point=35,r={p={{p6663=20,index=2},{p5293=7,index=3}},lldj={{j1=35,index=1}}}},
                    {num=30,xj=3,zt="icon1",point=40,r={p={{p6663=20,index=2},{p5293=8,index=3}},lldj={{j1=40,index=1}}}},
                    {num=40,xj=3,zt="icon1",point=45,r={p={{p6663=22,index=2},{p5293=9,index=3}},lldj={{j1=45,index=1}}}},
                    {num=50,xj=3,zt="icon1",point=50,r={p={{p6663=22,index=2},{p5293=10,index=3}},lldj={{j1=50,index=1}}}},
                },
                lt2={
                    {num=1,xj=2,zt="icon2",point=5,r={p={{p6663=8,index=2},{p5294=2,index=3}},lldj={{j1=5,index=1}}}},
                    {num=2,xj=2,zt="icon2",point=10,r={p={{p6663=8,index=2},{p5294=2,index=3}},lldj={{j1=10,index=1}}}},
                    {num=3,xj=2,zt="icon2",point=15,r={p={{p6663=8,index=2},{p5294=2,index=3}},lldj={{j1=15,index=1}}}},
                    {num=5,xj=3,zt="icon2",point=20,r={p={{p6663=10,index=2},{p5294=3,index=3}},lldj={{j1=20,index=1}}}},
                    {num=8,xj=3,zt="icon2",point=25,r={p={{p6663=15,index=2},{p5294=3,index=3}},lldj={{j1=25,index=1}}}},
                    {num=10,xj=3,zt="icon2",point=30,r={p={{p6663=18,index=2},{p5294=3,index=3}},lldj={{j1=30,index=1}}}},
                    {num=15,xj=4,zt="icon2",point=35,r={p={{p6663=20,index=2},{p5294=4,index=3}},lldj={{j1=35,index=1}}}},
                    {num=20,xj=4,zt="icon2",point=40,r={p={{p6663=20,index=2},{p5294=4,index=3}},lldj={{j1=40,index=1}}}},
                    {num=25,xj=4,zt="icon2",point=45,r={p={{p6663=22,index=2},{p5294=4,index=3}},lldj={{j1=45,index=1}}}},
                    {num=30,xj=4,zt="icon2",point=50,r={p={{p6663=22,index=2},{p5294=5,index=3}},lldj={{j1=50,index=1}}}},
                },
                lt3={
                    {num=1,xj=3,zt="icon3",point=20,r={p={{p6663=12,index=2},{p5295=1,index=3}},lldj={{j1=20,index=1}}}},
                    {num=2,xj=3,zt="icon3",point=20,r={p={{p6663=12,index=2},{p5295=1,index=3}},lldj={{j1=20,index=1}}}},
                    {num=3,xj=4,zt="icon3",point=20,r={p={{p6663=12,index=2},{p5295=1,index=3}},lldj={{j1=20,index=1}}}},
                    {num=5,xj=4,zt="icon3",point=40,r={p={{p6663=18,index=2},{p5295=1,index=3}},lldj={{j1=40,index=1}}}},
                    {num=8,xj=5,zt="icon3",point=60,r={p={{p6663=22,index=2},{p5295=1,index=3}},lldj={{j1=60,index=1}}}},
                    {num=10,xj=5,zt="icon3",point=40,r={p={{p6663=30,index=2},{p5295=2,index=3}},lldj={{j1=40,index=1}}}},
                },
                lt4={
                    {num=1,xj=5,zt="icon4",point=100,r={p={{p6663=15,index=2},{p5955=5,index=3}},lldj={{j1=100,index=1}}}},
                    {num=2,xj=5,zt="icon4",point=100,r={p={{p6663=15,index=2},{p5953=5,index=3}},lldj={{j1=100,index=1}}}},
                    {num=3,xj=5,zt="icon4",point=100,r={p={{p6663=15,index=2},{p5953=5,index=3}},lldj={{j1=100,index=1}}}},
                    {num=4,xj=5,zt="icon4",point=100,r={p={{p6663=15,index=2},{p5953=5,index=3}},lldj={{j1=100,index=1}}}},
                    {num=6,xj=5,zt="icon4",point=100,r={p={{p6663=30,index=2},{p5861=10,index=3}},lldj={{j1=100,index=1}}}},
                    {num=8,xj=5,zt="icon4",point=100,r={p={{p6663=30,index=2},{p5861=10,index=3}},lldj={{j1=100,index=1}}}},
                    {num=10,xj=5,zt="icon4",point=100,r={p={{p6663=30,index=2},{p5861=10,index=3}},lldj={{j1=100,index=1}}}},
                },
            },
            [3]={
                lt1={
                    {num=1,xj=1,zt="icon1",point=5,r={p={{p6663=8,index=2},{p5935=1,index=3}},lldj={{j1=5,index=1}}}},
                    {num=3,xj=1,zt="icon1",point=10,r={p={{p6663=8,index=2},{p5935=1,index=3}},lldj={{j1=10,index=1}}}},
                    {num=5,xj=1,zt="icon1",point=15,r={p={{p6663=8,index=2},{p5935=1,index=3}},lldj={{j1=15,index=1}}}},
                    {num=10,xj=2,zt="icon1",point=20,r={p={{p6663=10,index=2},{p5935=1,index=3},{p6065=2,index=4}},lldj={{j1=20,index=1}}}},
                    {num=15,xj=2,zt="icon1",point=25,r={p={{p6663=15,index=2},{p5935=1,index=3},{p6065=2,index=4}},lldj={{j1=25,index=1}}}},
                    {num=20,xj=2,zt="icon1",point=30,r={p={{p6663=18,index=2},{p5935=1,index=3},{p6065=2,index=4}},lldj={{j1=30,index=1}}}},
                    {num=25,xj=3,zt="icon1",point=35,r={p={{p6663=20,index=2},{p5954=1,index=3},{p6065=3,index=4}},lldj={{j1=35,index=1}}}},
                    {num=30,xj=3,zt="icon1",point=40,r={p={{p6663=20,index=2},{p5954=1,index=3},{p6065=4,index=4}},lldj={{j1=40,index=1}}}},
                    {num=40,xj=3,zt="icon1",point=45,r={p={{p6663=22,index=2},{p5954=1,index=3},{p6065=5,index=4}},lldj={{j1=45,index=1}}}},
                    {num=50,xj=3,zt="icon1",point=50,r={p={{p6663=22,index=2},{p5954=1,index=3},{p6065=5,index=4}},lldj={{j1=50,index=1}}}},
                },
                lt2={
                    {num=1,xj=2,zt="icon2",point=5,r={p={{p6663=8,index=2},{p5935=1,index=3}},lldj={{j1=5,index=1}}}},
                    {num=2,xj=2,zt="icon2",point=10,r={p={{p6663=8,index=2},{p5935=1,index=3}},lldj={{j1=10,index=1}}}},
                    {num=3,xj=2,zt="icon2",point=15,r={p={{p6663=8,index=2},{p5935=1,index=3}},lldj={{j1=15,index=1}}}},
                    {num=5,xj=3,zt="icon2",point=20,r={p={{p6663=10,index=2},{p5935=1,index=3},{p6065=2,index=4}},lldj={{j1=20,index=1}}}},
                    {num=8,xj=3,zt="icon2",point=25,r={p={{p6663=15,index=2},{p5935=1,index=3},{p6065=2,index=4}},lldj={{j1=25,index=1}}}},
                    {num=10,xj=3,zt="icon2",point=30,r={p={{p6663=18,index=2},{p5935=1,index=3},{p6065=2,index=4}},lldj={{j1=30,index=1}}}},
                    {num=15,xj=4,zt="icon2",point=35,r={p={{p6663=20,index=2},{p5954=1,index=3},{p6065=3,index=4}},lldj={{j1=35,index=1}}}},
                    {num=20,xj=4,zt="icon2",point=40,r={p={{p6663=20,index=2},{p5954=1,index=3},{p6065=4,index=4}},lldj={{j1=40,index=1}}}},
                    {num=25,xj=4,zt="icon2",point=45,r={p={{p6663=22,index=2},{p5954=1,index=3},{p6065=5,index=4}},lldj={{j1=45,index=1}}}},
                    {num=30,xj=4,zt="icon2",point=50,r={p={{p6663=22,index=2},{p5954=1,index=3},{p6065=5,index=4}},lldj={{j1=50,index=1}}}},
                },
                lt3={
                    {num=1,xj=3,zt="icon3",point=20,r={p={{p6663=12,index=2},{p5935=1,index=3},{p6065=2,index=4}},lldj={{j1=20,index=1}}}},
                    {num=2,xj=3,zt="icon3",point=20,r={p={{p6663=12,index=2},{p5935=1,index=3},{p6065=3,index=4}},lldj={{j1=20,index=1}}}},
                    {num=3,xj=4,zt="icon3",point=20,r={p={{p6663=12,index=2},{p5935=1,index=3},{p6065=4,index=4}},lldj={{j1=20,index=1}}}},
                    {num=5,xj=4,zt="icon3",point=40,r={p={{p6663=18,index=2},{p5954=1,index=3},{p6065=5,index=4}},lldj={{j1=40,index=1}}}},
                    {num=8,xj=5,zt="icon3",point=60,r={p={{p6663=22,index=2},{p5954=1,index=3},{p6065=5,index=4}},lldj={{j1=60,index=1}}}},
                    {num=10,xj=5,zt="icon3",point=40,r={p={{p6663=30,index=2},{p5954=2,index=3},{p6065=5,index=4}},lldj={{j1=40,index=1}}}},
                },
                lt4={
                    {num=1,xj=5,zt="icon4",point=100,r={p={{p6663=15,index=2},{p5955=5,index=3}},lldj={{j1=100,index=1}}}},
                    {num=2,xj=5,zt="icon4",point=100,r={p={{p6663=15,index=2},{p5953=5,index=3}},lldj={{j1=100,index=1}}}},
                    {num=3,xj=5,zt="icon4",point=100,r={p={{p6663=15,index=2},{p5953=5,index=3}},lldj={{j1=100,index=1}}}},
                    {num=4,xj=5,zt="icon4",point=100,r={p={{p6663=15,index=2},{p5953=5,index=3}},lldj={{j1=100,index=1}}}},
                    {num=6,xj=5,zt="icon4",point=100,r={p={{p6663=30,index=2},{p5861=10,index=3}},lldj={{j1=100,index=1}}}},
                    {num=8,xj=5,zt="icon4",point=100,r={p={{p6663=30,index=2},{p5861=10,index=3}},lldj={{j1=100,index=1}}}},
                    {num=10,xj=5,zt="icon4",point=100,r={p={{p6663=30,index=2},{p5861=10,index=3}},lldj={{j1=100,index=1}}}},
                },
            },
        },
        --进度奖励
        -- mb : 目标积分
        -- id : buff
        -- value : 加成值（百分比）
        -- zs : 是否展示首个道具
        -- r : 奖励
        jd={
            [1]={
                {mb=100,id="dmg",value=0.05,zs=0,r={p={{p6663=30,index=1},{p5194=6,index=2},{p6331=5,index=3}},lldj={{b1=1,index=4}}}},
                {mb=200,id="dmg",value=0.06,zs=0,r={p={{p6663=40,index=1},{p5194=8,index=2},{p8011=5,index=3},{p6331=10,index=4}},lldj={{b2=1,index=5}}}},
                {mb=350,id="dmg",value=0.07,zs=1,r={p={{p6663=55,index=2},{p5194=10,index=3},{p8011=5,index=4},{p6333=10,index=5}},lldj={{p1=1,index=1},{b3=1,index=6}}}},
                {mb=500,id="dmg",value=0.08,zs=1,r={p={{p6663=70,index=2},{p5194=12,index=3},{p8011=10,index=4},{p6333=15,index=5}},lldj={{p2=1,index=1},{b4=1,index=6}}}},
                {mb=750,id="dmg",value=0.09,zs=1,r={p={{p6663=100,index=2},{p4879=1,index=3},{p8011=10,index=4},{p6333=20,index=5}},lldj={{p3=1,index=1},{b5=1,index=6}}}},
                {mb=1000,id="dmg",value=0.1,zs=1,r={p={{p6814=1,index=1},{p6663=120,index=3},{p4879=1,index=4},{p8011=20,index=5},{p6333=30,index=6}},lldj={{p4=1,index=2},{b6=1,index=7}}}},
            },
            [2]={
                {mb=100,id="dmg_reduce",value=0.05,zs=0,r={p={{p6663=30,index=1},{p6327=40,index=2},{p6331=5,index=3}},lldj={{b7=1,index=4}}}},
                {mb=200,id="dmg_reduce",value=0.06,zs=0,r={p={{p6663=40,index=1},{p5955=5,index=2},{p6327=45,index=3},{p8011=5,index=4},{p6331=5,index=5}},lldj={{b8=1,index=6}}}},
                {mb=350,id="dmg_reduce",value=0.07,zs=1,r={p={{p6663=55,index=2},{p5953=10,index=3},{p5839=30,index=4},{p8011=5,index=5},{p6333=10,index=6}},lldj={{p1=1,index=1},{b9=1,index=7}}}},
                {mb=500,id="dmg_reduce",value=0.08,zs=1,r={p={{p6663=70,index=2},{p5861=10,index=3},{p5839=45,index=4},{p8011=10,index=5},{p6333=10,index=6}},lldj={{p2=1,index=1},{b10=1,index=7}}}},
                {mb=750,id="dmg_reduce",value=0.09,zs=1,r={p={{p6663=100,index=2},{p5861=15,index=3},{p5273=2,index=4},{p8011=10,index=5},{p6333=15,index=6}},lldj={{p3=1,index=1},{b11=1,index=7}}}},
                {mb=1000,id="dmg_reduce",value=0.1,zs=1,r={p={{p6815=1,index=1},{p6663=120,index=3},{p5861=20,index=4},{p5273=3,index=5},{p8011=20,index=6}},lldj={{p4=1,index=2},{b12=1,index=7}}}},
            },
            [3]={
                {mb=100,zs=0,r={p={{p6663=30,index=1},{p6066=50,index=2},{p6331=5,index=3}}}},
                {mb=200,zs=0,r={p={{p6663=40,index=1},{p5955=10,index=2},{p8011=10,index=3},{p6066=60,index=4},{p6331=5,index=5}}}},
                {mb=350,zs=1,r={p={{p6663=55,index=2},{p5953=10,index=3},{p8011=10,index=4},{p6066=70,index=5},{p6333=10,index=6}},lldj={{p1=1,index=1}}}},
                {mb=500,zs=1,r={p={{p6663=70,index=2},{p5861=15,index=3},{p8011=20,index=4},{p6066=80,index=5},{p6333=10,index=6}},lldj={{p2=1,index=1}}}},
                {mb=750,zs=1,r={p={{p6663=100,index=2},{p5861=20,index=3},{p8011=20,index=4},{p6066=90,index=5},{p6333=15,index=6}},lldj={{p3=1,index=1}}}},
                {mb=1000,zs=1,r={p={{p6663=120,index=2},{p5861=25,index=3},{p8011=40,index=4},{p6066=100,index=5},{p6333=20,index=6}},lldj={{p4=1,index=1}}}},
            },
        },
        --前端buff参数展示输出
        itemValueTb={
            b100={0,0},
            b200={0,0},
            b1={1,0.05},
            b2={2,0.06},
            b3={3,0.07},
            b4={4,0.08},
            b5={5,0.09},
            b6={6,0.1},
            b7={1,0.05},
            b8={2,0.06},
            b9={3,0.07},
            b10={4,0.08},
            b11={5,0.09},
            b12={6,0.1},
            p1={cn={8,7},gem={8,1}},
            p2={cn={11,10},gem={2,9}},
            p3={cn={14,13},gem={3,7}},
            p4={cn={17,16},gem={4,3}},
        },
        
        --竞技场排行榜奖励(51及51名后的玩家均为统一档奖励）
        -- mc : 名次
        -- r : 奖励
        pre={
            [1]={
                {mc={1,1},r={p={{p6663=1400,index=1},{p6812=1,index=2},{p419=5,index=3},{p6620=5,index=4},{p6411=500,index=5}},aw={{exp=400000,index=6}}}},
                {mc={2,3},r={p={{p6663=1200,index=1},{p6812=1,index=2},{p419=3,index=3},{p6620=3,index=4},{p6411=400,index=5}},aw={{exp=300000,index=6}}}},
                {mc={4,5},r={p={{p6663=1170,index=1},{p6812=1,index=2},{p419=2,index=3},{p6620=1,index=4},{p6411=400,index=5}},aw={{exp=300000,index=6}}}},
                {mc={6,10},r={p={{p6663=980,index=1},{p419=1,index=2},{p6411=350,index=3}},aw={{exp=300000,index=4}}}},
                {mc={11,20},r={p={{p6663=700,index=1},{p6480=1,index=2},{p6411=300,index=3}},aw={{exp=200000,index=4}}}},
                {mc={21,30},r={p={{p6663=560,index=1},{p418=3,index=2},{p6411=200,index=3}},aw={{exp=180000,index=4}}}},
                {mc={31,50},r={p={{p6663=420,index=1},{p418=1,index=2},{p6411=150,index=3}},aw={{exp=150000,index=4}}}},
                {mc={51,100},r={p={{p6663=336,index=1},{p6411=120,index=2}},aw={{exp=120000,index=3}}}},
                {mc={101,200},r={p={{p6663=280,index=1},{p6411=100,index=2}},aw={{exp=100000,index=3}}}},
                {mc={201,999999},r={p={{p6663=140,index=1},{p6411=50,index=2}},aw={{exp=50000,index=3}}}},
            },
            [2]={
                {mc={1,1},r={p={{p6663=1400,index=1},{p6813=1,index=2},{p419=5,index=3},{p6620=5,index=4},{p5839=70,index=5},{p6327=210,index=6}}}},
                {mc={2,3},r={p={{p6663=1200,index=1},{p6813=1,index=2},{p419=3,index=3},{p6620=3,index=4},{p5839=60,index=5},{p6327=200,index=6}}}},
                {mc={4,5},r={p={{p6663=1170,index=1},{p6813=1,index=2},{p419=2,index=3},{p6620=1,index=4},{p5839=55,index=5},{p6327=190,index=6}}}},
                {mc={6,10},r={p={{p6663=980,index=1},{p419=1,index=2},{p5839=50,index=3},{p6327=180,index=4}}}},
                {mc={11,20},r={p={{p6663=700,index=1},{p6480=1,index=2},{p6327=150,index=3}}}},
                {mc={21,30},r={p={{p6663=560,index=1},{p418=3,index=2},{p6327=120,index=3}}}},
                {mc={31,50},r={p={{p6663=420,index=1},{p418=1,index=2},{p6327=100,index=3}}}},
                {mc={51,100},r={p={{p6663=336,index=1},{p6327=75,index=2}}}},
                {mc={101,200},r={p={{p6663=280,index=1},{p6327=60,index=2}}}},
                {mc={201,999999},r={p={{p6663=140,index=1},{p6327=30,index=2}}}},
            },
            [3]={
                {mc={1,1},r={p={{p6663=1400,index=1},{p55=2,index=2},{p6620=5,index=3},{p8010=100,index=4},{p5839=150,index=5},{p6411=1000,index=6}}}},
                {mc={2,3},r={p={{p6663=1200,index=1},{p55=1,index=2},{p6620=3,index=3},{p8010=80,index=4},{p5839=130,index=5},{p6411=750,index=6}}}},
                {mc={4,5},r={p={{p6663=1170,index=1},{p419=2,index=2},{p6620=1,index=3},{p8010=60,index=4},{p5839=125,index=5},{p6411=700,index=6}}}},
                {mc={6,10},r={p={{p6663=980,index=1},{p419=1,index=2},{p8010=40,index=3},{p5839=120,index=4},{p6411=700,index=5}}}},
                {mc={11,20},r={p={{p6663=700,index=1},{p6480=1,index=2},{p8010=30,index=3},{p5839=100,index=4},{p6411=600,index=5}}}},
                {mc={21,50},r={p={{p6663=560,index=1},{p418=3,index=2},{p8010=20,index=3},{p5839=75,index=4},{p6411=500,index=5}}}},
                {mc={51,100},r={p={{p6663=420,index=1},{p418=1,index=2},{p8010=10,index=3},{p5839=60,index=4},{p6411=400,index=5}}}},
                {mc={101,200},r={p={{p6663=336,index=1},{p5839=45,index=2},{p6411=300,index=3}}}},
                {mc={201,500},r={p={{p6663=280,index=1},{p5839=35,index=2},{p6411=200,index=3}}}},
                {mc={501,999999},r={p={{p6663=140,index=1},{p5839=20,index=2},{p6411=100,index=3}}}},
            },
        },
        --礼包(jf-任务积分到达num分,前端显示折扣数为后RMB/折扣前RMB）
        -- index : 
        -- chargeTypeCN : 国内购买方式（1=直购，2=消耗钻石）
        -- chargeCN : 国内档位
        -- chargeTypeGEM : 德国购买方式（1=直购，2=消耗钻石）
        -- chargeGEM : 德国档位
        -- max : 限购次数
        -- enum : 拥有折扣次数（0-不展示，1-展示；6号宝箱固定展示宝箱内首个道具）
        -- tj : 任务参数（折扣卷获取条件）
        -- value : 任务参数
        -- pool : 定制池
        -- poolG : 定制池（德国）
        th={
            [1]={
                {index=1,chargeTypeCN=1,chargeCN={8,7},chargeTypeGEM=1,chargeGEM={8,1},max=3,enum=1,tj="jf",value=350,pool={1,2},poolG={15,16}},
                {index=2,chargeTypeCN=1,chargeCN={11,10},chargeTypeGEM=1,chargeGEM={2,9},max=3,enum=1,tj="jf",value=500,pool={3,4,5},poolG={3,4,5}},
                {index=3,chargeTypeCN=1,chargeCN={14,13},chargeTypeGEM=1,chargeGEM={3,7},max=3,enum=1,tj="jf",value=750,pool={6,7,8},poolG={6,7,8}},
                {index=4,chargeTypeCN=1,chargeCN={17,16},chargeTypeGEM=1,chargeGEM={4,3},max=3,enum=1,tj="jf",value=1000,pool={9,10,11},poolG={9,10,11}},
                {index=5,chargeTypeCN=1,chargeCN={21},chargeTypeGEM=1,chargeGEM={6},max=2,enum=0,pool={12,13,14},poolG={12,13,14}},
            },
            [2]={
                {index=1,chargeTypeCN=1,chargeCN={8,7},chargeTypeGEM=1,chargeGEM={8,1},max=3,enum=1,tj="jf",value=350,pool={17,18},poolG={31,32}},
                {index=2,chargeTypeCN=1,chargeCN={11,10},chargeTypeGEM=1,chargeGEM={2,9},max=3,enum=1,tj="jf",value=500,pool={19,20,21},poolG={19,20,21}},
                {index=3,chargeTypeCN=1,chargeCN={14,13},chargeTypeGEM=1,chargeGEM={3,7},max=3,enum=1,tj="jf",value=750,pool={22,23,24},poolG={22,23,24}},
                {index=4,chargeTypeCN=1,chargeCN={17,16},chargeTypeGEM=1,chargeGEM={4,3},max=3,enum=1,tj="jf",value=1000,pool={25,26,27},poolG={25,26,27}},
                {index=5,chargeTypeCN=1,chargeCN={21},chargeTypeGEM=1,chargeGEM={6},max=2,enum=0,pool={28,29,30},poolG={28,29,30}},
            },
            [3]={
                {index=1,chargeTypeCN=1,chargeCN={8,7},chargeTypeGEM=1,chargeGEM={8,1},max=3,enum=1,tj="jf",value=350,pool={33,34},poolG={47,48}},
                {index=2,chargeTypeCN=1,chargeCN={11,10},chargeTypeGEM=1,chargeGEM={2,9},max=3,enum=1,tj="jf",value=500,pool={35,36,37},poolG={35,36,37}},
                {index=3,chargeTypeCN=1,chargeCN={14,13},chargeTypeGEM=1,chargeGEM={3,7},max=3,enum=1,tj="jf",value=750,pool={38,39,40},poolG={38,39,40}},
                {index=4,chargeTypeCN=1,chargeCN={17,16},chargeTypeGEM=1,chargeGEM={4,3},max=3,enum=1,tj="jf",value=1000,pool={41,42,43},poolG={41,42,43}},
                {index=5,chargeTypeCN=1,chargeCN={21},chargeTypeGEM=1,chargeGEM={6},max=2,enum=0,pool={44,45,46},poolG={44,45,46}},
            },
        },
        --礼包定制池
        -- num : 可选道具数量
        -- res : 是否可重复选择(0-否，1-是)
        -- prop : 选择内容
        pool1={
            [1]={num=1,res=0,prop={p={{p5955=10,index=1},{p4853=20,index=2},{p4854=6,index=3},{p5194=3,index=4}}}},
            [2]={num=1,res=0,prop={p={{p20=5,index=1},{p19=20,index=2},{p6411=35,index=4}},aw={{exp=9000,index=3}}}},
            [3]={num=1,res=0,prop={p={{p5955=25,index=1},{p4853=55,index=2},{p4854=16,index=3},{p5194=8,index=4}}}},
            [4]={num=1,res=0,prop={p={{p3403=2,index=1},{p3408=2,index=2},{p3413=2,index=3},{p6362=2,index=4}}}},
            [5]={num=1,res=0,prop={p={{p20=25,index=1},{p19=100,index=2},{p6411=180,index=4}},aw={{exp=45000,index=3}}}},
            [6]={num=1,res=0,prop={p={{p4888=1,index=1},{p5953=50,index=2},{p4853=165,index=3},{p4854=50,index=4},{p5194=25,index=5}}}},
            [7]={num=1,res=0,prop={p={{p3403=10,index=1},{p3408=10,index=2},{p3413=10,index=3},{p6362=10,index=4}}}},
            [8]={num=1,res=0,prop={p={{p20=100,index=1},{p3302=20,index=2},{p19=350,index=3},{p6411=750,index=5}},aw={{exp=180000,index=4}}}},
            [9]={num=1,res=0,prop={p={{p4910=1,index=1},{p5861=100,index=2},{p4853=500,index=3},{p4854=150,index=4},{p5194=75,index=5}}}},
            [10]={num=1,res=0,prop={p={{p3404=5,index=1},{p3409=5,index=2},{p3414=5,index=3},{p6363=5,index=4}}}},
            [11]={num=1,res=0,prop={p={{p20=250,index=1},{p3303=5,index=2},{p3302=50,index=3},{p19=900,index=4},{p6411=1800,index=6}},aw={{exp=420000,index=5}}}},
            [12]={num=1,res=0,prop={p={{p4910=5,index=1},{p5861=400,index=2},{p4853=2000,index=3},{p4854=600,index=4},{p5194=300,index=5}}}},
            [13]={num=1,res=0,prop={p={{p3405=5,index=1},{p3410=5,index=2},{p3415=5,index=3},{p6364=5,index=4}}}},
            [14]={num=1,res=0,prop={p={{p20=1000,index=1},{p3303=20,index=2},{p3302=200,index=3},{p19=3500,index=4},{p6411=7200,index=6}},aw={{exp=1650000,index=5}}}},
            [15]={num=1,res=0,prop={p={{p5955=25,index=1},{p4853=55,index=2},{p4854=16,index=3},{p5194=8,index=4}}}},
            [16]={num=1,res=0,prop={p={{p20=10,index=1},{p19=40,index=2},{p6411=80,index=4}},aw={{exp=18000,index=3}}}},
            [17]={num=1,res=0,prop={p={{p6327=15,index=1},{p5839=15,index=2},{p5996=3,index=3}}}},
            [18]={num=1,res=0,prop={p={{p5955=5,index=1},{p5273=1,index=2}}}},
            [19]={num=1,res=0,prop={p={{p6327=45,index=1},{p5839=45,index=2},{p5996=8,index=3}}}},
            [20]={num=1,res=0,prop={p={{p5955=15,index=1},{p5273=1,index=2}}}},
            [21]={num=1,res=0,prop={p={{p3403=2,index=1},{p3408=2,index=2},{p3413=2,index=3},{p6362=2,index=4}}}},
            [22]={num=1,res=0,prop={p={{p6327=150,index=1},{p5839=150,index=2},{p5996=25,index=3}}}},
            [23]={num=1,res=0,prop={p={{p5953=30,index=1},{p5273=3,index=2}}}},
            [24]={num=1,res=0,prop={p={{p3403=10,index=1},{p3408=10,index=2},{p3413=10,index=3},{p6362=10,index=4}}}},
            [25]={num=1,res=0,prop={p={{p6327=375,index=1},{p5839=375,index=2},{p5996=63,index=3}}}},
            [26]={num=1,res=0,prop={p={{p5861=50,index=1},{p5273=7,index=2}}}},
            [27]={num=1,res=0,prop={p={{p3404=5,index=1},{p3409=5,index=2},{p3414=5,index=3},{p6363=5,index=4}}}},
            [28]={num=1,res=0,prop={p={{p6327=1500,index=1},{p5839=1500,index=2},{p5996=250,index=3}}}},
            [29]={num=1,res=0,prop={p={{p5861=200,index=1},{p5273=30,index=2}}}},
            [30]={num=1,res=0,prop={p={{p3405=5,index=1},{p3410=5,index=2},{p3415=5,index=3},{p6364=5,index=4}}}},
            [31]={num=1,res=0,prop={p={{p6327=35,index=1},{p5839=35,index=2},{p5996=6,index=3}}}},
            [32]={num=1,res=0,prop={p={{p5955=10,index=1},{p5273=1,index=2}}}},
            [33]={num=1,res=0,prop={p={{p5955=5,index=1},{p4853=12,index=2},{p5273=1,index=3},{p4854=3,index=4},{p5194=2,index=5}}}},
            [34]={num=1,res=0,prop={p={{p6327=15,index=1},{p5839=15,index=2},{p5996=2,index=3}}}},
            [35]={num=1,res=0,prop={p={{p5955=25,index=1},{p4853=55,index=2},{p4854=16,index=3},{p5194=8,index=4}}}},
            [36]={num=1,res=0,prop={p={{p6327=30,index=1},{p5839=30,index=2},{p5996=5,index=3},{p5273=1,index=4}}}},
            [37]={num=1,res=0,prop={p={{p3403=2,index=1},{p3408=2,index=2},{p3413=2,index=3},{p6362=2,index=4}}}},
            [38]={num=1,res=0,prop={p={{p4888=1,index=1},{p5953=50,index=2},{p4853=160,index=3},{p4854=50,index=4},{p5194=25,index=5}}}},
            [39]={num=1,res=0,prop={p={{p6327=120,index=1},{p5839=120,index=2},{p5996=20,index=3},{p5273=4,index=4}}}},
            [40]={num=1,res=0,prop={p={{p3403=10,index=1},{p3408=10,index=2},{p3413=10,index=3},{p6362=10,index=4}}}},
            [41]={num=1,res=0,prop={p={{p4888=2,index=1},{p5861=60,index=2},{p4853=300,index=3},{p4854=90,index=4},{p5194=45,index=5}}}},
            [42]={num=1,res=0,prop={p={{p6327=300,index=1},{p5839=300,index=2},{p5996=50,index=3},{p5273=10,index=4}}}},
            [43]={num=1,res=0,prop={p={{p3404=5,index=1},{p3409=5,index=2},{p3414=5,index=3},{p6363=5,index=4}}}},
            [44]={num=1,res=0,prop={p={{p4910=3,index=1},{p5861=300,index=2},{p4853=1300,index=3},{p4854=400,index=4},{p5194=200,index=5}}}},
            [45]={num=1,res=0,prop={p={{p6327=1200,index=1},{p5839=1200,index=2},{p5996=200,index=3},{p5273=40,index=4}}}},
            [46]={num=1,res=0,prop={p={{p3405=5,index=1},{p3410=5,index=2},{p3415=5,index=3},{p6364=5,index=4}}}},
            [47]={num=1,res=0,prop={p={{p5955=10,index=1},{p4853=20,index=2},{p5273=1,index=3},{p4854=6,index=4}}}},
            [48]={num=1,res=0,prop={p={{p6327=35,index=1},{p5839=35,index=2},{p5996=6,index=3},{p5194=6,index=4}}}},
        },
        --兑换商店商品
        -- id : 
        -- type : 消耗类型（1-历练币，2-金币）
        -- dj : 消耗道具
        -- db : 价格
        -- max : 限购次数
        -- rank : 限购条件（积分排行榜名次在rank以内含rank，若没有排名限制，则填0）
        -- warTech : 解锁兑换需要天梯科技对应科技id（不填表示初始就存在，与天梯科技无关）
        -- r : 奖励
        sp={
            {id=1,type=1,dj="p6663",db=999,max=3,rank=50,r={p={{p6618=1,index=1}}}},
            {id=2,type=1,dj="p6663",db=350,max=5,rank=100,r={p={{p230=1,index=1}}}},
            {id=3,type=1,dj="p6663",db=99,max=1,rank=200,r={p={{p6816=1,index=1}}}},
            {id=4,type=1,dj="p6663",db=99,max=1,rank=200,r={p={{p6817=1,index=1}}}},
            {id=5,type=1,dj="p6663",db=120,max=20,rank=200,r={p={{p4917=1,index=1}}}},
            {id=6,type=1,dj="p6663",db=400,max=10,rank=200,r={p={{p4002=5,index=1}}}},
            {id=7,type=1,dj="p6663",db=300,max=10,rank=200,r={p={{p4202=5,index=1}}}},
            {id=8,type=1,dj="p6663",db=200,max=10,rank=200,r={uniadj={{p2=10,index=1}}}},
            {id=9,type=1,dj="p6663",db=140,max=10,rank=200,warTech="t2002",r={p={{p8010=5,index=1}}}},
            {id=10,type=1,dj="p6663",db=60,max=40,rank=200,warTech="t2002",r={p={{p8011=10,index=1}}}},
            {id=11,type=1,dj="p6663",db=800,max=5,rank=200,r={p={{p4910=1,index=1}}}},
            {id=12,type=1,dj="p6663",db=400,max=10,rank=0,r={p={{p4888=1,index=1}}}},
            {id=13,type=1,dj="p6663",db=60,max=40,rank=0,r={p={{p5194=5,index=1}}}},
            {id=14,type=1,dj="p6663",db=60,max=20,rank=0,r={p={{p5273=1,index=1}}}},
            {id=15,type=1,dj="p6663",db=120,max=35,rank=0,r={p={{p5996=10,index=1}}}},
            {id=16,type=1,dj="p6663",db=20,max=50,rank=0,r={p={{p5839=10,index=1}}}},
            {id=17,type=1,dj="p6663",db=18,max=999,rank=0,r={p={{p4853=10,index=1}}}},
            {id=18,type=1,dj="p6663",db=60,max=999,rank=0,r={p={{p4854=10,index=1}}}},
            {id=19,type=1,dj="p6663",db=25,max=999,rank=0,r={p={{p6411=100,index=1}}}},
            {id=20,type=1,dj="p6663",db=2,max=999,rank=0,r={p={{p6327=1,index=1}}}},
            {id=21,type=1,dj="p6663",db=1,max=999,rank=0,r={aw={{exp=1000,index=1}}}},
        },
    },
    [3]={
        --备注
        --主题持续时间，活动开启时开始计算；主题任务持续时间、竞技场主题持续时间、竞技排行榜周期持续时间由该字段控制
        --主题持续时间到期后，活动主题刷新切换至一下主题，由生效系统切换时间字段控制切换至，最后一个主题持续至活动结束；主题刷新后，任务组及进度奖励更换，竞技场生效系统更换，竞技排行榜结算，挑战次数重置
        --积分找回持续时间，改字段只控制允许积分找回的时间段，不涉及奖励找回
        
        --活动类型
        _activeCfg=true,
        
        --活动排序id
        sortId=233,
        
        --活动类型
        type=1,
        
        --活动预告时间
        yg=86400,
        
        --活动开启天数
        kf=8,
        
        --是否可选择主题（1可选，0不可选）
        kx=1,
        
        --玩家参与等级限制
        lv=65,
        
        --积分排行榜积分限制（上榜门槛）
        Jk=1000,
        
        --竞技排行榜积分限制（上榜门槛）
        mk=1000,
        
        --兑换商店开启时间点（从活动开始时计算；商店开启时间点前，玩家仅可预览商店）
        skq=172800,
        
        --兑换商店兑换时间（秒，从兑换商店开启时计算；期间内玩家可自有兑换商品）
        dh=518400,
        
        --初始挑战次数
        tz=10,
        
        --每恢复一次挑战次数所需时间（秒）
        hf=7200,
        
        --购买挑战次数上限
        gm=-1,
        
        --单次购买挑战次数
        atz=5,
        
        --购买挑战次数价格
        mtz={100,300,500,800,1100,1500},
        
        --换一批CD时间（单位：秒）
        hyp=5,
        
        --带兵基数
        dbl=1000,
        
        --兑兵比例（1：x）填入值为x
        exchange=200,
        
        --可上阵最低等级战舰
        troopLevel=5.5,
        
        --单次匹配对手数量
        pp=5,
        
        --初始积分
        initScore=1000,
        
        --奖励预览
        -- zt : 主题
        -- r : 奖励
        yl={
            {zt={1},r={p={{p6884=0,index=1},{p6886=0,index=2},{p419=0,index=3},{p6620=0,index=4},{p5861=0,index=5},{p6663=0,index=6},{p4879=0,index=7},{p4853=0,index=8},{p4854=0,index=9},{p5194=0,index=10}}}},
            {zt={2},r={p={{p6885=0,index=1},{p6887=0,index=2},{p419=0,index=3},{p6620=0,index=4},{p5861=0,index=5},{p6663=0,index=6},{p5273=0,index=7},{p5293=0,index=8},{p5294=0,index=9},{p5295=0,index=10}}}},
            {zt={3},r={p={{p55=0,index=1},{p6620=0,index=2},{p5861=0,index=3},{p6663=0,index=4},{p6065=0,index=5}}}},
        },
        --本期生效系统（1=海兵方阵，2=异星科技，3=异星武器+宝石，4=异星战略,5=组件，6=战争指挥部）
        -- id : 生效系统
        -- r : 选择奖励
        ti={
            {id={5},r={tac={{exp=6000,index=1}}}},
            {id={6},r={p={{p5921=600,index=1}}}},
            {id={5,6},r={p={{p20=20,index=1}}}},
        },
        --任务排序（仅前端数据统计使用）
        rwg={
            [1]={"lt1","lt2","lt3","lt4"},
            [2]={"lt1","lt2","lt3","lt4"},
            [3]={"lt1","lt2","lt3","lt4"},
        },
        
        --历练任务（lt1=在本主题下挑战x次；lt2=在本主题下累计胜利x次；lt3=在本主题下连续胜利x次；lt4=在本主题下购买x次任意特惠礼包）
        -- num : 参数1
        -- value2 : 参数2（特殊任务会包含2个参数)
        -- xj : 推荐星级
        -- zt : 主题图（icon1-竞技场任务主题图，icon2-坦克兵种任务主题图，icon3-通用任务主题图，icon4-付费任务主题图）
        -- point : 积分
        -- r : 奖励
        rw={
            [1]={
                lt1={
                    {num=1,xj=1,zt="icon1",point=5,r={p={{p6663=8,index=2}},lldj={{j1=5,index=1}},tac={{exp=500,index=3}}}},
                    {num=3,xj=1,zt="icon1",point=10,r={p={{p6663=8,index=2}},lldj={{j1=10,index=1}},tac={{exp=500,index=3}}}},
                    {num=5,xj=1,zt="icon1",point=15,r={p={{p6663=8,index=2}},lldj={{j1=15,index=1}},tac={{exp=500,index=3}}}},
                    {num=10,xj=2,zt="icon1",point=20,r={p={{p6663=10,index=2}},lldj={{j1=20,index=1}},tac={{exp=600,index=3}}}},
                    {num=15,xj=2,zt="icon1",point=25,r={p={{p6663=15,index=2}},lldj={{j1=25,index=1}},tac={{exp=600,index=3}}}},
                    {num=20,xj=2,zt="icon1",point=30,r={p={{p6663=18,index=2}},lldj={{j1=30,index=1}},tac={{exp=700,index=3}}}},
                    {num=25,xj=3,zt="icon1",point=35,r={p={{p6663=20,index=2}},lldj={{j1=35,index=1}},tac={{exp=1000,index=3}}}},
                    {num=30,xj=3,zt="icon1",point=40,r={p={{p6663=20,index=2}},lldj={{j1=40,index=1}},tac={{exp=1000,index=3}}}},
                    {num=40,xj=3,zt="icon1",point=45,r={p={{p6663=22,index=2}},lldj={{j1=45,index=1}},tac={{exp=1000,index=3}}}},
                    {num=50,xj=3,zt="icon1",point=50,r={p={{p6663=22,index=2}},lldj={{j1=50,index=1}},tac={{exp=1000,index=3}}}},
                },
                lt2={
                    {num=1,xj=2,zt="icon2",point=5,r={p={{p6663=8,index=2},{p5751=100,index=3}},lldj={{j1=5,index=1}}}},
                    {num=2,xj=2,zt="icon2",point=10,r={p={{p6663=8,index=2},{p5751=100,index=3}},lldj={{j1=10,index=1}}}},
                    {num=3,xj=2,zt="icon2",point=15,r={p={{p6663=8,index=2},{p5751=100,index=3}},lldj={{j1=15,index=1}}}},
                    {num=5,xj=3,zt="icon2",point=20,r={p={{p6663=10,index=2},{p5751=100,index=3}},lldj={{j1=20,index=1}}}},
                    {num=8,xj=3,zt="icon2",point=25,r={p={{p6663=15,index=2},{p5751=100,index=3}},lldj={{j1=25,index=1}}}},
                    {num=10,xj=3,zt="icon2",point=30,r={p={{p6663=18,index=2},{p5751=150,index=3}},lldj={{j1=30,index=1}}}},
                    {num=15,xj=4,zt="icon2",point=35,r={p={{p6663=20,index=2},{p5751=150,index=3}},lldj={{j1=35,index=1}}}},
                    {num=20,xj=4,zt="icon2",point=40,r={p={{p6663=20,index=2},{p5751=150,index=3}},lldj={{j1=40,index=1}}}},
                    {num=25,xj=4,zt="icon2",point=45,r={p={{p6663=22,index=2},{p5751=150,index=3}},lldj={{j1=45,index=1}}}},
                    {num=30,xj=4,zt="icon2",point=50,r={p={{p6663=22,index=2},{p5751=150,index=3}},lldj={{j1=50,index=1}}}},
                },
                lt3={
                    {num=1,xj=3,zt="icon3",point=20,r={p={{p6663=12,index=2},{p5751=150,index=3}},lldj={{j1=20,index=1}}}},
                    {num=2,xj=3,zt="icon3",point=20,r={p={{p6663=12,index=2},{p5751=150,index=3}},lldj={{j1=20,index=1}}}},
                    {num=3,xj=4,zt="icon3",point=20,r={p={{p6663=12,index=2},{p5751=150,index=3}},lldj={{j1=20,index=1}}}},
                    {num=5,xj=4,zt="icon3",point=40,r={p={{p6663=18,index=2},{p5751=150,index=3}},lldj={{j1=40,index=1}}}},
                    {num=8,xj=5,zt="icon3",point=60,r={p={{p6663=22,index=2},{p5751=150,index=3}},lldj={{j1=60,index=1}}}},
                    {num=10,xj=5,zt="icon3",point=40,r={p={{p6663=30,index=2},{p5751=150,index=3}},lldj={{j1=40,index=1}}}},
                },
                lt4={
                    {num=1,xj=5,zt="icon4",point=100,r={p={{p6663=15,index=2},{p5955=5,index=3}},lldj={{j1=100,index=1}}}},
                    {num=2,xj=5,zt="icon4",point=100,r={p={{p6663=15,index=2},{p5953=5,index=3}},lldj={{j1=100,index=1}}}},
                    {num=3,xj=5,zt="icon4",point=100,r={p={{p6663=15,index=2},{p5953=5,index=3}},lldj={{j1=100,index=1}}}},
                    {num=4,xj=5,zt="icon4",point=100,r={p={{p6663=15,index=2},{p5953=5,index=3}},lldj={{j1=100,index=1}}}},
                    {num=6,xj=5,zt="icon4",point=100,r={p={{p6663=30,index=2},{p5861=10,index=3}},lldj={{j1=100,index=1}}}},
                    {num=8,xj=5,zt="icon4",point=100,r={p={{p6663=30,index=2},{p5861=10,index=3}},lldj={{j1=100,index=1}}}},
                    {num=10,xj=5,zt="icon4",point=100,r={p={{p6663=30,index=2},{p5861=10,index=3}},lldj={{j1=100,index=1}}}},
                },
            },
            [2]={
                lt1={
                    {num=1,xj=1,zt="icon1",point=5,r={p={{p6663=8,index=2},{p5921=50,index=3}},lldj={{j1=5,index=1}}}},
                    {num=3,xj=1,zt="icon1",point=10,r={p={{p6663=8,index=2},{p5921=50,index=3}},lldj={{j1=10,index=1}}}},
                    {num=5,xj=1,zt="icon1",point=15,r={p={{p6663=8,index=2},{p5921=50,index=3}},lldj={{j1=15,index=1}}}},
                    {num=10,xj=2,zt="icon1",point=20,r={p={{p6663=10,index=2},{p5921=60,index=3}},lldj={{j1=20,index=1}}}},
                    {num=15,xj=2,zt="icon1",point=25,r={p={{p6663=15,index=2},{p5921=60,index=3}},lldj={{j1=25,index=1}}}},
                    {num=20,xj=2,zt="icon1",point=30,r={p={{p6663=18,index=2},{p5921=70,index=3}},lldj={{j1=30,index=1}}}},
                    {num=25,xj=3,zt="icon1",point=35,r={p={{p6663=20,index=2},{p5921=100,index=3}},lldj={{j1=35,index=1}}}},
                    {num=30,xj=3,zt="icon1",point=40,r={p={{p6663=20,index=2},{p5921=100,index=3}},lldj={{j1=40,index=1}}}},
                    {num=40,xj=3,zt="icon1",point=45,r={p={{p6663=22,index=2},{p5921=100,index=3}},lldj={{j1=45,index=1}}}},
                    {num=50,xj=3,zt="icon1",point=50,r={p={{p6663=22,index=2},{p5921=100,index=3}},lldj={{j1=50,index=1}}}},
                },
                lt2={
                    {num=1,xj=2,zt="icon2",point=5,r={p={{p6663=8,index=2}},lldj={{j1=5,index=1}},wardirect={{r1=10,index=3}}}},
                    {num=2,xj=2,zt="icon2",point=10,r={p={{p6663=8,index=2}},lldj={{j1=10,index=1}},wardirect={{r1=10,index=3}}}},
                    {num=3,xj=2,zt="icon2",point=15,r={p={{p6663=8,index=2}},lldj={{j1=15,index=1}},wardirect={{r1=10,index=3}}}},
                    {num=5,xj=3,zt="icon2",point=20,r={p={{p6663=10,index=2}},lldj={{j1=20,index=1}},wardirect={{r1=15,index=3}}}},
                    {num=8,xj=3,zt="icon2",point=25,r={p={{p6663=15,index=2}},lldj={{j1=25,index=1}},wardirect={{r1=15,index=3}}}},
                    {num=10,xj=3,zt="icon2",point=30,r={p={{p6663=18,index=2}},lldj={{j1=30,index=1}},wardirect={{r1=20,index=3}}}},
                    {num=15,xj=4,zt="icon2",point=35,r={p={{p6663=20,index=2}},lldj={{j1=35,index=1}},wardirect={{r1=25,index=3}}}},
                    {num=20,xj=4,zt="icon2",point=40,r={p={{p6663=20,index=2}},lldj={{j1=40,index=1}},wardirect={{r1=25,index=3}}}},
                    {num=25,xj=4,zt="icon2",point=45,r={p={{p6663=22,index=2}},lldj={{j1=45,index=1}},wardirect={{r1=25,index=3}}}},
                    {num=30,xj=4,zt="icon2",point=50,r={p={{p6663=22,index=2}},lldj={{j1=50,index=1}},wardirect={{r1=25,index=3}}}},
                },
                lt3={
                    {num=1,xj=3,zt="icon3",point=20,r={p={{p6663=12,index=2},{p5922=15,index=3}},lldj={{j1=20,index=1}}}},
                    {num=2,xj=3,zt="icon3",point=20,r={p={{p6663=12,index=2},{p5922=15,index=3}},lldj={{j1=20,index=1}}}},
                    {num=3,xj=4,zt="icon3",point=20,r={p={{p6663=12,index=2},{p5922=15,index=3}},lldj={{j1=20,index=1}}}},
                    {num=5,xj=4,zt="icon3",point=40,r={p={{p6663=18,index=2},{p5922=15,index=3}},lldj={{j1=40,index=1}}}},
                    {num=8,xj=5,zt="icon3",point=60,r={p={{p6663=22,index=2},{p5922=20,index=3}},lldj={{j1=60,index=1}}}},
                    {num=10,xj=5,zt="icon3",point=40,r={p={{p6663=30,index=2},{p5922=20,index=3}},lldj={{j1=40,index=1}}}},
                },
                lt4={
                    {num=1,xj=5,zt="icon4",point=100,r={p={{p6663=15,index=2},{p5955=5,index=3}},lldj={{j1=100,index=1}}}},
                    {num=2,xj=5,zt="icon4",point=100,r={p={{p6663=15,index=2},{p5953=5,index=3}},lldj={{j1=100,index=1}}}},
                    {num=3,xj=5,zt="icon4",point=100,r={p={{p6663=15,index=2},{p5953=5,index=3}},lldj={{j1=100,index=1}}}},
                    {num=4,xj=5,zt="icon4",point=100,r={p={{p6663=15,index=2},{p5953=5,index=3}},lldj={{j1=100,index=1}}}},
                    {num=6,xj=5,zt="icon4",point=100,r={p={{p6663=30,index=2},{p5861=10,index=3}},lldj={{j1=100,index=1}}}},
                    {num=8,xj=5,zt="icon4",point=100,r={p={{p6663=30,index=2},{p5861=10,index=3}},lldj={{j1=100,index=1}}}},
                    {num=10,xj=5,zt="icon4",point=100,r={p={{p6663=30,index=2},{p5861=10,index=3}},lldj={{j1=100,index=1}}}},
                },
            },
            [3]={
                lt1={
                    {num=1,xj=1,zt="icon1",point=5,r={p={{p6663=8,index=2},{p5935=1,index=3}},lldj={{j1=5,index=1}}}},
                    {num=3,xj=1,zt="icon1",point=10,r={p={{p6663=8,index=2},{p5935=1,index=3}},lldj={{j1=10,index=1}}}},
                    {num=5,xj=1,zt="icon1",point=15,r={p={{p6663=8,index=2},{p5935=1,index=3}},lldj={{j1=15,index=1}}}},
                    {num=10,xj=2,zt="icon1",point=20,r={p={{p6663=10,index=2},{p5935=1,index=3},{p6065=2,index=4}},lldj={{j1=20,index=1}}}},
                    {num=15,xj=2,zt="icon1",point=25,r={p={{p6663=15,index=2},{p5935=1,index=3},{p6065=2,index=4}},lldj={{j1=25,index=1}}}},
                    {num=20,xj=2,zt="icon1",point=30,r={p={{p6663=18,index=2},{p5935=1,index=3},{p6065=2,index=4}},lldj={{j1=30,index=1}}}},
                    {num=25,xj=3,zt="icon1",point=35,r={p={{p6663=20,index=2},{p5954=1,index=3},{p6065=3,index=4}},lldj={{j1=35,index=1}}}},
                    {num=30,xj=3,zt="icon1",point=40,r={p={{p6663=20,index=2},{p5954=1,index=3},{p6065=4,index=4}},lldj={{j1=40,index=1}}}},
                    {num=40,xj=3,zt="icon1",point=45,r={p={{p6663=22,index=2},{p5954=1,index=3},{p6065=5,index=4}},lldj={{j1=45,index=1}}}},
                    {num=50,xj=3,zt="icon1",point=50,r={p={{p6663=22,index=2},{p5954=1,index=3},{p6065=5,index=4}},lldj={{j1=50,index=1}}}},
                },
                lt2={
                    {num=1,xj=2,zt="icon2",point=5,r={p={{p6663=8,index=2},{p5935=1,index=3}},lldj={{j1=5,index=1}}}},
                    {num=2,xj=2,zt="icon2",point=10,r={p={{p6663=8,index=2},{p5935=1,index=3}},lldj={{j1=10,index=1}}}},
                    {num=3,xj=2,zt="icon2",point=15,r={p={{p6663=8,index=2},{p5935=1,index=3}},lldj={{j1=15,index=1}}}},
                    {num=5,xj=3,zt="icon2",point=20,r={p={{p6663=10,index=2},{p5935=1,index=3},{p6065=2,index=4}},lldj={{j1=20,index=1}}}},
                    {num=8,xj=3,zt="icon2",point=25,r={p={{p6663=15,index=2},{p5935=1,index=3},{p6065=2,index=4}},lldj={{j1=25,index=1}}}},
                    {num=10,xj=3,zt="icon2",point=30,r={p={{p6663=18,index=2},{p5935=1,index=3},{p6065=2,index=4}},lldj={{j1=30,index=1}}}},
                    {num=15,xj=4,zt="icon2",point=35,r={p={{p6663=20,index=2},{p5954=1,index=3},{p6065=3,index=4}},lldj={{j1=35,index=1}}}},
                    {num=20,xj=4,zt="icon2",point=40,r={p={{p6663=20,index=2},{p5954=1,index=3},{p6065=4,index=4}},lldj={{j1=40,index=1}}}},
                    {num=25,xj=4,zt="icon2",point=45,r={p={{p6663=22,index=2},{p5954=1,index=3},{p6065=5,index=4}},lldj={{j1=45,index=1}}}},
                    {num=30,xj=4,zt="icon2",point=50,r={p={{p6663=22,index=2},{p5954=1,index=3},{p6065=5,index=4}},lldj={{j1=50,index=1}}}},
                },
                lt3={
                    {num=1,xj=3,zt="icon3",point=20,r={p={{p6663=12,index=2},{p5935=1,index=3},{p6065=2,index=4}},lldj={{j1=20,index=1}}}},
                    {num=2,xj=3,zt="icon3",point=20,r={p={{p6663=12,index=2},{p5935=1,index=3},{p6065=3,index=4}},lldj={{j1=20,index=1}}}},
                    {num=3,xj=4,zt="icon3",point=20,r={p={{p6663=12,index=2},{p5935=1,index=3},{p6065=4,index=4}},lldj={{j1=20,index=1}}}},
                    {num=5,xj=4,zt="icon3",point=40,r={p={{p6663=18,index=2},{p5954=1,index=3},{p6065=5,index=4}},lldj={{j1=40,index=1}}}},
                    {num=8,xj=5,zt="icon3",point=60,r={p={{p6663=22,index=2},{p5954=1,index=3},{p6065=5,index=4}},lldj={{j1=60,index=1}}}},
                    {num=10,xj=5,zt="icon3",point=40,r={p={{p6663=30,index=2},{p5954=2,index=3},{p6065=5,index=4}},lldj={{j1=40,index=1}}}},
                },
                lt4={
                    {num=1,xj=5,zt="icon4",point=100,r={p={{p6663=15,index=2},{p5955=5,index=3}},lldj={{j1=100,index=1}}}},
                    {num=2,xj=5,zt="icon4",point=100,r={p={{p6663=15,index=2},{p5953=5,index=3}},lldj={{j1=100,index=1}}}},
                    {num=3,xj=5,zt="icon4",point=100,r={p={{p6663=15,index=2},{p5953=5,index=3}},lldj={{j1=100,index=1}}}},
                    {num=4,xj=5,zt="icon4",point=100,r={p={{p6663=15,index=2},{p5953=5,index=3}},lldj={{j1=100,index=1}}}},
                    {num=6,xj=5,zt="icon4",point=100,r={p={{p6663=30,index=2},{p5861=10,index=3}},lldj={{j1=100,index=1}}}},
                    {num=8,xj=5,zt="icon4",point=100,r={p={{p6663=30,index=2},{p5861=10,index=3}},lldj={{j1=100,index=1}}}},
                    {num=10,xj=5,zt="icon4",point=100,r={p={{p6663=30,index=2},{p5861=10,index=3}},lldj={{j1=100,index=1}}}},
                },
            },
        },
        --进度奖励
        -- mb : 目标积分
        -- id : buff
        -- value : 加成值（百分比）
        -- zs : 是否展示首个道具
        -- r : 奖励
        jd={
            [1]={
                {mb=100,id="dmg",value=0.05,zs=0,r={p={{p6663=30,index=1},{p5752=2,index=2},{p5751=500,index=3}},tac={{exp=2500,index=4}},lldj={{b1=1,index=5}}}},
                {mb=200,id="dmg",value=0.06,zs=0,r={p={{p6663=40,index=1},{p5752=4,index=2},{p8011=5,index=3},{p5751=600,index=4}},lldj={{b2=1,index=5}}}},
                {mb=350,id="dmg",value=0.07,zs=1,r={p={{p6663=55,index=2},{p5752=5,index=3},{p8011=5,index=4},{p5751=800,index=5}},lldj={{p1=1,index=1},{b3=1,index=6}}}},
                {mb=500,id="dmg",value=0.08,zs=1,r={p={{p6663=70,index=2},{p5752=5,index=3},{p8011=10,index=4},{p5751=1000,index=5}},lldj={{p2=1,index=1},{b4=1,index=6}}}},
                {mb=750,id="dmg",value=0.09,zs=1,r={p={{p6663=100,index=2},{p5752=6,index=3},{p8011=10,index=4},{p5751=1500,index=5}},lldj={{p3=1,index=1},{b5=1,index=6}}}},
                {mb=1000,id="dmg",value=0.1,zs=1,r={p={{p6886=1,index=1},{p6663=120,index=3},{p5752=8,index=4},{p8011=20,index=5},{p5751=2000,index=6}},lldj={{p4=1,index=2},{b6=1,index=7}}}},
            },
            [2]={
                {mb=100,id="dmg_reduce",value=0.05,zs=0,r={p={{p6663=30,index=1},{p5922=60,index=2},{p5921=500,index=3}},lldj={{b7=1,index=4}}}},
                {mb=200,id="dmg_reduce",value=0.06,zs=0,r={p={{p6663=40,index=1},{p5448=1,index=2},{p8011=5,index=3},{p5922=60,index=4},{p5921=500,index=5}},lldj={{b8=1,index=6}}}},
                {mb=350,id="dmg_reduce",value=0.07,zs=1,r={p={{p6663=55,index=2},{p5448=2,index=3},{p8011=5,index=4},{p5922=75,index=5},{p5921=600,index=6}},lldj={{p1=1,index=1},{b9=1,index=7}}}},
                {mb=500,id="dmg_reduce",value=0.08,zs=1,r={p={{p6663=70,index=2},{p5448=3,index=3},{p8011=10,index=4},{p5922=100,index=5},{p5921=700,index=6}},lldj={{p2=1,index=1},{b10=1,index=7}}}},
                {mb=750,id="dmg_reduce",value=0.09,zs=1,r={p={{p6663=100,index=2},{p5448=4,index=3},{p8011=10,index=4},{p5922=200,index=5},{p5921=800,index=6}},lldj={{p3=1,index=1},{b11=1,index=7}}}},
                {mb=1000,id="dmg_reduce",value=0.1,zs=1,r={p={{p6887=1,index=1},{p6663=120,index=3},{p5448=5,index=4},{p8011=20,index=5},{p5922=500,index=6}},lldj={{p4=1,index=2},{b12=1,index=7}}}},
            },
            [3]={
                {mb=100,zs=0,r={p={{p6663=30,index=1},{p6066=50,index=2},{p6331=5,index=3}}}},
                {mb=200,zs=0,r={p={{p6663=40,index=1},{p5955=10,index=2},{p8011=10,index=3},{p6066=60,index=4},{p6331=5,index=5}}}},
                {mb=350,zs=1,r={p={{p6663=55,index=2},{p5953=10,index=3},{p8011=10,index=4},{p6066=70,index=5},{p6333=10,index=6}},lldj={{p1=1,index=1}}}},
                {mb=500,zs=1,r={p={{p6663=70,index=2},{p5861=15,index=3},{p8011=20,index=4},{p6066=80,index=5},{p6333=10,index=6}},lldj={{p2=1,index=1}}}},
                {mb=750,zs=1,r={p={{p6663=100,index=2},{p5861=20,index=3},{p8011=20,index=4},{p6066=90,index=5},{p6333=15,index=6}},lldj={{p3=1,index=1}}}},
                {mb=1000,zs=1,r={p={{p6663=120,index=2},{p5861=25,index=3},{p8011=40,index=4},{p6066=100,index=5},{p6333=20,index=6}},lldj={{p4=1,index=1}}}},
            },
        },
        --前端buff参数展示输出
        itemValueTb={
            b100={0,0},
            b200={0,0},
            b1={1,0.05},
            b2={2,0.06},
            b3={3,0.07},
            b4={4,0.08},
            b5={5,0.09},
            b6={6,0.1},
            b7={1,0.05},
            b8={2,0.06},
            b9={3,0.07},
            b10={4,0.08},
            b11={5,0.09},
            b12={6,0.1},
            p1={cn={8,7},gem={8,1}},
            p2={cn={11,10},gem={2,9}},
            p3={cn={14,13},gem={3,7}},
            p4={cn={17,16},gem={4,3}},
        },
        
        --竞技场排行榜奖励(51及51名后的玩家均为统一档奖励）
        -- mc : 名次
        -- r : 奖励
        pre={
            [1]={
                {mc={1,1},r={p={{p6663=1400,index=1},{p6884=1,index=2},{p419=5,index=3},{p6620=5,index=4},{p5752=15,index=5}},tac={{exp=20000,index=6}}}},
                {mc={2,3},r={p={{p6663=1200,index=1},{p6884=1,index=2},{p419=3,index=3},{p6620=3,index=4},{p5752=10,index=5}},tac={{exp=15000,index=6}}}},
                {mc={4,5},r={p={{p6663=1170,index=1},{p6884=1,index=2},{p419=2,index=3},{p6620=1,index=4},{p5752=10,index=5}},tac={{exp=15000,index=6}}}},
                {mc={6,10},r={p={{p6663=980,index=1},{p419=1,index=2},{p5752=10,index=3}},tac={{exp=15000,index=4}}}},
                {mc={11,20},r={p={{p6663=700,index=1},{p6480=1,index=2},{p5752=7,index=3}},tac={{exp=12000,index=4}}}},
                {mc={21,30},r={p={{p6663=560,index=1},{p418=3,index=2},{p5752=5,index=3}},tac={{exp=10000,index=4}}}},
                {mc={31,50},r={p={{p6663=420,index=1},{p418=1,index=2},{p5752=3,index=3}},tac={{exp=10000,index=4}}}},
                {mc={51,100},r={p={{p6663=336,index=1},{p5751=1000,index=2}},tac={{exp=8000,index=3}}}},
                {mc={101,200},r={p={{p6663=280,index=1},{p5751=800,index=2}},tac={{exp=6000,index=3}}}},
                {mc={201,999999},r={p={{p6663=140,index=1},{p5751=500,index=2}},tac={{exp=4000,index=3}}}},
            },
            [2]={
                {mc={1,1},r={p={{p6663=1400,index=1},{p6885=1,index=2},{p419=5,index=3},{p6620=5,index=4},{p5449=10,index=5},{p5920=300,index=6}}}},
                {mc={2,3},r={p={{p6663=1200,index=1},{p6885=1,index=2},{p419=3,index=3},{p6620=3,index=4},{p5449=8,index=5},{p5920=200,index=6}}}},
                {mc={4,5},r={p={{p6663=1170,index=1},{p6885=1,index=2},{p419=2,index=3},{p6620=1,index=4},{p5449=8,index=5},{p5920=200,index=6}}}},
                {mc={6,10},r={p={{p6663=980,index=1},{p419=1,index=2},{p5920=200,index=3},{p5919=1500,index=4}}}},
                {mc={11,20},r={p={{p6663=700,index=1},{p6480=1,index=2},{p5920=150,index=3},{p5919=1000,index=4}}}},
                {mc={21,30},r={p={{p6663=560,index=1},{p418=3,index=2},{p5920=120,index=3},{p5919=800,index=4}}}},
                {mc={31,50},r={p={{p6663=420,index=1},{p418=1,index=2},{p5920=100,index=3},{p5919=500,index=4}}}},
                {mc={51,100},r={p={{p6663=336,index=1},{p5920=80,index=2},{p5919=400,index=3}}}},
                {mc={101,200},r={p={{p6663=280,index=1},{p5920=60,index=2},{p5919=300,index=3}}}},
                {mc={201,999999},r={p={{p6663=140,index=1},{p5920=50,index=2},{p5919=150,index=3}}}},
            },
            [3]={
                {mc={1,1},r={p={{p6663=1400,index=1},{p55=2,index=2},{p6620=5,index=3},{p8010=100,index=4},{p5752=10,index=5},{p5449=5,index=6}}}},
                {mc={2,3},r={p={{p6663=1200,index=1},{p55=1,index=2},{p6620=3,index=3},{p8010=80,index=4},{p5752=8,index=5},{p5449=3,index=6}}}},
                {mc={4,5},r={p={{p6663=1170,index=1},{p419=2,index=2},{p6620=1,index=3},{p8010=60,index=4},{p5752=8,index=5},{p5449=3,index=6}}}},
                {mc={6,10},r={p={{p6663=980,index=1},{p419=1,index=2},{p8010=40,index=3},{p5752=5,index=4},{p5449=1,index=5},{p5920=120,index=6}}}},
                {mc={11,20},r={p={{p6663=700,index=1},{p6480=1,index=2},{p8010=30,index=3},{p5752=3,index=4},{p5920=100,index=5},{p5919=800,index=6}}}},
                {mc={21,50},r={p={{p6663=560,index=1},{p418=3,index=2},{p8010=20,index=3},{p5751=1000,index=4},{p5920=80,index=5},{p5919=600,index=6}}}},
                {mc={51,100},r={p={{p6663=420,index=1},{p418=1,index=2},{p8010=10,index=3},{p5751=800,index=4},{p5920=60,index=5},{p5919=400,index=6}}}},
                {mc={101,200},r={p={{p6663=336,index=1},{p5751=800,index=2},{p5920=50,index=3},{p5919=300,index=4}}}},
                {mc={201,500},r={p={{p6663=280,index=1},{p5751=600,index=2},{p5919=300,index=3}}}},
                {mc={501,999999},r={p={{p6663=140,index=1},{p5751=500,index=2},{p5919=200,index=3}}}},
            },
        },
        --礼包(jf-任务积分到达num分,前端显示折扣数为后RMB/折扣前RMB）
        -- index : 
        -- chargeTypeCN : 国内购买方式（1=直购，2=消耗钻石）
        -- chargeCN : 国内档位
        -- chargeTypeGEM : 德国购买方式（1=直购，2=消耗钻石）
        -- chargeGEM : 德国档位
        -- max : 限购次数
        -- enum : 拥有折扣次数（0-不展示，1-展示；6号宝箱固定展示宝箱内首个道具）
        -- tj : 任务参数（折扣卷获取条件）
        -- value : 任务参数
        -- pool : 定制池
        -- poolG : 定制池（德国）
        th={
            [1]={
                {index=1,chargeTypeCN=1,chargeCN={8,7},chargeTypeGEM=1,chargeGEM={8,1},max=3,enum=1,tj="jf",value=350,pool={1,2},poolG={15,16}},
                {index=2,chargeTypeCN=1,chargeCN={11,10},chargeTypeGEM=1,chargeGEM={2,9},max=3,enum=1,tj="jf",value=500,pool={3,4,5},poolG={3,4,5}},
                {index=3,chargeTypeCN=1,chargeCN={14,13},chargeTypeGEM=1,chargeGEM={3,7},max=3,enum=1,tj="jf",value=750,pool={6,7,8},poolG={6,7,8}},
                {index=4,chargeTypeCN=1,chargeCN={17,16},chargeTypeGEM=1,chargeGEM={4,3},max=3,enum=1,tj="jf",value=1000,pool={9,10,11},poolG={9,10,11}},
                {index=5,chargeTypeCN=1,chargeCN={21},chargeTypeGEM=1,chargeGEM={6},max=2,enum=0,pool={12,13,14},poolG={12,13,14}},
            },
            [2]={
                {index=1,chargeTypeCN=1,chargeCN={8,7},chargeTypeGEM=1,chargeGEM={8,1},max=3,enum=1,tj="jf",value=350,pool={17,18},poolG={31,32}},
                {index=2,chargeTypeCN=1,chargeCN={11,10},chargeTypeGEM=1,chargeGEM={2,9},max=3,enum=1,tj="jf",value=500,pool={19,20,21},poolG={19,20,21}},
                {index=3,chargeTypeCN=1,chargeCN={14,13},chargeTypeGEM=1,chargeGEM={3,7},max=3,enum=1,tj="jf",value=750,pool={22,23,24},poolG={22,23,24}},
                {index=4,chargeTypeCN=1,chargeCN={17,16},chargeTypeGEM=1,chargeGEM={4,3},max=3,enum=1,tj="jf",value=1000,pool={25,26,27},poolG={25,26,27}},
                {index=5,chargeTypeCN=1,chargeCN={21},chargeTypeGEM=1,chargeGEM={6},max=2,enum=0,pool={28,29,30},poolG={28,29,30}},
            },
            [3]={
                {index=1,chargeTypeCN=1,chargeCN={8,7},chargeTypeGEM=1,chargeGEM={8,1},max=3,enum=1,tj="jf",value=350,pool={33,34},poolG={47,48}},
                {index=2,chargeTypeCN=1,chargeCN={11,10},chargeTypeGEM=1,chargeGEM={2,9},max=3,enum=1,tj="jf",value=500,pool={35,36,37},poolG={35,36,37}},
                {index=3,chargeTypeCN=1,chargeCN={14,13},chargeTypeGEM=1,chargeGEM={3,7},max=3,enum=1,tj="jf",value=750,pool={38,39,40},poolG={38,39,40}},
                {index=4,chargeTypeCN=1,chargeCN={17,16},chargeTypeGEM=1,chargeGEM={4,3},max=3,enum=1,tj="jf",value=1000,pool={41,42,43},poolG={41,42,43}},
                {index=5,chargeTypeCN=1,chargeCN={21},chargeTypeGEM=1,chargeGEM={6},max=2,enum=0,pool={44,45,46},poolG={44,45,46}},
            },
        },
        --礼包定制池
        -- num : 可选道具数量
        -- res : 是否可重复选择(0-否，1-是)
        -- prop : 选择内容
        pool1={
            [1]={num=1,res=0,prop={p={{p5955=10,index=1},{p5752=2,index=2},{p5751=800,index=3}}}},
            [2]={num=1,res=0,prop={p={{p20=5,index=1},{p19=20,index=2}},tac={{exp=1000,index=3}}}},
            [3]={num=1,res=0,prop={p={{p5955=25,index=1},{p6155=1,index=2},{p5752=5,index=3},{p5751=2000,index=4}}}},
            [4]={num=1,res=0,prop={p={{p393=20,index=1},{p394=20,index=2},{p395=20,index=3},{p396=20,index=4},{p6333=2,index=5}}}},
            [5]={num=1,res=0,prop={p={{p20=30,index=1},{p19=100,index=2}},tac={{exp=5000,index=3}}}},
            [6]={num=1,res=0,prop={p={{p6155=3,index=1},{p5953=50,index=2},{p5752=15,index=3},{p5751=6000,index=4}}}},
            [7]={num=1,res=0,prop={p={{p393=120,index=1},{p394=120,index=2},{p395=120,index=3},{p396=120,index=4},{p6333=10,index=5}}}},
            [8]={num=1,res=0,prop={p={{p20=100,index=1},{p3302=20,index=2},{p19=350,index=3}},tac={{exp=20000,index=4}}}},
            [9]={num=1,res=0,prop={p={{p5644=1,index=1},{p5639=2,index=2},{p5861=100,index=3},{p5752=45,index=4}}}},
            [10]={num=1,res=0,prop={p={{p393=240,index=1},{p394=240,index=2},{p395=240,index=3},{p396=240,index=4},{p6333=20,index=5}}}},
            [11]={num=1,res=0,prop={p={{p20=250,index=1},{p3303=5,index=2},{p3302=50,index=3},{p19=900,index=4},{p5751=8000,index=6}},tac={{exp=50000,index=5}}}},
            [12]={num=1,res=0,prop={p={{p6726=2,index=1},{p6723=3,index=2},{p6720=4,index=3},{p5704=5,index=4},{p5719=5,index=5},{p5644=5,index=6},{p5639=10,index=7}}}},
            [13]={num=1,res=0,prop={p={{p5752=20,index=1},{p393=720,index=2},{p394=720,index=3},{p395=720,index=4},{p396=720,index=5},{p6333=60,index=6}}}},
            [14]={num=1,res=0,prop={p={{p20=1000,index=1},{p3303=20,index=2},{p3302=200,index=3},{p19=3500,index=4},{p5751=32000,index=6}},tac={{exp=200000,index=5}}}},
            [15]={num=1,res=0,prop={p={{p5955=25,index=1},{p5752=5,index=2},{p5751=2000,index=3}}}},
            [16]={num=1,res=0,prop={p={{p20=10,index=1},{p19=40,index=2}},tac={{exp=2000,index=3}}}},
            [17]={num=1,res=0,prop={p={{p5449=1,index=1}},wardirect={{c1=50,index=2},{c2=50,index=3},{c3=50,index=4}}}},
            [18]={num=1,res=0,prop={p={{p5955=5,index=1}},wardirect={{b1=350,index=2},{b2=200,index=3},{b3=120,index=4}}}},
            [19]={num=1,res=0,prop={p={{p5449=3,index=1}},wardirect={{c1=150,index=2},{c2=150,index=3},{c3=150,index=4}}}},
            [20]={num=1,res=0,prop={p={{p5955=15,index=1}},wardirect={{b1=1050,index=2},{b2=600,index=3},{b3=380,index=4}}}},
            [21]={num=1,res=0,prop={p={{p393=25,index=1},{p394=25,index=2},{p395=25,index=3},{p396=25,index=4},{p6333=2,index=5}}}},
            [22]={num=1,res=0,prop={p={{p5449=10,index=1}},wardirect={{c1=500,index=2},{c2=500,index=3},{c3=500,index=4}}}},
            [23]={num=1,res=0,prop={p={{p5953=30,index=1}},wardirect={{b1=3000,index=2},{b2=1800,index=3},{b3=1100,index=4}}}},
            [24]={num=1,res=0,prop={p={{p393=120,index=1},{p394=120,index=2},{p395=120,index=3},{p396=120,index=4},{p6333=10,index=5}}}},
            [25]={num=1,res=0,prop={p={{p5449=25,index=1}},wardirect={{c1=1250,index=2},{c2=1250,index=3},{c3=1250,index=4}}}},
            [26]={num=1,res=0,prop={p={{p5861=50,index=1}},wardirect={{b1=7500,index=2},{b2=4500,index=3},{b3=2800,index=4}}}},
            [27]={num=1,res=0,prop={p={{p393=240,index=1},{p394=240,index=2},{p395=240,index=3},{p396=240,index=4},{p6333=20,index=5}}}},
            [28]={num=1,res=0,prop={p={{p5449=100,index=1}},wardirect={{c1=5000,index=2},{c2=5000,index=3},{c3=5000,index=4}}}},
            [29]={num=1,res=0,prop={p={{p5861=200,index=1}},wardirect={{b1=30000,index=2},{b2=18000,index=3},{b3=11200,index=4}}}},
            [30]={num=1,res=0,prop={p={{p393=720,index=1},{p394=720,index=2},{p395=720,index=3},{p396=720,index=4},{p6333=60,index=5}}}},
            [31]={num=1,res=0,prop={p={{p5449=2,index=1}},wardirect={{c1=100,index=2},{c2=100,index=3},{c3=100,index=4}}}},
            [32]={num=1,res=0,prop={p={{p5955=10,index=1}},wardirect={{b1=700,index=2},{b2=400,index=3},{b3=250,index=4}}}},
            [33]={num=1,res=0,prop={p={{p5955=5,index=1},{p5752=1,index=2},{p5449=1,index=3}}}},
            [34]={num=1,res=0,prop={p={{p5919=125,index=1},{p5920=25,index=2},{p5751=400,index=4}},wardirect={{r1=50,index=3}},tac={{exp=2500,index=5}}}},
            [35]={num=1,res=0,prop={p={{p5955=25,index=1},{p5752=5,index=2},{p5449=3,index=3}}}},
            [36]={num=1,res=0,prop={p={{p5919=375,index=1},{p5920=75,index=2},{p5751=1200,index=3}},tac={{exp=7500,index=4}}}},
            [37]={num=1,res=0,prop={p={{p393=24,index=1},{p394=24,index=2},{p395=24,index=3},{p396=24,index=4},{p6333=2,index=5}}}},
            [38]={num=1,res=0,prop={p={{p6155=3,index=1},{p5953=50,index=2},{p5752=15,index=3},{p5449=10,index=4}}}},
            [39]={num=1,res=0,prop={p={{p5919=1500,index=1},{p5920=300,index=2},{p5751=5000,index=3}},tac={{exp=30000,index=4}}}},
            [40]={num=1,res=0,prop={p={{p393=120,index=1},{p394=120,index=2},{p395=120,index=3},{p396=120,index=4},{p6333=10,index=5}}}},
            [41]={num=1,res=0,prop={p={{p5644=1,index=1},{p5639=2,index=2},{p5752=40,index=3},{p5449=25,index=4},{p5861=90,index=5}}}},
            [42]={num=1,res=0,prop={p={{p5919=2500,index=1},{p5920=500,index=2},{p5751=8000,index=3}},tac={{exp=50000,index=4}}}},
            [43]={num=1,res=0,prop={p={{p393=240,index=1},{p394=240,index=2},{p395=240,index=3},{p396=240,index=4},{p6333=20,index=5}}}},
            [44]={num=1,res=0,prop={p={{p6726=2,index=1},{p6723=3,index=2},{p6720=4,index=3},{p5704=5,index=4},{p5719=5,index=5},{p5644=5,index=6},{p5639=10,index=7}}}},
            [45]={num=1,res=0,prop={p={{p5449=40,index=1},{p5919=7500,index=2},{p5920=1500,index=3},{p5751=24000,index=4}},tac={{exp=150000,index=5}}}},
            [46]={num=1,res=0,prop={p={{p393=720,index=1},{p394=720,index=2},{p395=720,index=3},{p396=720,index=4},{p6333=60,index=5}}}},
            [47]={num=1,res=0,prop={p={{p5955=15,index=1},{p5752=3,index=2},{p5449=2,index=3}}}},
            [48]={num=1,res=0,prop={p={{p5919=250,index=1},{p5920=50,index=2},{p5751=800,index=3}},tac={{exp=5000,index=4}}}},
        },
        --兑换商店商品
        -- id : 
        -- type : 消耗类型（1-历练币，2-金币）
        -- dj : 消耗道具
        -- db : 价格
        -- max : 限购次数
        -- rank : 限购条件（积分排行榜名次在rank以内含rank，若没有排名限制，则填0）
        -- warTech : 解锁兑换需要天梯科技对应科技id（不填表示初始就存在，与天梯科技无关）
        -- r : 奖励
        sp={
            {id=1,type=1,dj="p6663",db=999,max=3,rank=50,r={p={{p6618=1,index=1}}}},
            {id=2,type=1,dj="p6663",db=320,max=5,rank=100,r={p={{p230=1,index=1}}}},
            {id=3,type=1,dj="p6663",db=99,max=1,rank=200,r={p={{p6888=1,index=1}}}},
            {id=4,type=1,dj="p6663",db=99,max=1,rank=200,r={p={{p6889=1,index=1}}}},
            {id=5,type=1,dj="p6663",db=2250,max=2,rank=200,r={p={{p6726=1,index=1}}}},
            {id=6,type=1,dj="p6663",db=1800,max=2,rank=200,r={p={{p6723=1,index=1}}}},
            {id=7,type=1,dj="p6663",db=1350,max=2,rank=200,r={p={{p6720=1,index=1}}}},
            {id=8,type=1,dj="p6663",db=1100,max=5,rank=200,r={p={{p5749=1,index=1}}}},
            {id=9,type=1,dj="p6663",db=1100,max=5,rank=200,r={p={{p5734=1,index=1}}}},
            {id=10,type=1,dj="p6663",db=1100,max=5,rank=200,r={p={{p5719=1,index=1}}}},
            {id=11,type=1,dj="p6663",db=1030,max=5,rank=200,r={p={{p5704=1,index=1}}}},
            {id=12,type=1,dj="p6663",db=1030,max=5,rank=200,r={p={{p5689=1,index=1}}}},
            {id=13,type=1,dj="p6663",db=1030,max=5,rank=200,r={p={{p5674=1,index=1}}}},
            {id=14,type=1,dj="p6663",db=1000,max=5,rank=200,r={p={{p5644=1,index=1}}}},
            {id=15,type=1,dj="p6663",db=500,max=5,rank=200,r={p={{p5639=1,index=1}}}},
            {id=16,type=1,dj="p6663",db=140,max=10,rank=200,warTech="t2002",r={p={{p8010=5,index=1}}}},
            {id=17,type=1,dj="p6663",db=60,max=40,rank=200,warTech="t2002",r={p={{p8011=10,index=1}}}},
            {id=18,type=1,dj="p6663",db=20,max=20,rank=0,r={p={{p5752=1,index=1}}}},
            {id=19,type=1,dj="p6663",db=36,max=20,rank=0,r={p={{p5449=1,index=1}}}},
            {id=20,type=1,dj="p6663",db=20,max=100,rank=0,r={p={{p5919=100,index=1}}}},
            {id=21,type=1,dj="p6663",db=10,max=100,rank=0,r={p={{p5920=10,index=1}}}},
            {id=22,type=1,dj="p6663",db=10,max=999,rank=0,r={p={{p5751=200,index=1}}}},
            {id=23,type=1,dj="p6663",db=10,max=999,rank=0,r={tac={{exp=1000,index=1}}}},
            {id=24,type=1,dj="p6663",db=1,max=999,rank=0,r={wardirect={{r1=2,index=1}}}},
        },
    },
    [4]={
        --备注
        --主题持续时间，活动开启时开始计算；主题任务持续时间、竞技场主题持续时间、竞技排行榜周期持续时间由该字段控制
        --主题持续时间到期后，活动主题刷新切换至一下主题，由生效系统切换时间字段控制切换至，最后一个主题持续至活动结束；主题刷新后，任务组及进度奖励更换，竞技场生效系统更换，竞技排行榜结算，挑战次数重置
        --积分找回持续时间，改字段只控制允许积分找回的时间段，不涉及奖励找回
        
        --活动类型
        _activeCfg=true,
        
        --活动排序id
        sortId=233,
        
        --活动类型
        type=1,
        
        --活动预告时间
        yg=86400,
        
        --活动开启天数
        kf=8,
        
        --是否可选择主题（1可选，0不可选）
        kx=1,
        
        --玩家参与等级限制
        lv=65,
        
        --积分排行榜积分限制（上榜门槛）
        Jk=1000,
        
        --竞技排行榜积分限制（上榜门槛）
        mk=1000,
        
        --兑换商店开启时间点（从活动开始时计算；商店开启时间点前，玩家仅可预览商店）
        skq=172800,
        
        --兑换商店兑换时间（秒，从兑换商店开启时计算；期间内玩家可自有兑换商品）
        dh=518400,
        
        --初始挑战次数
        tz=10,
        
        --每恢复一次挑战次数所需时间（秒）
        hf=7200,
        
        --购买挑战次数上限
        gm=-1,
        
        --单次购买挑战次数
        atz=5,
        
        --购买挑战次数价格
        mtz={100,300,500,800,1100,1500},
        
        --换一批CD时间（单位：秒）
        hyp=5,
        
        --带兵基数
        dbl=1000,
        
        --兑兵比例（1：x）填入值为x
        exchange=200,
        
        --可上阵最低等级战舰
        troopLevel=5.5,
        
        --单次匹配对手数量
        pp=5,
        
        --初始积分
        initScore=1000,
        
        --奖励预览
        -- zt : 主题
        -- r : 奖励
        yl={
            {zt={1},r={p={{p6952=0,index=1},{p6954=0,index=2},{p419=0,index=3},{p6620=0,index=4},{p5861=0,index=5},{p6663=0,index=6},{p4002=0,index=7},{p5456=0,index=8},{p5458=0,index=9}}}},
            {zt={2},r={p={{p6953=0,index=1},{p6955=0,index=2},{p419=0,index=3},{p6620=0,index=4},{p5861=0,index=5},{p6663=0,index=6},{p6008=0,index=7},{p5235=0,index=8}}}},
            {zt={3},r={p={{p55=0,index=1},{p6620=0,index=2},{p5861=0,index=3},{p6663=0,index=4},{p6065=0,index=5}}}},
        },
        --本期生效系统（1=海兵方阵，2=异星科技，3=异星武器+宝石，4=异星战略,5=组件，6=战争指挥部,7=超级装备+装备科技，8=指挥官徽章）
        -- id : 生效系统
        -- r : 选择奖励
        ti={
            {id={7},r={p={{p5457=25,index=1}}}},
            {id={8},r={p={{p5234=15,index=1}}}},
            {id={7,8},r={p={{p20=20,index=1}}}},
        },
        --任务排序（仅前端数据统计使用）
        rwg={
            [1]={"lt1","lt2","lt3","lt4"},
            [2]={"lt1","lt2","lt3","lt4"},
            [3]={"lt1","lt2","lt3","lt4"},
        },
        
        --历练任务（lt1=在本主题下挑战x次；lt2=在本主题下累计胜利x次；lt3=在本主题下连续胜利x次；lt4=在本主题下购买x次任意特惠礼包）
        -- num : 参数1
        -- value2 : 参数2（特殊任务会包含2个参数)
        -- xj : 推荐星级
        -- zt : 主题图（icon1-竞技场任务主题图，icon2-坦克兵种任务主题图，icon3-通用任务主题图，icon4-付费任务主题图）
        -- point : 积分
        -- r : 奖励
        rw={
            [1]={
                lt1={
                    {num=1,xj=1,zt="icon1",point=5,r={p={{p6663=8,index=2},{p5457=2,index=3}},lldj={{j1=5,index=1}}}},
                    {num=3,xj=1,zt="icon1",point=10,r={p={{p6663=8,index=2},{p5457=2,index=3}},lldj={{j1=10,index=1}}}},
                    {num=5,xj=1,zt="icon1",point=15,r={p={{p6663=8,index=2},{p5457=2,index=3}},lldj={{j1=15,index=1}}}},
                    {num=10,xj=2,zt="icon1",point=20,r={p={{p6663=10,index=2},{p5457=3,index=3}},lldj={{j1=20,index=1}}}},
                    {num=15,xj=2,zt="icon1",point=25,r={p={{p6663=15,index=2},{p5457=3,index=3}},lldj={{j1=25,index=1}}}},
                    {num=20,xj=2,zt="icon1",point=30,r={p={{p6663=18,index=2},{p5457=3,index=3}},lldj={{j1=30,index=1}}}},
                    {num=25,xj=3,zt="icon1",point=35,r={p={{p6663=20,index=2},{p5457=5,index=3}},lldj={{j1=35,index=1}}}},
                    {num=30,xj=3,zt="icon1",point=40,r={p={{p6663=20,index=2},{p5457=5,index=3}},lldj={{j1=40,index=1}}}},
                    {num=40,xj=3,zt="icon1",point=45,r={p={{p6663=22,index=2},{p5457=5,index=3}},lldj={{j1=45,index=1}}}},
                    {num=50,xj=3,zt="icon1",point=50,r={p={{p6663=22,index=2},{p5457=5,index=3}},lldj={{j1=50,index=1}}}},
                },
                lt2={
                    {num=1,xj=2,zt="icon2",point=5,r={p={{p6663=8,index=2},{p5457=2,index=3}},lldj={{j1=5,index=1}}}},
                    {num=2,xj=2,zt="icon2",point=10,r={p={{p6663=8,index=2},{p5457=2,index=3}},lldj={{j1=10,index=1}}}},
                    {num=3,xj=2,zt="icon2",point=15,r={p={{p6663=8,index=2},{p5457=2,index=3}},lldj={{j1=15,index=1}}}},
                    {num=5,xj=3,zt="icon2",point=20,r={p={{p6663=10,index=2},{p5457=3,index=3}},lldj={{j1=20,index=1}}}},
                    {num=8,xj=3,zt="icon2",point=25,r={p={{p6663=15,index=2},{p5457=3,index=3}},lldj={{j1=25,index=1}}}},
                    {num=10,xj=3,zt="icon2",point=30,r={p={{p6663=18,index=2},{p5457=3,index=3}},lldj={{j1=30,index=1}}}},
                    {num=15,xj=4,zt="icon2",point=35,r={p={{p6663=20,index=2},{p5457=5,index=3}},lldj={{j1=35,index=1}}}},
                    {num=20,xj=4,zt="icon2",point=40,r={p={{p6663=20,index=2},{p5457=5,index=3}},lldj={{j1=40,index=1}}}},
                    {num=25,xj=4,zt="icon2",point=45,r={p={{p6663=22,index=2},{p5457=5,index=3}},lldj={{j1=45,index=1}}}},
                    {num=30,xj=4,zt="icon2",point=50,r={p={{p6663=22,index=2},{p5457=5,index=3}},lldj={{j1=50,index=1}}}},
                },
                lt3={
                    {num=1,xj=3,zt="icon3",point=20,r={p={{p6663=12,index=2},{p5455=5,index=3}},lldj={{j1=20,index=1}}}},
                    {num=2,xj=3,zt="icon3",point=20,r={p={{p6663=12,index=2},{p5455=5,index=3}},lldj={{j1=20,index=1}}}},
                    {num=3,xj=4,zt="icon3",point=20,r={p={{p6663=12,index=2},{p5455=5,index=3}},lldj={{j1=20,index=1}}}},
                    {num=5,xj=4,zt="icon3",point=40,r={p={{p6663=18,index=2},{p5455=5,index=3}},lldj={{j1=40,index=1}}}},
                    {num=8,xj=5,zt="icon3",point=60,r={p={{p6663=22,index=2},{p5455=5,index=3}},lldj={{j1=60,index=1}}}},
                    {num=10,xj=5,zt="icon3",point=40,r={p={{p6663=30,index=2},{p5455=5,index=3}},lldj={{j1=40,index=1}}}},
                },
                lt4={
                    {num=1,xj=5,zt="icon4",point=100,r={p={{p6663=15,index=2},{p5955=5,index=3}},lldj={{j1=100,index=1}}}},
                    {num=2,xj=5,zt="icon4",point=100,r={p={{p6663=15,index=2},{p5953=5,index=3}},lldj={{j1=100,index=1}}}},
                    {num=3,xj=5,zt="icon4",point=100,r={p={{p6663=15,index=2},{p5953=5,index=3}},lldj={{j1=100,index=1}}}},
                    {num=4,xj=5,zt="icon4",point=100,r={p={{p6663=15,index=2},{p5953=5,index=3}},lldj={{j1=100,index=1}}}},
                    {num=6,xj=5,zt="icon4",point=100,r={p={{p6663=30,index=2},{p5861=10,index=3}},lldj={{j1=100,index=1}}}},
                    {num=8,xj=5,zt="icon4",point=100,r={p={{p6663=30,index=2},{p5861=10,index=3}},lldj={{j1=100,index=1}}}},
                    {num=10,xj=5,zt="icon4",point=100,r={p={{p6663=30,index=2},{p5861=10,index=3}},lldj={{j1=100,index=1}}}},
                },
            },
            [2]={
                lt1={
                    {num=1,xj=1,zt="icon1",point=5,r={p={{p6663=8,index=2}},lldj={{j1=5,index=1}},badge={{exp=150,index=3}}}},
                    {num=3,xj=1,zt="icon1",point=10,r={p={{p6663=8,index=2}},lldj={{j1=10,index=1}},badge={{exp=150,index=3}}}},
                    {num=5,xj=1,zt="icon1",point=15,r={p={{p6663=8,index=2}},lldj={{j1=15,index=1}},badge={{exp=150,index=3}}}},
                    {num=10,xj=2,zt="icon1",point=20,r={p={{p6663=10,index=2}},lldj={{j1=20,index=1}},badge={{exp=200,index=3}}}},
                    {num=15,xj=2,zt="icon1",point=25,r={p={{p6663=15,index=2}},lldj={{j1=25,index=1}},badge={{exp=200,index=3}}}},
                    {num=20,xj=2,zt="icon1",point=30,r={p={{p6663=18,index=2}},lldj={{j1=30,index=1}},badge={{exp=200,index=3}}}},
                    {num=25,xj=3,zt="icon1",point=35,r={p={{p6663=20,index=2}},lldj={{j1=35,index=1}},badge={{exp=300,index=3}}}},
                    {num=30,xj=3,zt="icon1",point=40,r={p={{p6663=20,index=2}},lldj={{j1=40,index=1}},badge={{exp=300,index=3}}}},
                    {num=40,xj=3,zt="icon1",point=45,r={p={{p6663=22,index=2}},lldj={{j1=45,index=1}},badge={{exp=300,index=3}}}},
                    {num=50,xj=3,zt="icon1",point=50,r={p={{p6663=22,index=2}},lldj={{j1=50,index=1}},badge={{exp=300,index=3}}}},
                },
                lt2={
                    {num=1,xj=2,zt="icon2",point=5,r={p={{p6663=8,index=2}},lldj={{j1=5,index=1}},badge={{exp=150,index=3}}}},
                    {num=2,xj=2,zt="icon2",point=10,r={p={{p6663=8,index=2}},lldj={{j1=10,index=1}},badge={{exp=150,index=3}}}},
                    {num=3,xj=2,zt="icon2",point=15,r={p={{p6663=8,index=2}},lldj={{j1=15,index=1}},badge={{exp=150,index=3}}}},
                    {num=5,xj=3,zt="icon2",point=20,r={p={{p6663=10,index=2}},lldj={{j1=20,index=1}},badge={{exp=200,index=3}}}},
                    {num=8,xj=3,zt="icon2",point=25,r={p={{p6663=15,index=2}},lldj={{j1=25,index=1}},badge={{exp=200,index=3}}}},
                    {num=10,xj=3,zt="icon2",point=30,r={p={{p6663=18,index=2}},lldj={{j1=30,index=1}},badge={{exp=200,index=3}}}},
                    {num=15,xj=4,zt="icon2",point=35,r={p={{p6663=20,index=2}},lldj={{j1=35,index=1}},badge={{exp=300,index=3}}}},
                    {num=20,xj=4,zt="icon2",point=40,r={p={{p6663=20,index=2}},lldj={{j1=40,index=1}},badge={{exp=300,index=3}}}},
                    {num=25,xj=4,zt="icon2",point=45,r={p={{p6663=22,index=2}},lldj={{j1=45,index=1}},badge={{exp=300,index=3}}}},
                    {num=30,xj=4,zt="icon2",point=50,r={p={{p6663=22,index=2}},lldj={{j1=50,index=1}},badge={{exp=300,index=3}}}},
                },
                lt3={
                    {num=1,xj=3,zt="icon3",point=20,r={p={{p6663=12,index=2},{p5234=2,index=3}},lldj={{j1=20,index=1}}}},
                    {num=2,xj=3,zt="icon3",point=20,r={p={{p6663=12,index=2},{p5234=2,index=3}},lldj={{j1=20,index=1}}}},
                    {num=3,xj=4,zt="icon3",point=20,r={p={{p6663=12,index=2},{p5234=2,index=3}},lldj={{j1=20,index=1}}}},
                    {num=5,xj=4,zt="icon3",point=40,r={p={{p6663=18,index=2},{p5234=2,index=3}},lldj={{j1=40,index=1}}}},
                    {num=8,xj=5,zt="icon3",point=60,r={p={{p6663=22,index=2},{p5234=3,index=3}},lldj={{j1=60,index=1}}}},
                    {num=10,xj=5,zt="icon3",point=40,r={p={{p6663=30,index=2},{p5234=3,index=3}},lldj={{j1=40,index=1}}}},
                },
                lt4={
                    {num=1,xj=5,zt="icon4",point=100,r={p={{p6663=15,index=2},{p5955=5,index=3}},lldj={{j1=100,index=1}}}},
                    {num=2,xj=5,zt="icon4",point=100,r={p={{p6663=15,index=2},{p5953=5,index=3}},lldj={{j1=100,index=1}}}},
                    {num=3,xj=5,zt="icon4",point=100,r={p={{p6663=15,index=2},{p5953=5,index=3}},lldj={{j1=100,index=1}}}},
                    {num=4,xj=5,zt="icon4",point=100,r={p={{p6663=15,index=2},{p5953=5,index=3}},lldj={{j1=100,index=1}}}},
                    {num=6,xj=5,zt="icon4",point=100,r={p={{p6663=30,index=2},{p5861=10,index=3}},lldj={{j1=100,index=1}}}},
                    {num=8,xj=5,zt="icon4",point=100,r={p={{p6663=30,index=2},{p5861=10,index=3}},lldj={{j1=100,index=1}}}},
                    {num=10,xj=5,zt="icon4",point=100,r={p={{p6663=30,index=2},{p5861=10,index=3}},lldj={{j1=100,index=1}}}},
                },
            },
            [3]={
                lt1={
                    {num=1,xj=1,zt="icon1",point=5,r={p={{p6663=8,index=2},{p5935=1,index=3}},lldj={{j1=5,index=1}}}},
                    {num=3,xj=1,zt="icon1",point=10,r={p={{p6663=8,index=2},{p5935=1,index=3}},lldj={{j1=10,index=1}}}},
                    {num=5,xj=1,zt="icon1",point=15,r={p={{p6663=8,index=2},{p5935=1,index=3}},lldj={{j1=15,index=1}}}},
                    {num=10,xj=2,zt="icon1",point=20,r={p={{p6663=10,index=2},{p5935=1,index=3},{p6065=2,index=4}},lldj={{j1=20,index=1}}}},
                    {num=15,xj=2,zt="icon1",point=25,r={p={{p6663=15,index=2},{p5935=1,index=3},{p6065=2,index=4}},lldj={{j1=25,index=1}}}},
                    {num=20,xj=2,zt="icon1",point=30,r={p={{p6663=18,index=2},{p5935=1,index=3},{p6065=2,index=4}},lldj={{j1=30,index=1}}}},
                    {num=25,xj=3,zt="icon1",point=35,r={p={{p6663=20,index=2},{p5954=1,index=3},{p6065=3,index=4}},lldj={{j1=35,index=1}}}},
                    {num=30,xj=3,zt="icon1",point=40,r={p={{p6663=20,index=2},{p5954=1,index=3},{p6065=4,index=4}},lldj={{j1=40,index=1}}}},
                    {num=40,xj=3,zt="icon1",point=45,r={p={{p6663=22,index=2},{p5954=1,index=3},{p6065=5,index=4}},lldj={{j1=45,index=1}}}},
                    {num=50,xj=3,zt="icon1",point=50,r={p={{p6663=22,index=2},{p5954=1,index=3},{p6065=5,index=4}},lldj={{j1=50,index=1}}}},
                },
                lt2={
                    {num=1,xj=2,zt="icon2",point=5,r={p={{p6663=8,index=2},{p5935=1,index=3}},lldj={{j1=5,index=1}}}},
                    {num=2,xj=2,zt="icon2",point=10,r={p={{p6663=8,index=2},{p5935=1,index=3}},lldj={{j1=10,index=1}}}},
                    {num=3,xj=2,zt="icon2",point=15,r={p={{p6663=8,index=2},{p5935=1,index=3}},lldj={{j1=15,index=1}}}},
                    {num=5,xj=3,zt="icon2",point=20,r={p={{p6663=10,index=2},{p5935=1,index=3},{p6065=2,index=4}},lldj={{j1=20,index=1}}}},
                    {num=8,xj=3,zt="icon2",point=25,r={p={{p6663=15,index=2},{p5935=1,index=3},{p6065=2,index=4}},lldj={{j1=25,index=1}}}},
                    {num=10,xj=3,zt="icon2",point=30,r={p={{p6663=18,index=2},{p5935=1,index=3},{p6065=2,index=4}},lldj={{j1=30,index=1}}}},
                    {num=15,xj=4,zt="icon2",point=35,r={p={{p6663=20,index=2},{p5954=1,index=3},{p6065=3,index=4}},lldj={{j1=35,index=1}}}},
                    {num=20,xj=4,zt="icon2",point=40,r={p={{p6663=20,index=2},{p5954=1,index=3},{p6065=4,index=4}},lldj={{j1=40,index=1}}}},
                    {num=25,xj=4,zt="icon2",point=45,r={p={{p6663=22,index=2},{p5954=1,index=3},{p6065=5,index=4}},lldj={{j1=45,index=1}}}},
                    {num=30,xj=4,zt="icon2",point=50,r={p={{p6663=22,index=2},{p5954=1,index=3},{p6065=5,index=4}},lldj={{j1=50,index=1}}}},
                },
                lt3={
                    {num=1,xj=3,zt="icon3",point=20,r={p={{p6663=12,index=2},{p5935=1,index=3},{p6065=2,index=4}},lldj={{j1=20,index=1}}}},
                    {num=2,xj=3,zt="icon3",point=20,r={p={{p6663=12,index=2},{p5935=1,index=3},{p6065=3,index=4}},lldj={{j1=20,index=1}}}},
                    {num=3,xj=4,zt="icon3",point=20,r={p={{p6663=12,index=2},{p5935=1,index=3},{p6065=4,index=4}},lldj={{j1=20,index=1}}}},
                    {num=5,xj=4,zt="icon3",point=40,r={p={{p6663=18,index=2},{p5954=1,index=3},{p6065=5,index=4}},lldj={{j1=40,index=1}}}},
                    {num=8,xj=5,zt="icon3",point=60,r={p={{p6663=22,index=2},{p5954=1,index=3},{p6065=5,index=4}},lldj={{j1=60,index=1}}}},
                    {num=10,xj=5,zt="icon3",point=40,r={p={{p6663=30,index=2},{p5954=2,index=3},{p6065=5,index=4}},lldj={{j1=40,index=1}}}},
                },
                lt4={
                    {num=1,xj=5,zt="icon4",point=100,r={p={{p6663=15,index=2},{p5955=5,index=3}},lldj={{j1=100,index=1}}}},
                    {num=2,xj=5,zt="icon4",point=100,r={p={{p6663=15,index=2},{p5953=5,index=3}},lldj={{j1=100,index=1}}}},
                    {num=3,xj=5,zt="icon4",point=100,r={p={{p6663=15,index=2},{p5953=5,index=3}},lldj={{j1=100,index=1}}}},
                    {num=4,xj=5,zt="icon4",point=100,r={p={{p6663=15,index=2},{p5953=5,index=3}},lldj={{j1=100,index=1}}}},
                    {num=6,xj=5,zt="icon4",point=100,r={p={{p6663=30,index=2},{p5861=10,index=3}},lldj={{j1=100,index=1}}}},
                    {num=8,xj=5,zt="icon4",point=100,r={p={{p6663=30,index=2},{p5861=10,index=3}},lldj={{j1=100,index=1}}}},
                    {num=10,xj=5,zt="icon4",point=100,r={p={{p6663=30,index=2},{p5861=10,index=3}},lldj={{j1=100,index=1}}}},
                },
            },
        },
        --进度奖励
        -- mb : 目标积分
        -- id : buff
        -- value : 加成值（百分比）
        -- zs : 是否展示首个道具
        -- r : 奖励
        jd={
            [1]={
                {mb=100,id="dmg",value=0.05,zs=0,r={p={{p6663=30,index=1},{p5456=5,index=2},{p4001=500,index=3}},lldj={{b1=1,index=4}}}},
                {mb=200,id="dmg",value=0.06,zs=0,r={p={{p6663=40,index=1},{p5456=5,index=2},{p8011=5,index=3},{p4001=1000,index=4}},lldj={{b2=1,index=5}}}},
                {mb=350,id="dmg",value=0.07,zs=1,r={p={{p6663=55,index=2},{p5456=5,index=3},{p8011=5,index=4},{p4001=1500,index=5}},lldj={{p1=1,index=1},{b3=1,index=6}}}},
                {mb=500,id="dmg",value=0.08,zs=1,r={p={{p6663=70,index=2},{p5456=5,index=3},{p8011=10,index=4},{p4001=2000,index=5}},lldj={{p2=1,index=1},{b4=1,index=6}}}},
                {mb=750,id="dmg",value=0.09,zs=1,r={p={{p6663=100,index=2},{p4002=1,index=3},{p5456=10,index=4},{p8011=10,index=5}},lldj={{p3=1,index=1},{b5=1,index=6}}}},
                {mb=1000,id="dmg",value=0.1,zs=1,r={p={{p6954=1,index=1},{p6663=120,index=3},{p4002=2,index=4},{p5456=20,index=5},{p8011=20,index=6}},lldj={{p4=1,index=2},{b6=1,index=7}}}},
            },
            [2]={
                {mb=100,id="dmg_reduce",value=0.05,zs=0,r={p={{p6663=30,index=1},{p5235=10,index=2}},badge={{exp=1000,index=3}},lldj={{b7=1,index=4}}}},
                {mb=200,id="dmg_reduce",value=0.06,zs=0,r={p={{p6663=40,index=1},{p6008=1,index=2},{p5235=10,index=3},{p8011=5,index=4}},lldj={{b8=1,index=5}}}},
                {mb=350,id="dmg_reduce",value=0.07,zs=1,r={p={{p6663=55,index=2},{p6008=2,index=3},{p5235=10,index=4},{p8011=5,index=5}},lldj={{p1=1,index=1},{b9=1,index=6}}}},
                {mb=500,id="dmg_reduce",value=0.08,zs=1,r={p={{p6663=70,index=2},{p6008=3,index=3},{p5235=15,index=4},{p8011=10,index=5}},lldj={{p2=1,index=1},{b10=1,index=6}}}},
                {mb=750,id="dmg_reduce",value=0.09,zs=1,r={p={{p6663=100,index=2},{p6008=4,index=3},{p5235=20,index=4},{p8011=10,index=5}},lldj={{p3=1,index=1},{b11=1,index=6}}}},
                {mb=1000,id="dmg_reduce",value=0.1,zs=1,r={p={{p6955=1,index=1},{p6663=120,index=3},{p6008=5,index=4},{p5235=20,index=5},{p8011=20,index=6}},lldj={{p4=1,index=2},{b12=1,index=7}}}},
            },
            [3]={
                {mb=100,zs=0,r={p={{p6663=30,index=1},{p6066=50,index=2},{p6331=5,index=3}}}},
                {mb=200,zs=0,r={p={{p6663=40,index=1},{p5955=10,index=2},{p8011=10,index=3},{p6066=60,index=4},{p6331=5,index=5}}}},
                {mb=350,zs=1,r={p={{p6663=55,index=2},{p5953=10,index=3},{p8011=10,index=4},{p6066=70,index=5},{p6333=10,index=6}},lldj={{p1=1,index=1}}}},
                {mb=500,zs=1,r={p={{p6663=70,index=2},{p5861=15,index=3},{p8011=20,index=4},{p6066=80,index=5},{p6333=10,index=6}},lldj={{p2=1,index=1}}}},
                {mb=750,zs=1,r={p={{p6663=100,index=2},{p5861=20,index=3},{p8011=20,index=4},{p6066=90,index=5},{p6333=15,index=6}},lldj={{p3=1,index=1}}}},
                {mb=1000,zs=1,r={p={{p6663=120,index=2},{p5861=25,index=3},{p8011=40,index=4},{p6066=100,index=5},{p6333=20,index=6}},lldj={{p4=1,index=1}}}},
            },
        },
        --前端buff参数展示输出
        itemValueTb={
            b100={0,0},
            b200={0,0},
            b1={1,0.05},
            b2={2,0.06},
            b3={3,0.07},
            b4={4,0.08},
            b5={5,0.09},
            b6={6,0.1},
            b7={1,0.05},
            b8={2,0.06},
            b9={3,0.07},
            b10={4,0.08},
            b11={5,0.09},
            b12={6,0.1},
            p1={cn={8,7},gem={8,1}},
            p2={cn={11,10},gem={2,9}},
            p3={cn={14,13},gem={3,7}},
            p4={cn={17,16},gem={4,3}},
        },
        
        --竞技场排行榜奖励(51及51名后的玩家均为统一档奖励）
        -- mc : 名次
        -- r : 奖励
        pre={
            [1]={
                {mc={1,1},r={p={{p6663=1400,index=1},{p6952=1,index=2},{p419=5,index=3},{p6620=5,index=4},{p4002=10,index=5},{p5458=50,index=6}}}},
                {mc={2,3},r={p={{p6663=1200,index=1},{p6952=1,index=2},{p419=3,index=3},{p6620=3,index=4},{p4002=8,index=5},{p5458=40,index=6}}}},
                {mc={4,5},r={p={{p6663=1170,index=1},{p6952=1,index=2},{p419=2,index=3},{p6620=1,index=4},{p4002=6,index=5},{p5458=30,index=6}}}},
                {mc={6,10},r={p={{p6663=980,index=1},{p419=1,index=2},{p4002=4,index=3},{p5458=20,index=4},{p4001=6000,index=5}}}},
                {mc={11,20},r={p={{p6663=700,index=1},{p6480=1,index=2},{p4002=3,index=3},{p5458=15,index=4},{p4001=5000,index=5}}}},
                {mc={21,30},r={p={{p6663=560,index=1},{p418=3,index=2},{p4002=2,index=3},{p5458=10,index=4},{p4001=4000,index=5}}}},
                {mc={31,50},r={p={{p6663=420,index=1},{p418=1,index=2},{p4002=1,index=3},{p5458=5,index=4},{p4001=3000,index=5}}}},
                {mc={51,100},r={p={{p6663=336,index=1},{p4002=1,index=2},{p5458=5,index=3},{p4001=2000,index=4}}}},
                {mc={101,200},r={p={{p6663=280,index=1},{p4002=1,index=2},{p5458=5,index=3},{p4001=1000,index=4}}}},
                {mc={201,999999},r={p={{p6663=140,index=1},{p4002=1,index=2},{p5458=5,index=3},{p4001=500,index=4}}}},
            },
            [2]={
                {mc={1,1},r={p={{p6663=1400,index=1},{p6953=1,index=2},{p419=5,index=3},{p6620=5,index=4},{p6008=20,index=5},{p5235=50,index=6}}}},
                {mc={2,3},r={p={{p6663=1200,index=1},{p6953=1,index=2},{p419=3,index=3},{p6620=3,index=4},{p6008=15,index=5},{p5235=40,index=6}}}},
                {mc={4,5},r={p={{p6663=1170,index=1},{p6953=1,index=2},{p419=2,index=3},{p6620=1,index=4},{p6008=10,index=5},{p5235=30,index=6}}}},
                {mc={6,10},r={p={{p6663=980,index=1},{p419=1,index=2},{p6008=10,index=3},{p5235=20,index=4}},badge={{exp=5000,index=5}}}},
                {mc={11,20},r={p={{p6663=700,index=1},{p6480=1,index=2},{p6008=8,index=3},{p5235=15,index=4}},badge={{exp=4000,index=5}}}},
                {mc={21,30},r={p={{p6663=560,index=1},{p418=3,index=2},{p6008=6,index=3},{p5235=10,index=4}},badge={{exp=3000,index=5}}}},
                {mc={31,50},r={p={{p6663=420,index=1},{p418=1,index=2},{p6008=5,index=3},{p5235=5,index=4}},badge={{exp=2000,index=5}}}},
                {mc={51,100},r={p={{p6663=336,index=1},{p6008=3,index=2},{p5235=5,index=3}},badge={{exp=2000,index=4}}}},
                {mc={101,200},r={p={{p6663=280,index=1},{p6008=2,index=2},{p5235=3,index=3}},badge={{exp=2000,index=4}}}},
                {mc={201,999999},r={p={{p6663=140,index=1},{p6008=1,index=2},{p5235=1,index=3}},badge={{exp=2000,index=4}}}},
            },
            [3]={
                {mc={1,1},r={p={{p6663=1400,index=1},{p55=2,index=2},{p6620=5,index=3},{p4002=5,index=4},{p6008=10,index=5},{p8010=100,index=6}}}},
                {mc={2,3},r={p={{p6663=1200,index=1},{p55=1,index=2},{p6620=3,index=3},{p4002=4,index=4},{p6008=10,index=5},{p8010=80,index=6}}}},
                {mc={4,5},r={p={{p6663=1170,index=1},{p419=2,index=2},{p6620=1,index=3},{p4002=3,index=4},{p6008=10,index=5},{p8010=60,index=6}}}},
                {mc={6,10},r={p={{p6663=980,index=1},{p419=1,index=2},{p4002=2,index=3},{p6008=5,index=4},{p8010=40,index=5}}}},
                {mc={11,20},r={p={{p6663=700,index=1},{p6480=1,index=2},{p4002=1,index=3},{p6008=5,index=4},{p8010=30,index=5}}}},
                {mc={21,50},r={p={{p6663=560,index=1},{p418=3,index=2},{p6008=3,index=3},{p8010=20,index=4},{p4001=1000,index=5}}}},
                {mc={51,100},r={p={{p6663=420,index=1},{p418=1,index=2},{p6008=1,index=3},{p8010=10,index=4},{p4001=800,index=5}}}},
                {mc={101,200},r={p={{p6663=336,index=1},{p4001=600,index=2}},badge={{exp=2000,index=3}}}},
                {mc={201,500},r={p={{p6663=280,index=1},{p4001=500,index=2}},badge={{exp=1500,index=3}}}},
                {mc={501,999999},r={p={{p6663=140,index=1},{p4001=400,index=2}},badge={{exp=1000,index=3}}}},
            },
        },
        --礼包(jf-任务积分到达num分,前端显示折扣数为后RMB/折扣前RMB）
        -- index : 
        -- chargeTypeCN : 国内购买方式（1=直购，2=消耗钻石）
        -- chargeCN : 国内档位
        -- chargeTypeGEM : 德国购买方式（1=直购，2=消耗钻石）
        -- chargeGEM : 德国档位
        -- max : 限购次数
        -- enum : 拥有折扣次数（0-不展示，1-展示；6号宝箱固定展示宝箱内首个道具）
        -- tj : 任务参数（折扣卷获取条件）
        -- value : 任务参数
        -- pool : 定制池
        -- poolG : 定制池（德国）
        th={
            [1]={
                {index=1,chargeTypeCN=1,chargeCN={8,7},chargeTypeGEM=1,chargeGEM={8,1},max=3,enum=1,tj="jf",value=350,pool={1,2},poolG={15,16}},
                {index=2,chargeTypeCN=1,chargeCN={11,10},chargeTypeGEM=1,chargeGEM={2,9},max=3,enum=1,tj="jf",value=500,pool={3,4,5},poolG={3,4,5}},
                {index=3,chargeTypeCN=1,chargeCN={14,13},chargeTypeGEM=1,chargeGEM={3,7},max=3,enum=1,tj="jf",value=750,pool={6,7,8},poolG={6,7,8}},
                {index=4,chargeTypeCN=1,chargeCN={17,16},chargeTypeGEM=1,chargeGEM={4,3},max=3,enum=1,tj="jf",value=1000,pool={9,10,11},poolG={9,10,11}},
                {index=5,chargeTypeCN=1,chargeCN={21},chargeTypeGEM=1,chargeGEM={6},max=2,enum=0,pool={12,13,14},poolG={12,13,14}},
            },
            [2]={
                {index=1,chargeTypeCN=1,chargeCN={8,7},chargeTypeGEM=1,chargeGEM={8,1},max=3,enum=1,tj="jf",value=350,pool={17,18},poolG={31,32}},
                {index=2,chargeTypeCN=1,chargeCN={11,10},chargeTypeGEM=1,chargeGEM={2,9},max=3,enum=1,tj="jf",value=500,pool={19,20,21},poolG={19,20,21}},
                {index=3,chargeTypeCN=1,chargeCN={14,13},chargeTypeGEM=1,chargeGEM={3,7},max=3,enum=1,tj="jf",value=750,pool={22,23,24},poolG={22,23,24}},
                {index=4,chargeTypeCN=1,chargeCN={17,16},chargeTypeGEM=1,chargeGEM={4,3},max=3,enum=1,tj="jf",value=1000,pool={25,26,27},poolG={25,26,27}},
                {index=5,chargeTypeCN=1,chargeCN={21},chargeTypeGEM=1,chargeGEM={6},max=2,enum=0,pool={28,29,30},poolG={28,29,30}},
            },
            [3]={
                {index=1,chargeTypeCN=1,chargeCN={8,7},chargeTypeGEM=1,chargeGEM={8,1},max=3,enum=1,tj="jf",value=350,pool={33,34},poolG={47,48}},
                {index=2,chargeTypeCN=1,chargeCN={11,10},chargeTypeGEM=1,chargeGEM={2,9},max=3,enum=1,tj="jf",value=500,pool={35,36,37},poolG={35,36,37}},
                {index=3,chargeTypeCN=1,chargeCN={14,13},chargeTypeGEM=1,chargeGEM={3,7},max=3,enum=1,tj="jf",value=750,pool={38,39,40},poolG={38,39,40}},
                {index=4,chargeTypeCN=1,chargeCN={17,16},chargeTypeGEM=1,chargeGEM={4,3},max=3,enum=1,tj="jf",value=1000,pool={41,42,43},poolG={41,42,43}},
                {index=5,chargeTypeCN=1,chargeCN={21},chargeTypeGEM=1,chargeGEM={6},max=2,enum=0,pool={44,45,46},poolG={44,45,46}},
            },
        },
        --礼包定制池
        -- num : 可选道具数量
        -- res : 是否可重复选择(0-否，1-是)
        -- prop : 选择内容
        pool1={
            [1]={num=1,res=0,prop={p={{p5955=10,index=1},{p5456=5,index=2},{p5458=5,index=3}}}},
            [2]={num=1,res=0,prop={p={{p20=5,index=1},{p19=20,index=2},{p4001=150,index=3}}}},
            [3]={num=1,res=0,prop={p={{p5955=25,index=1},{p4002=2,index=2}}}},
            [4]={num=1,res=0,prop={p={{p5456=5,index=1},{p5458=5,index=2}}}},
            [5]={num=1,res=0,prop={p={{p20=15,index=1},{p19=50,index=2},{p4001=500,index=3}}}},
            [6]={num=1,res=0,prop={p={{p5953=50,index=1},{p4002=6,index=2}}}},
            [7]={num=1,res=0,prop={p={{p5456=20,index=1},{p5458=20,index=2}}}},
            [8]={num=1,res=0,prop={p={{p20=30,index=1},{p3302=5,index=2},{p19=100,index=3},{p4001=800,index=4}}}},
            [9]={num=1,res=0,prop={p={{p5861=100,index=1},{p4002=20,index=2}}}},
            [10]={num=1,res=0,prop={p={{p5456=50,index=1},{p5458=50,index=2}}}},
            [11]={num=1,res=0,prop={p={{p20=100,index=1},{p3303=2,index=2},{p3302=20,index=3},{p19=350,index=4},{p4001=3000,index=5}}}},
            [12]={num=1,res=0,prop={p={{p5861=450,index=1},{p4002=90,index=2}}}},
            [13]={num=1,res=0,prop={p={{p5456=200,index=1},{p5458=200,index=2}}}},
            [14]={num=1,res=0,prop={p={{p20=250,index=1},{p3303=5,index=2},{p3302=50,index=3},{p19=800,index=4},{p4001=7000,index=5}}}},
            [15]={num=1,res=0,prop={p={{p5955=30,index=1},{p5456=15,index=2},{p5458=15,index=3}}}},
            [16]={num=1,res=0,prop={p={{p20=10,index=1},{p19=40,index=2},{p4001=300,index=3}}}},
            [17]={num=1,res=0,prop={p={{p6008=1,index=1},{p5955=5,index=2}}}},
            [18]={num=1,res=0,prop={p={{p5235=5,index=1}},badge={{exp=500,index=2}}}},
            [19]={num=1,res=0,prop={p={{p6008=5,index=1},{p5955=30,index=2}}}},
            [20]={num=1,res=0,prop={p={{p5235=5,index=1}},badge={{exp=500,index=2}}}},
            [21]={num=1,res=0,prop={p={{p20=15,index=1},{p19=50,index=2}}}},
            [22]={num=1,res=0,prop={p={{p5218=5,index=1},{p5219=5,index=2},{p6008=20,index=3}}}},
            [23]={num=1,res=0,prop={p={{p5953=10,index=1},{p5235=10,index=2}}}},
            [24]={num=1,res=0,prop={p={{p20=30,index=1},{p3302=5,index=2},{p19=100,index=3}},badge={{exp=1500,index=4}}}},
            [25]={num=1,res=0,prop={p={{p5218=10,index=1},{p5219=10,index=2},{p6008=40,index=3}}}},
            [26]={num=1,res=0,prop={p={{p5861=50,index=1},{p5235=80,index=2}}}},
            [27]={num=1,res=0,prop={p={{p20=100,index=1},{p3303=2,index=2},{p3302=20,index=3},{p19=350,index=4}},badge={{exp=4000,index=5}}}},
            [28]={num=1,res=0,prop={p={{p5218=40,index=1},{p5219=40,index=2},{p6008=160,index=3}}}},
            [29]={num=1,res=0,prop={p={{p5861=200,index=1},{p5235=320,index=2}}}},
            [30]={num=1,res=0,prop={p={{p20=250,index=1},{p3303=5,index=2},{p3302=50,index=3},{p19=850,index=4}},badge={{exp=10000,index=5}}}},
            [31]={num=1,res=0,prop={p={{p6008=5,index=1},{p5955=30,index=2}}}},
            [32]={num=1,res=0,prop={p={{p5235=5,index=1}},badge={{exp=500,index=2}}}},
            [33]={num=1,res=0,prop={p={{p5955=10,index=1},{p6008=2,index=2},{p4002=1,index=3}}}},
            [34]={num=1,res=0,prop={p={{p5235=2,index=1},{p5456=1,index=2},{p5458=1,index=3},{p4001=200,index=5}},badge={{exp=300,index=4}}}},
            [35]={num=1,res=0,prop={p={{p5955=30,index=1},{p6008=5,index=2},{p4002=3,index=3}}}},
            [36]={num=1,res=0,prop={p={{p5235=8,index=1},{p5456=5,index=2},{p5458=5,index=3}}}},
            [37]={num=1,res=0,prop={p={{p20=15,index=1},{p19=50,index=2},{p4001=400,index=4}},badge={{exp=600,index=3}}}},
            [38]={num=1,res=0,prop={p={{p5218=5,index=1},{p5219=5,index=2},{p6008=20,index=3},{p4002=10,index=4}}}},
            [39]={num=1,res=0,prop={p={{p5953=10,index=1},{p5235=10,index=2},{p5456=7,index=3},{p5458=7,index=4}}}},
            [40]={num=1,res=0,prop={p={{p20=15,index=1},{p3302=2,index=2},{p19=50,index=3},{p4001=400,index=5}},badge={{exp=600,index=4}}}},
            [41]={num=1,res=0,prop={p={{p5218=10,index=1},{p5219=10,index=2},{p6008=40,index=3},{p4002=20,index=4}}}},
            [42]={num=1,res=0,prop={p={{p5861=50,index=1},{p5235=80,index=2},{p5456=50,index=3},{p5458=50,index=4}}}},
            [43]={num=1,res=0,prop={p={{p20=100,index=1},{p3303=2,index=2},{p3302=20,index=3},{p19=350,index=4},{p4001=3000,index=6}},badge={{exp=4000,index=5}}}},
            [44]={num=1,res=0,prop={p={{p5218=40,index=1},{p5219=40,index=2},{p6008=160,index=3},{p4002=90,index=4}}}},
            [45]={num=1,res=0,prop={p={{p5861=200,index=1},{p5235=320,index=2},{p5456=200,index=3},{p5458=200,index=4}}}},
            [46]={num=1,res=0,prop={p={{p20=250,index=1},{p3303=5,index=2},{p3302=50,index=3},{p19=850,index=4},{p4001=7000,index=6}},badge={{exp=10000,index=5}}}},
            [47]={num=1,res=0,prop={p={{p5955=30,index=1},{p6008=5,index=2},{p5456=15,index=3},{p5458=15,index=4}}}},
            [48]={num=1,res=0,prop={p={{p20=10,index=1},{p19=40,index=2},{p4001=300,index=3},{p5235=5,index=4}},badge={{exp=500,index=5}}}},
        },
        --兑换商店商品
        -- id : 
        -- type : 消耗类型（1-历练币，2-金币）
        -- dj : 消耗道具
        -- db : 价格
        -- max : 限购次数
        -- rank : 限购条件（积分排行榜名次在rank以内含rank，若没有排名限制，则填0）
        -- warTech : 解锁兑换需要天梯科技对应科技id（不填表示初始就存在，与天梯科技无关）
        -- r : 奖励
        sp={
            {id=1,type=1,dj="p6663",db=999,max=3,rank=50,r={p={{p6618=1,index=1}}}},
            {id=2,type=1,dj="p6663",db=320,max=5,rank=100,r={p={{p230=1,index=1}}}},
            {id=3,type=1,dj="p6663",db=99,max=1,rank=200,r={p={{p6956=1,index=1}}}},
            {id=4,type=1,dj="p6663",db=99,max=1,rank=200,r={p={{p6957=1,index=1}}}},
            {id=5,type=1,dj="p6663",db=90,max=40,rank=200,r={p={{p5218=1,index=1}}}},
            {id=6,type=1,dj="p6663",db=90,max=40,rank=200,r={p={{p5219=1,index=1}}}},
            {id=7,type=1,dj="p6663",db=25,max=80,rank=200,r={p={{p6008=1,index=1}}}},
            {id=8,type=1,dj="p6663",db=50,max=20,rank=200,r={p={{p4002=1,index=1}}}},
            {id=9,type=1,dj="p6663",db=15,max=100,rank=200,r={p={{p5311=20,index=1}}}},
            {id=10,type=1,dj="p6663",db=20,max=100,rank=200,r={p={{p5312=5,index=1}}}},
            {id=11,type=1,dj="p6663",db=40,max=100,rank=200,r={p={{p5313=5,index=1}}}},
            {id=12,type=1,dj="p6663",db=15,max=100,rank=0,r={p={{p5321=200,index=1}}}},
            {id=13,type=1,dj="p6663",db=15,max=100,rank=0,r={p={{p5322=100,index=1}}}},
            {id=14,type=1,dj="p6663",db=140,max=10,rank=200,warTech="t2002",r={p={{p8010=5,index=1}}}},
            {id=15,type=1,dj="p6663",db=60,max=40,rank=200,warTech="t2002",r={p={{p8011=10,index=1}}}},
            {id=16,type=1,dj="p6663",db=10,max=100,rank=0,r={p={{p5323=25,index=1}}}},
            {id=17,type=1,dj="p6663",db=10,max=100,rank=0,r={badge={{mp1=25,index=1}}}},
            {id=18,type=1,dj="p6663",db=10,max=100,rank=0,r={badge={{mp2=25,index=1}}}},
            {id=19,type=1,dj="p6663",db=10,max=100,rank=0,r={badge={{mp3=25,index=1}}}},
            {id=20,type=1,dj="p6663",db=10,max=100,rank=0,r={badge={{mp4=25,index=1}}}},
            {id=21,type=1,dj="p6663",db=10,max=100,rank=0,r={badge={{mp5=25,index=1}}}},
            {id=22,type=1,dj="p6663",db=10,max=100,rank=0,r={badge={{mp6=25,index=1}}}},
            {id=23,type=1,dj="p6663",db=5,max=999,rank=0,r={badge={{exp=150,index=1}}}},
            {id=24,type=1,dj="p6663",db=1,max=999,rank=0,r={p={{p4001=20,index=1}}}},
        },
    },
    [5]={
        --备注
        --主题持续时间，活动开启时开始计算；主题任务持续时间、竞技场主题持续时间、竞技排行榜周期持续时间由该字段控制
        --主题持续时间到期后，活动主题刷新切换至一下主题，由生效系统切换时间字段控制切换至，最后一个主题持续至活动结束；主题刷新后，任务组及进度奖励更换，竞技场生效系统更换，竞技排行榜结算，挑战次数重置
        --积分找回持续时间，改字段只控制允许积分找回的时间段，不涉及奖励找回
        
        --活动类型
        _activeCfg=true,
        
        --活动排序id
        sortId=233,
        
        --活动类型
        type=1,
        
        --活动预告时间
        yg=86400,
        
        --活动开启天数
        kf=8,
        
        --是否可选择主题（1可选，0不可选）
        kx=1,
        
        --玩家参与等级限制
        lv=65,
        
        --积分排行榜积分限制（上榜门槛）
        Jk=1000,
        
        --竞技排行榜积分限制（上榜门槛）
        mk=1000,
        
        --兑换商店开启时间点（从活动开始时计算；商店开启时间点前，玩家仅可预览商店）
        skq=172800,
        
        --兑换商店兑换时间（秒，从兑换商店开启时计算；期间内玩家可自有兑换商品）
        dh=518400,
        
        --初始挑战次数
        tz=10,
        
        --每恢复一次挑战次数所需时间（秒）
        hf=7200,
        
        --购买挑战次数上限
        gm=-1,
        
        --单次购买挑战次数
        atz=5,
        
        --购买挑战次数价格
        mtz={100,300,500,800,1100,1500},
        
        --换一批CD时间（单位：秒）
        hyp=5,
        
        --带兵基数
        dbl=1000,
        
        --兑兵比例（1：x）填入值为x
        exchange=200,
        
        --可上阵最低等级战舰
        troopLevel=5.5,
        
        --单次匹配对手数量
        pp=5,
        
        --初始积分
        initScore=1000,
        
        --奖励预览
        -- zt : 主题
        -- r : 奖励
        yl={
            {zt={1},r={p={{p7178=0,index=1},{p7180=0,index=2},{p419=0,index=3},{p6620=0,index=4},{p5861=0,index=5},{p6663=0,index=6},{p4202=0,index=7},{p6355=0,index=8},{p4201=0,index=9}}}},
            {zt={2},r={p={{p7179=0,index=1},{p7181=0,index=2},{p419=0,index=3},{p6620=0,index=4},{p5861=0,index=5},{p6663=0,index=6},{p6767=0,index=7},{p4960=0,index=8}},ten={{exp=0,index=9}}}},
            {zt={3},r={p={{p55=0,index=1},{p6620=0,index=2},{p5861=0,index=3},{p6663=0,index=4},{p6065=0,index=5}}}},
        },
        --本期生效系统（1=海兵方阵，2=异星科技，3=异星武器+宝石，4=异星战略,5=组件，6=战争指挥部,7=超级装备+装备科技，8=指挥官徽章，9=战机系统，10=补给舰系统）
        -- id : 生效系统
        -- r : 选择奖励
        ti={
            {id={9},r={p={{p4201=100,index=1}}}},
            {id={10},r={p={{p4958=5,index=1}}}},
            {id={9,10},r={p={{p20=20,index=1}}}},
        },
        --任务排序（仅前端数据统计使用）
        rwg={
            [1]={"lt1","lt2","lt3","lt4"},
            [2]={"lt1","lt2","lt3","lt4"},
            [3]={"lt1","lt2","lt3","lt4"},
        },
        
        --历练任务（lt1=在本主题下挑战x次；lt2=在本主题下累计胜利x次；lt3=在本主题下连续胜利x次；lt4=在本主题下购买x次任意特惠礼包）
        -- num : 参数1
        -- value2 : 参数2（特殊任务会包含2个参数)
        -- xj : 推荐星级
        -- zt : 主题图（icon1-竞技场任务主题图，icon2-坦克兵种任务主题图，icon3-通用任务主题图，icon4-付费任务主题图）
        -- point : 积分
        -- r : 奖励
        rw={
            [1]={
                lt1={
                    {num=1,xj=1,zt="icon1",point=5,r={p={{p6663=8,index=2},{p4201=10,index=3}},lldj={{j1=5,index=1}}}},
                    {num=3,xj=1,zt="icon1",point=10,r={p={{p6663=8,index=2},{p4201=10,index=3}},lldj={{j1=10,index=1}}}},
                    {num=5,xj=1,zt="icon1",point=15,r={p={{p6663=8,index=2},{p4201=10,index=3}},lldj={{j1=15,index=1}}}},
                    {num=10,xj=2,zt="icon1",point=20,r={p={{p6663=10,index=2},{p4201=15,index=3}},lldj={{j1=20,index=1}}}},
                    {num=15,xj=2,zt="icon1",point=25,r={p={{p6663=15,index=2},{p4201=15,index=3}},lldj={{j1=25,index=1}}}},
                    {num=20,xj=2,zt="icon1",point=30,r={p={{p6663=18,index=2},{p4201=15,index=3}},lldj={{j1=30,index=1}}}},
                    {num=25,xj=3,zt="icon1",point=35,r={p={{p6663=20,index=2},{p4201=20,index=3}},lldj={{j1=35,index=1}}}},
                    {num=30,xj=3,zt="icon1",point=40,r={p={{p6663=20,index=2},{p4201=20,index=3}},lldj={{j1=40,index=1}}}},
                    {num=40,xj=3,zt="icon1",point=45,r={p={{p6663=22,index=2},{p4201=20,index=3}},lldj={{j1=45,index=1}}}},
                    {num=50,xj=3,zt="icon1",point=50,r={p={{p6663=22,index=2},{p4201=20,index=3}},lldj={{j1=50,index=1}}}},
                },
                lt2={
                    {num=1,xj=2,zt="icon2",point=5,r={p={{p6663=8,index=2},{p4201=10,index=3}},lldj={{j1=5,index=1}}}},
                    {num=2,xj=2,zt="icon2",point=10,r={p={{p6663=8,index=2},{p4201=10,index=3}},lldj={{j1=10,index=1}}}},
                    {num=3,xj=2,zt="icon2",point=15,r={p={{p6663=8,index=2},{p4201=10,index=3}},lldj={{j1=15,index=1}}}},
                    {num=5,xj=3,zt="icon2",point=20,r={p={{p6663=10,index=2},{p4201=15,index=3}},lldj={{j1=20,index=1}}}},
                    {num=8,xj=3,zt="icon2",point=25,r={p={{p6663=15,index=2},{p4201=15,index=3}},lldj={{j1=25,index=1}}}},
                    {num=10,xj=3,zt="icon2",point=30,r={p={{p6663=18,index=2},{p4201=15,index=3}},lldj={{j1=30,index=1}}}},
                    {num=15,xj=4,zt="icon2",point=35,r={p={{p6663=20,index=2},{p4201=20,index=3}},lldj={{j1=35,index=1}}}},
                    {num=20,xj=4,zt="icon2",point=40,r={p={{p6663=20,index=2},{p4201=20,index=3}},lldj={{j1=40,index=1}}}},
                    {num=25,xj=4,zt="icon2",point=45,r={p={{p6663=22,index=2},{p4201=20,index=3}},lldj={{j1=45,index=1}}}},
                    {num=30,xj=4,zt="icon2",point=50,r={p={{p6663=22,index=2},{p4201=20,index=3}},lldj={{j1=50,index=1}}}},
                },
                lt3={
                    {num=1,xj=3,zt="icon3",point=20,r={p={{p6663=12,index=2},{p6355=5,index=3}},lldj={{j1=20,index=1}}}},
                    {num=2,xj=3,zt="icon3",point=20,r={p={{p6663=12,index=2},{p6355=5,index=3}},lldj={{j1=20,index=1}}}},
                    {num=3,xj=4,zt="icon3",point=20,r={p={{p6663=12,index=2},{p6355=5,index=3}},lldj={{j1=20,index=1}}}},
                    {num=5,xj=4,zt="icon3",point=40,r={p={{p6663=18,index=2},{p6355=5,index=3}},lldj={{j1=40,index=1}}}},
                    {num=8,xj=5,zt="icon3",point=60,r={p={{p6663=22,index=2},{p6355=5,index=3}},lldj={{j1=60,index=1}}}},
                    {num=10,xj=5,zt="icon3",point=40,r={p={{p6663=30,index=2},{p6355=5,index=3}},lldj={{j1=40,index=1}}}},
                },
                lt4={
                    {num=1,xj=5,zt="icon4",point=100,r={p={{p6663=15,index=2},{p5955=5,index=3}},lldj={{j1=100,index=1}}}},
                    {num=2,xj=5,zt="icon4",point=100,r={p={{p6663=15,index=2},{p5953=5,index=3}},lldj={{j1=100,index=1}}}},
                    {num=3,xj=5,zt="icon4",point=100,r={p={{p6663=15,index=2},{p5953=5,index=3}},lldj={{j1=100,index=1}}}},
                    {num=4,xj=5,zt="icon4",point=100,r={p={{p6663=15,index=2},{p5953=5,index=3}},lldj={{j1=100,index=1}}}},
                    {num=6,xj=5,zt="icon4",point=100,r={p={{p6663=30,index=2},{p5861=10,index=3}},lldj={{j1=100,index=1}}}},
                    {num=8,xj=5,zt="icon4",point=100,r={p={{p6663=30,index=2},{p5861=10,index=3}},lldj={{j1=100,index=1}}}},
                    {num=10,xj=5,zt="icon4",point=100,r={p={{p6663=30,index=2},{p5861=10,index=3}},lldj={{j1=100,index=1}}}},
                },
            },
            [2]={
                lt1={
                    {num=1,xj=1,zt="icon1",point=5,r={p={{p6663=8,index=2}},lldj={{j1=5,index=1}},ten={{exp=1000,index=3}}}},
                    {num=3,xj=1,zt="icon1",point=10,r={p={{p6663=8,index=2}},lldj={{j1=10,index=1}},ten={{exp=1000,index=3}}}},
                    {num=5,xj=1,zt="icon1",point=15,r={p={{p6663=8,index=2}},lldj={{j1=15,index=1}},ten={{exp=1000,index=3}}}},
                    {num=10,xj=2,zt="icon1",point=20,r={p={{p6663=10,index=2}},lldj={{j1=20,index=1}},ten={{exp=1500,index=3}}}},
                    {num=15,xj=2,zt="icon1",point=25,r={p={{p6663=15,index=2}},lldj={{j1=25,index=1}},ten={{exp=1500,index=3}}}},
                    {num=20,xj=2,zt="icon1",point=30,r={p={{p6663=18,index=2}},lldj={{j1=30,index=1}},ten={{exp=1500,index=3}}}},
                    {num=25,xj=3,zt="icon1",point=35,r={p={{p6663=20,index=2}},lldj={{j1=35,index=1}},ten={{exp=2000,index=3}}}},
                    {num=30,xj=3,zt="icon1",point=40,r={p={{p6663=20,index=2}},lldj={{j1=40,index=1}},ten={{exp=2000,index=3}}}},
                    {num=40,xj=3,zt="icon1",point=45,r={p={{p6663=22,index=2}},lldj={{j1=45,index=1}},ten={{exp=2000,index=3}}}},
                    {num=50,xj=3,zt="icon1",point=50,r={p={{p6663=22,index=2}},lldj={{j1=50,index=1}},ten={{exp=2000,index=3}}}},
                },
                lt2={
                    {num=1,xj=2,zt="icon2",point=5,r={p={{p6663=8,index=2}},lldj={{j1=5,index=1}},ten={{exp=1000,index=3}}}},
                    {num=2,xj=2,zt="icon2",point=10,r={p={{p6663=8,index=2}},lldj={{j1=10,index=1}},ten={{exp=1000,index=3}}}},
                    {num=3,xj=2,zt="icon2",point=15,r={p={{p6663=8,index=2}},lldj={{j1=15,index=1}},ten={{exp=1000,index=3}}}},
                    {num=5,xj=3,zt="icon2",point=20,r={p={{p6663=10,index=2}},lldj={{j1=20,index=1}},ten={{exp=1500,index=3}}}},
                    {num=8,xj=3,zt="icon2",point=25,r={p={{p6663=15,index=2}},lldj={{j1=25,index=1}},ten={{exp=1500,index=3}}}},
                    {num=10,xj=3,zt="icon2",point=30,r={p={{p6663=18,index=2}},lldj={{j1=30,index=1}},ten={{exp=1500,index=3}}}},
                    {num=15,xj=4,zt="icon2",point=35,r={p={{p6663=20,index=2}},lldj={{j1=35,index=1}},ten={{exp=2000,index=3}}}},
                    {num=20,xj=4,zt="icon2",point=40,r={p={{p6663=20,index=2}},lldj={{j1=40,index=1}},ten={{exp=2000,index=3}}}},
                    {num=25,xj=4,zt="icon2",point=45,r={p={{p6663=22,index=2}},lldj={{j1=45,index=1}},ten={{exp=2000,index=3}}}},
                    {num=30,xj=4,zt="icon2",point=50,r={p={{p6663=22,index=2}},lldj={{j1=50,index=1}},ten={{exp=2000,index=3}}}},
                },
                lt3={
                    {num=1,xj=3,zt="icon3",point=20,r={p={{p6663=12,index=2},{p4958=1,index=3}},lldj={{j1=20,index=1}}}},
                    {num=2,xj=3,zt="icon3",point=20,r={p={{p6663=12,index=2},{p4958=1,index=3}},lldj={{j1=20,index=1}}}},
                    {num=3,xj=4,zt="icon3",point=20,r={p={{p6663=12,index=2},{p4958=1,index=3}},lldj={{j1=20,index=1}}}},
                    {num=5,xj=4,zt="icon3",point=40,r={p={{p6663=18,index=2},{p4958=1,index=3}},lldj={{j1=40,index=1}}}},
                    {num=8,xj=5,zt="icon3",point=60,r={p={{p6663=22,index=2},{p4958=2,index=3}},lldj={{j1=60,index=1}}}},
                    {num=10,xj=5,zt="icon3",point=40,r={p={{p6663=30,index=2},{p4958=2,index=3}},lldj={{j1=40,index=1}}}},
                },
                lt4={
                    {num=1,xj=5,zt="icon4",point=100,r={p={{p6663=15,index=2},{p5955=5,index=3}},lldj={{j1=100,index=1}}}},
                    {num=2,xj=5,zt="icon4",point=100,r={p={{p6663=15,index=2},{p5953=5,index=3}},lldj={{j1=100,index=1}}}},
                    {num=3,xj=5,zt="icon4",point=100,r={p={{p6663=15,index=2},{p5953=5,index=3}},lldj={{j1=100,index=1}}}},
                    {num=4,xj=5,zt="icon4",point=100,r={p={{p6663=15,index=2},{p5953=5,index=3}},lldj={{j1=100,index=1}}}},
                    {num=6,xj=5,zt="icon4",point=100,r={p={{p6663=30,index=2},{p5861=10,index=3}},lldj={{j1=100,index=1}}}},
                    {num=8,xj=5,zt="icon4",point=100,r={p={{p6663=30,index=2},{p5861=10,index=3}},lldj={{j1=100,index=1}}}},
                    {num=10,xj=5,zt="icon4",point=100,r={p={{p6663=30,index=2},{p5861=10,index=3}},lldj={{j1=100,index=1}}}},
                },
            },
            [3]={
                lt1={
                    {num=1,xj=1,zt="icon1",point=5,r={p={{p6663=8,index=2},{p5935=1,index=3}},lldj={{j1=5,index=1}}}},
                    {num=3,xj=1,zt="icon1",point=10,r={p={{p6663=8,index=2},{p5935=1,index=3}},lldj={{j1=10,index=1}}}},
                    {num=5,xj=1,zt="icon1",point=15,r={p={{p6663=8,index=2},{p5935=1,index=3}},lldj={{j1=15,index=1}}}},
                    {num=10,xj=2,zt="icon1",point=20,r={p={{p6663=10,index=2},{p5935=1,index=3},{p6065=2,index=4}},lldj={{j1=20,index=1}}}},
                    {num=15,xj=2,zt="icon1",point=25,r={p={{p6663=15,index=2},{p5935=1,index=3},{p6065=2,index=4}},lldj={{j1=25,index=1}}}},
                    {num=20,xj=2,zt="icon1",point=30,r={p={{p6663=18,index=2},{p5935=1,index=3},{p6065=2,index=4}},lldj={{j1=30,index=1}}}},
                    {num=25,xj=3,zt="icon1",point=35,r={p={{p6663=20,index=2},{p5954=1,index=3},{p6065=3,index=4}},lldj={{j1=35,index=1}}}},
                    {num=30,xj=3,zt="icon1",point=40,r={p={{p6663=20,index=2},{p5954=1,index=3},{p6065=4,index=4}},lldj={{j1=40,index=1}}}},
                    {num=40,xj=3,zt="icon1",point=45,r={p={{p6663=22,index=2},{p5954=1,index=3},{p6065=5,index=4}},lldj={{j1=45,index=1}}}},
                    {num=50,xj=3,zt="icon1",point=50,r={p={{p6663=22,index=2},{p5954=1,index=3},{p6065=5,index=4}},lldj={{j1=50,index=1}}}},
                },
                lt2={
                    {num=1,xj=2,zt="icon2",point=5,r={p={{p6663=8,index=2},{p5935=1,index=3}},lldj={{j1=5,index=1}}}},
                    {num=2,xj=2,zt="icon2",point=10,r={p={{p6663=8,index=2},{p5935=1,index=3}},lldj={{j1=10,index=1}}}},
                    {num=3,xj=2,zt="icon2",point=15,r={p={{p6663=8,index=2},{p5935=1,index=3}},lldj={{j1=15,index=1}}}},
                    {num=5,xj=3,zt="icon2",point=20,r={p={{p6663=10,index=2},{p5935=1,index=3},{p6065=2,index=4}},lldj={{j1=20,index=1}}}},
                    {num=8,xj=3,zt="icon2",point=25,r={p={{p6663=15,index=2},{p5935=1,index=3},{p6065=2,index=4}},lldj={{j1=25,index=1}}}},
                    {num=10,xj=3,zt="icon2",point=30,r={p={{p6663=18,index=2},{p5935=1,index=3},{p6065=2,index=4}},lldj={{j1=30,index=1}}}},
                    {num=15,xj=4,zt="icon2",point=35,r={p={{p6663=20,index=2},{p5954=1,index=3},{p6065=3,index=4}},lldj={{j1=35,index=1}}}},
                    {num=20,xj=4,zt="icon2",point=40,r={p={{p6663=20,index=2},{p5954=1,index=3},{p6065=4,index=4}},lldj={{j1=40,index=1}}}},
                    {num=25,xj=4,zt="icon2",point=45,r={p={{p6663=22,index=2},{p5954=1,index=3},{p6065=5,index=4}},lldj={{j1=45,index=1}}}},
                    {num=30,xj=4,zt="icon2",point=50,r={p={{p6663=22,index=2},{p5954=1,index=3},{p6065=5,index=4}},lldj={{j1=50,index=1}}}},
                },
                lt3={
                    {num=1,xj=3,zt="icon3",point=20,r={p={{p6663=12,index=2},{p5935=1,index=3},{p6065=2,index=4}},lldj={{j1=20,index=1}}}},
                    {num=2,xj=3,zt="icon3",point=20,r={p={{p6663=12,index=2},{p5935=1,index=3},{p6065=3,index=4}},lldj={{j1=20,index=1}}}},
                    {num=3,xj=4,zt="icon3",point=20,r={p={{p6663=12,index=2},{p5935=1,index=3},{p6065=4,index=4}},lldj={{j1=20,index=1}}}},
                    {num=5,xj=4,zt="icon3",point=40,r={p={{p6663=18,index=2},{p5954=1,index=3},{p6065=5,index=4}},lldj={{j1=40,index=1}}}},
                    {num=8,xj=5,zt="icon3",point=60,r={p={{p6663=22,index=2},{p5954=1,index=3},{p6065=5,index=4}},lldj={{j1=60,index=1}}}},
                    {num=10,xj=5,zt="icon3",point=40,r={p={{p6663=30,index=2},{p5954=2,index=3},{p6065=5,index=4}},lldj={{j1=40,index=1}}}},
                },
                lt4={
                    {num=1,xj=5,zt="icon4",point=100,r={p={{p6663=15,index=2},{p5955=5,index=3}},lldj={{j1=100,index=1}}}},
                    {num=2,xj=5,zt="icon4",point=100,r={p={{p6663=15,index=2},{p5953=5,index=3}},lldj={{j1=100,index=1}}}},
                    {num=3,xj=5,zt="icon4",point=100,r={p={{p6663=15,index=2},{p5953=5,index=3}},lldj={{j1=100,index=1}}}},
                    {num=4,xj=5,zt="icon4",point=100,r={p={{p6663=15,index=2},{p5953=5,index=3}},lldj={{j1=100,index=1}}}},
                    {num=6,xj=5,zt="icon4",point=100,r={p={{p6663=30,index=2},{p5861=10,index=3}},lldj={{j1=100,index=1}}}},
                    {num=8,xj=5,zt="icon4",point=100,r={p={{p6663=30,index=2},{p5861=10,index=3}},lldj={{j1=100,index=1}}}},
                    {num=10,xj=5,zt="icon4",point=100,r={p={{p6663=30,index=2},{p5861=10,index=3}},lldj={{j1=100,index=1}}}},
                },
            },
        },
        --进度奖励
        -- mb : 目标积分
        -- id : buff
        -- value : 加成值（百分比）
        -- zs : 是否展示首个道具
        -- r : 奖励
        jd={
            [1]={
                {mb=100,id="dmg",value=0.05,zs=0,r={p={{p6663=30,index=1},{p4202=1,index=2},{p4201=50,index=3}},lldj={{b1=1,index=4}}}},
                {mb=200,id="dmg",value=0.06,zs=0,r={p={{p6663=40,index=1},{p4202=1,index=2},{p8011=5,index=3},{p4201=100,index=4}},lldj={{b2=1,index=5}}}},
                {mb=350,id="dmg",value=0.07,zs=1,r={p={{p6663=55,index=2},{p4202=1,index=3},{p8011=5,index=4},{p4201=200,index=5}},lldj={{p1=1,index=1},{b3=1,index=6}}}},
                {mb=500,id="dmg",value=0.08,zs=1,r={p={{p6663=70,index=2},{p4202=2,index=3},{p8011=10,index=4},{p4201=250,index=5}},lldj={{p2=1,index=1},{b4=1,index=6}}}},
                {mb=750,id="dmg",value=0.09,zs=1,r={p={{p6663=100,index=2},{p4202=3,index=3},{p8011=10,index=4},{p4201=300,index=5}},lldj={{p3=1,index=1},{b5=1,index=6}}}},
                {mb=1000,id="dmg",value=0.1,zs=1,r={p={{p7180=1,index=1},{p6663=120,index=3},{p4202=5,index=4},{p8011=20,index=5},{p4201=300,index=6}},lldj={{p4=1,index=2},{b6=1,index=7}}}},
            },
            [2]={
                {mb=100,id="dmg_reduce",value=0.05,zs=0,r={p={{p6663=30,index=1},{p4960=5,index=2}},ten={{exp=1000,index=3}},lldj={{b7=1,index=4}}}},
                {mb=200,id="dmg_reduce",value=0.06,zs=0,r={p={{p6663=40,index=1},{p8011=5,index=2},{p4960=5,index=3}},ten={{exp=1500,index=4}},lldj={{b8=1,index=5}}}},
                {mb=350,id="dmg_reduce",value=0.07,zs=1,r={p={{p6663=55,index=2},{p8011=5,index=3},{p4960=10,index=4}},lldj={{p1=1,index=1},{b9=1,index=6}},ten={{exp=2000,index=5}}}},
                {mb=500,id="dmg_reduce",value=0.08,zs=1,r={p={{p6663=70,index=2},{p8011=10,index=3},{p4960=10,index=4}},lldj={{p2=1,index=1},{b10=1,index=6}},ten={{exp=2000,index=5}}}},
                {mb=750,id="dmg_reduce",value=0.09,zs=1,r={p={{p6663=100,index=2},{p8011=10,index=3},{p4960=20,index=4}},lldj={{p3=1,index=1},{b11=1,index=6}},ten={{exp=2000,index=5}}}},
                {mb=1000,id="dmg_reduce",value=0.1,zs=1,r={p={{p7181=1,index=1},{p6663=120,index=3},{p8011=20,index=4},{p4960=20,index=5}},lldj={{p4=1,index=2},{b12=1,index=7}},ten={{exp=2500,index=6}}}},
            },
            [3]={
                {mb=100,zs=0,r={p={{p6663=30,index=1},{p6066=50,index=2},{p6331=5,index=3}}}},
                {mb=200,zs=0,r={p={{p6663=40,index=1},{p5955=10,index=2},{p8011=10,index=3},{p6066=60,index=4},{p6331=5,index=5}}}},
                {mb=350,zs=1,r={p={{p6663=55,index=2},{p5953=10,index=3},{p8011=10,index=4},{p6066=70,index=5},{p6333=10,index=6}},lldj={{p1=1,index=1}}}},
                {mb=500,zs=1,r={p={{p6663=70,index=2},{p5861=15,index=3},{p8011=20,index=4},{p6066=80,index=5},{p6333=10,index=6}},lldj={{p2=1,index=1}}}},
                {mb=750,zs=1,r={p={{p6663=100,index=2},{p5861=20,index=3},{p8011=20,index=4},{p6066=90,index=5},{p6333=15,index=6}},lldj={{p3=1,index=1}}}},
                {mb=1000,zs=1,r={p={{p6663=120,index=2},{p5861=25,index=3},{p8011=40,index=4},{p6066=100,index=5},{p6333=20,index=6}},lldj={{p4=1,index=1}}}},
            },
        },
        --前端buff参数展示输出
        itemValueTb={
            b100={0,0},
            b200={0,0},
            b1={1,0.05},
            b2={2,0.06},
            b3={3,0.07},
            b4={4,0.08},
            b5={5,0.09},
            b6={6,0.1},
            b7={1,0.05},
            b8={2,0.06},
            b9={3,0.07},
            b10={4,0.08},
            b11={5,0.09},
            b12={6,0.1},
            p1={cn={8,7},gem={8,1}},
            p2={cn={11,10},gem={2,9}},
            p3={cn={14,13},gem={3,7}},
            p4={cn={17,16},gem={4,3}},
        },
        
        --竞技场排行榜奖励(51及51名后的玩家均为统一档奖励）
        -- mc : 名次
        -- r : 奖励
        pre={
            [1]={
                {mc={1,1},r={p={{p6663=1400,index=1},{p7178=1,index=2},{p419=5,index=3},{p6620=5,index=4},{p4202=10,index=5},{p6355=100,index=6}}}},
                {mc={2,3},r={p={{p6663=1200,index=1},{p7178=1,index=2},{p419=3,index=3},{p6620=3,index=4},{p4202=8,index=5},{p6355=80,index=6}}}},
                {mc={4,5},r={p={{p6663=1170,index=1},{p7178=1,index=2},{p419=2,index=3},{p6620=1,index=4},{p4202=6,index=5},{p6355=60,index=6}}}},
                {mc={6,10},r={p={{p6663=980,index=1},{p419=1,index=2},{p4202=4,index=3},{p6355=40,index=4},{p4201=400,index=5}}}},
                {mc={11,20},r={p={{p6663=700,index=1},{p6480=1,index=2},{p4202=3,index=3},{p6355=30,index=4},{p4201=300,index=5}}}},
                {mc={21,30},r={p={{p6663=560,index=1},{p418=3,index=2},{p4202=2,index=3},{p6355=20,index=4},{p4201=200,index=5}}}},
                {mc={31,50},r={p={{p6663=420,index=1},{p418=1,index=2},{p4202=1,index=3},{p6355=10,index=4},{p4201=100,index=5}}}},
                {mc={51,100},r={p={{p6663=336,index=1},{p4202=1,index=2},{p6355=10,index=3},{p4201=100,index=4}}}},
                {mc={101,200},r={p={{p6663=280,index=1},{p4202=1,index=2},{p6355=10,index=3},{p4201=80,index=4}}}},
                {mc={201,999999},r={p={{p6663=140,index=1},{p4202=1,index=2},{p6355=10,index=3},{p4201=50,index=4}}}},
            },
            [2]={
                {mc={1,1},r={p={{p6663=1400,index=1},{p7179=1,index=2},{p419=5,index=3},{p6620=5,index=4},{p6767=20,index=5},{p4960=25,index=6}}}},
                {mc={2,3},r={p={{p6663=1200,index=1},{p7179=1,index=2},{p419=3,index=3},{p6620=3,index=4},{p6767=15,index=5},{p4960=20,index=6}}}},
                {mc={4,5},r={p={{p6663=1170,index=1},{p7179=1,index=2},{p419=2,index=3},{p6620=1,index=4},{p6767=10,index=5},{p4960=15,index=6}}}},
                {mc={6,10},r={p={{p6663=980,index=1},{p419=1,index=2},{p6767=10,index=3},{p4960=15,index=4}},ten={{exp=5000,index=5}}}},
                {mc={11,20},r={p={{p6663=700,index=1},{p6480=1,index=2},{p6767=8,index=3},{p4960=10,index=4}},ten={{exp=4000,index=5}}}},
                {mc={21,30},r={p={{p6663=560,index=1},{p418=3,index=2},{p6767=6,index=3},{p4960=8,index=4}},ten={{exp=3000,index=5}}}},
                {mc={31,50},r={p={{p6663=420,index=1},{p418=1,index=2},{p6767=5,index=3},{p4960=6,index=4}},ten={{exp=2000,index=5}}}},
                {mc={51,100},r={p={{p6663=336,index=1},{p6767=3,index=2},{p4960=5,index=3}},ten={{exp=2000,index=4}}}},
                {mc={101,200},r={p={{p6663=280,index=1},{p6767=2,index=2},{p4960=5,index=3}},ten={{exp=2000,index=4}}}},
                {mc={201,999999},r={p={{p6663=140,index=1},{p6767=1,index=2},{p4960=5,index=3}},ten={{exp=2000,index=4}}}},
            },
            [3]={
                {mc={1,1},r={p={{p6663=1400,index=1},{p55=2,index=2},{p6620=5,index=3},{p4202=10,index=4},{p6767=10,index=5},{p8010=100,index=6}}}},
                {mc={2,3},r={p={{p6663=1200,index=1},{p55=1,index=2},{p6620=3,index=3},{p4202=8,index=4},{p6767=8,index=5},{p8010=80,index=6}}}},
                {mc={4,5},r={p={{p6663=1170,index=1},{p419=2,index=2},{p6620=1,index=3},{p4202=6,index=4},{p6767=6,index=5},{p8010=60,index=6}}}},
                {mc={6,10},r={p={{p6663=980,index=1},{p419=1,index=2},{p4202=3,index=3},{p6767=5,index=4},{p8010=40,index=5}}}},
                {mc={11,20},r={p={{p6663=700,index=1},{p6480=1,index=2},{p4202=2,index=3},{p6767=4,index=4},{p8010=30,index=5}}}},
                {mc={21,50},r={p={{p6663=560,index=1},{p418=3,index=2},{p4202=1,index=3},{p6767=3,index=4},{p8010=20,index=5}}}},
                {mc={51,100},r={p={{p6663=420,index=1},{p418=1,index=2},{p6767=3,index=3},{p8010=10,index=4}}}},
                {mc={101,200},r={p={{p6663=336,index=1},{p4201=400,index=2}}}},
                {mc={201,500},r={p={{p6663=280,index=1},{p4201=300,index=2}}}},
                {mc={501,999999},r={p={{p6663=140,index=1},{p4201=200,index=2}}}},
            },
        },
        --礼包(jf-任务积分到达num分,前端显示折扣数为后RMB/折扣前RMB）
        -- index : 
        -- chargeTypeCN : 国内购买方式（1=直购，2=消耗钻石）
        -- chargeCN : 国内档位
        -- chargeTypeGEM : 德国购买方式（1=直购，2=消耗钻石）
        -- chargeGEM : 德国档位
        -- max : 限购次数
        -- enum : 拥有折扣次数（0-不展示，1-展示；6号宝箱固定展示宝箱内首个道具）
        -- tj : 任务参数（折扣卷获取条件）
        -- value : 任务参数
        -- pool : 定制池
        -- poolG : 定制池（德国）
        th={
            [1]={
                {index=1,chargeTypeCN=1,chargeCN={8,7},chargeTypeGEM=1,chargeGEM={8,1},max=3,enum=1,tj="jf",value=350,pool={1,2},poolG={15,16}},
                {index=2,chargeTypeCN=1,chargeCN={11,10},chargeTypeGEM=1,chargeGEM={2,9},max=3,enum=1,tj="jf",value=500,pool={3,4,5},poolG={3,4,5}},
                {index=3,chargeTypeCN=1,chargeCN={14,13},chargeTypeGEM=1,chargeGEM={3,7},max=3,enum=1,tj="jf",value=750,pool={6,7,8},poolG={6,7,8}},
                {index=4,chargeTypeCN=1,chargeCN={17,16},chargeTypeGEM=1,chargeGEM={4,3},max=3,enum=1,tj="jf",value=1000,pool={9,10,11},poolG={9,10,11}},
                {index=5,chargeTypeCN=1,chargeCN={21},chargeTypeGEM=1,chargeGEM={6},max=2,enum=0,pool={12,13,14},poolG={12,13,14}},
            },
            [2]={
                {index=1,chargeTypeCN=1,chargeCN={8,7},chargeTypeGEM=1,chargeGEM={8,1},max=3,enum=1,tj="jf",value=350,pool={17,18},poolG={31,32}},
                {index=2,chargeTypeCN=1,chargeCN={11,10},chargeTypeGEM=1,chargeGEM={2,9},max=3,enum=1,tj="jf",value=500,pool={19,20,21},poolG={19,20,21}},
                {index=3,chargeTypeCN=1,chargeCN={14,13},chargeTypeGEM=1,chargeGEM={3,7},max=3,enum=1,tj="jf",value=750,pool={22,23,24},poolG={22,23,24}},
                {index=4,chargeTypeCN=1,chargeCN={17,16},chargeTypeGEM=1,chargeGEM={4,3},max=3,enum=1,tj="jf",value=1000,pool={25,26,27},poolG={25,26,27}},
                {index=5,chargeTypeCN=1,chargeCN={21},chargeTypeGEM=1,chargeGEM={6},max=2,enum=0,pool={28,29,30},poolG={28,29,30}},
            },
            [3]={
                {index=1,chargeTypeCN=1,chargeCN={8,7},chargeTypeGEM=1,chargeGEM={8,1},max=3,enum=1,tj="jf",value=350,pool={33,34},poolG={47,48}},
                {index=2,chargeTypeCN=1,chargeCN={11,10},chargeTypeGEM=1,chargeGEM={2,9},max=3,enum=1,tj="jf",value=500,pool={35,36,37},poolG={35,36,37}},
                {index=3,chargeTypeCN=1,chargeCN={14,13},chargeTypeGEM=1,chargeGEM={3,7},max=3,enum=1,tj="jf",value=750,pool={38,39,40},poolG={38,39,40}},
                {index=4,chargeTypeCN=1,chargeCN={17,16},chargeTypeGEM=1,chargeGEM={4,3},max=3,enum=1,tj="jf",value=1000,pool={41,42,43},poolG={41,42,43}},
                {index=5,chargeTypeCN=1,chargeCN={21},chargeTypeGEM=1,chargeGEM={6},max=2,enum=0,pool={44,45,46},poolG={44,45,46}},
            },
        },
        --礼包定制池
        -- num : 可选道具数量
        -- res : 是否可重复选择(0-否，1-是)
        -- prop : 选择内容
        pool1={
            [1]={num=1,res=0,prop={p={{p5955=10,index=1},{p4202=1,index=2},{p5792=1,index=3},{p5803=1,index=4},{p6355=20,index=5}}}},
            [2]={num=1,res=0,prop={p={{p20=5,index=1},{p19=20,index=2},{p4201=25,index=3}},overload={{exp=500,index=4}}}},
            [3]={num=1,res=0,prop={p={{p5955=25,index=1},{p4202=2,index=2},{p5792=4,index=3},{p5804=1,index=4}}}},
            [4]={num=1,res=0,prop={p={{p5803=1,index=1},{p6355=25,index=2}}}},
            [5]={num=1,res=0,prop={p={{p20=15,index=1},{p19=50,index=2},{p4201=60,index=3}},overload={{exp=1000,index=4}}}},
            [6]={num=1,res=0,prop={p={{p5953=50,index=1},{p4202=6,index=2},{p5792=12,index=3},{p7143=3,index=4},{p5806=1,index=5}}}},
            [7]={num=1,res=0,prop={p={{p5805=2,index=1},{p6355=100,index=2}}}},
            [8]={num=1,res=0,prop={p={{p20=30,index=1},{p3302=5,index=2},{p19=100,index=3},{p4201=120,index=4}},overload={{exp=2000,index=5}}}},
            [9]={num=1,res=0,prop={p={{p5861=135,index=1},{p4202=22,index=2},{p5776=1,index=3},{p5775=1,index=4},{p7145=4,index=5},{p5808=2,index=6}}}},
            [10]={num=1,res=0,prop={p={{p5807=1,index=1},{p7144=2,index=2},{p6355=110,index=3}}}},
            [11]={num=1,res=0,prop={p={{p20=50,index=1},{p3303=1,index=2},{p3302=10,index=3},{p19=175,index=4},{p4201=200,index=5}},overload={{exp=3500,index=6}}}},
            [12]={num=1,res=0,prop={p={{p5861=550,index=1},{p4202=90,index=2},{p7144=60,index=3},{p7145=20,index=4},{p6154=20,index=5}}}},
            [13]={num=1,res=0,prop={p={{p5808=2,index=1},{p5807=5,index=2},{p6355=500,index=3}}}},
            [14]={num=1,res=0,prop={p={{p20=250,index=1},{p3303=5,index=2},{p3302=50,index=3},{p19=800,index=4},{p4201=1000,index=5}},overload={{exp=16000,index=6}}}},
            [15]={num=1,res=0,prop={p={{p5955=30,index=1},{p4202=2,index=2},{p5792=5,index=3},{p5803=3,index=4},{p6355=75,index=5}}}},
            [16]={num=1,res=0,prop={p={{p20=10,index=1},{p19=40,index=2},{p4201=50,index=3}},overload={{exp=800,index=4}}}},
            [17]={num=1,res=0,prop={p={{p6767=2,index=1},{p5955=10,index=2},{p4960=2,index=3}}}},
            [18]={num=1,res=0,prop={p={{p4961=4,index=1}},ten={{exp=1500,index=2}}}},
            [19]={num=1,res=0,prop={p={{p6767=6,index=1},{p5955=30,index=2}}}},
            [20]={num=1,res=0,prop={p={{p4960=1,index=1},{p4961=10,index=2}},ten={{x13=3,index=3}}}},
            [21]={num=1,res=0,prop={p={{p20=15,index=1},{p19=50,index=2}},ten={{exp=5000,index=3}}}},
            [22]={num=1,res=0,prop={p={{p6767=25,index=1},{p6045=3,index=2}}}},
            [23]={num=1,res=0,prop={p={{p5953=10,index=1},{p4960=3,index=2},{p4961=30,index=3}},ten={{x13=7,index=4}}}},
            [24]={num=1,res=0,prop={p={{p20=30,index=1},{p3302=5,index=2},{p19=100,index=3}},ten={{exp=10000,index=4}}}},
            [25]={num=1,res=0,prop={p={{p6767=50,index=1},{p6045=6,index=2}}}},
            [26]={num=1,res=0,prop={p={{p5861=50,index=1},{p4960=25,index=2},{p4961=225,index=3}},ten={{x13=55,index=4}}}},
            [27]={num=1,res=0,prop={p={{p20=100,index=1},{p3303=2,index=2},{p3302=20,index=3},{p19=350,index=4}},ten={{exp=32000,index=5}}}},
            [28]={num=1,res=0,prop={p={{p6767=200,index=1},{p6045=25,index=2}}}},
            [29]={num=1,res=0,prop={p={{p5861=200,index=1},{p4960=100,index=2},{p4961=900,index=3}}}},
            [30]={num=1,res=0,prop={p={{p20=250,index=1},{p3303=5,index=2},{p3302=50,index=3},{p19=850,index=4}},ten={{exp=80000,index=5},{x13=50,index=6}}}},
            [31]={num=1,res=0,prop={p={{p6767=6,index=1},{p5955=30,index=2},{p4960=7,index=3}}}},
            [32]={num=1,res=0,prop={p={{p4961=12,index=1}},ten={{exp=5000,index=2}}}},
            [33]={num=1,res=0,prop={p={{p5955=10,index=1},{p6767=2,index=2},{p4202=1,index=3},{p4960=2,index=4}}}},
            [34]={num=1,res=0,prop={p={{p6355=5,index=1},{p4201=20,index=2}},overload={{exp=300,index=3}},ten={{exp=1500,index=4}}}},
            [35]={num=1,res=0,prop={p={{p5955=30,index=1},{p6767=6,index=2},{p4202=2,index=3},{p4960=7,index=4}}}},
            [36]={num=1,res=0,prop={p={{p6355=25,index=1},{p4201=100,index=2},{p5803=1,index=3}}}},
            [37]={num=1,res=0,prop={p={{p20=15,index=1},{p19=50,index=2}},overload={{exp=1000,index=3}},ten={{exp=5000,index=4}}}},
            [38]={num=1,res=0,prop={p={{p6767=25,index=1},{p4202=10,index=2},{p7145=2,index=3},{p7144=5,index=4}}}},
            [39]={num=1,res=0,prop={p={{p5953=10,index=1},{p4960=3,index=2},{p5803=1,index=3},{p6355=40,index=4},{p4201=150,index=5}}}},
            [40]={num=1,res=0,prop={p={{p20=15,index=1},{p3302=2,index=2},{p19=50,index=3}},overload={{exp=1000,index=4}},ten={{exp=5000,index=5}}}},
            [41]={num=1,res=0,prop={p={{p6767=60,index=1},{p4202=22,index=2},{p7145=5,index=3},{p7144=15,index=4}}}},
            [42]={num=1,res=0,prop={p={{p5861=25,index=1},{p4960=12,index=2},{p6045=1,index=3},{p5804=2,index=4},{p5805=2,index=5},{p6355=140,index=6}}}},
            [43]={num=1,res=0,prop={p={{p20=100,index=1},{p3303=2,index=2},{p3302=20,index=3},{p19=350,index=4}},overload={{exp=7000,index=5}},ten={{exp=35000,index=6}}}},
            [44]={num=1,res=0,prop={p={{p6767=220,index=1},{p4202=80,index=2},{p7145=15,index=3},{p7144=55,index=4},{p6154=20,index=5}}}},
            [45]={num=1,res=0,prop={p={{p5861=160,index=1},{p4960=80,index=2},{p6045=9,index=3},{p5808=3,index=4},{p5807=8,index=5},{p4201=3600,index=6}}}},
            [46]={num=1,res=0,prop={p={{p20=250,index=1},{p3303=5,index=2},{p3302=50,index=3},{p19=850,index=4}},overload={{exp=17000,index=5}},ten={{exp=80000,index=6}}}},
            [47]={num=1,res=0,prop={p={{p5955=30,index=1},{p6767=6,index=2},{p4202=2,index=3},{p4960=7,index=4}}}},
            [48]={num=1,res=0,prop={p={{p20=10,index=1},{p19=40,index=2},{p6355=12,index=3},{p4201=50,index=4}},overload={{exp=800,index=5}},ten={{exp=4000,index=6}}}},
        },
        --兑换商店商品
        -- id : 
        -- type : 消耗类型（1-历练币，2-金币）
        -- dj : 消耗道具
        -- db : 价格
        -- max : 限购次数
        -- rank : 限购条件（积分排行榜名次在rank以内含rank，若没有排名限制，则填0）
        -- warTech : 解锁兑换需要天梯科技对应科技id（不填表示初始就存在，与天梯科技无关）
        -- r : 奖励
        sp={
            {id=1,type=1,dj="p6663",db=999,max=3,rank=50,r={p={{p6618=1,index=1}}}},
            {id=2,type=1,dj="p6663",db=320,max=5,rank=100,r={p={{p230=1,index=1}}}},
            {id=3,type=1,dj="p6663",db=99,max=1,rank=200,r={p={{p7182=1,index=1}}}},
            {id=4,type=1,dj="p6663",db=99,max=1,rank=200,r={p={{p7183=1,index=1}}}},
            {id=5,type=1,dj="p6663",db=230,max=40,rank=200,r={p={{p6154=1,index=1}}}},
            {id=6,type=1,dj="p6663",db=270,max=40,rank=200,r={p={{p7145=1,index=1}}}},
            {id=7,type=1,dj="p6663",db=90,max=80,rank=200,r={p={{p7144=1,index=1}}}},
            {id=8,type=1,dj="p6663",db=60,max=20,rank=200,r={p={{p4202=1,index=1}}}},
            {id=9,type=1,dj="p6663",db=490,max=2,rank=200,r={p={{p5808=1,index=1}}}},
            {id=10,type=1,dj="p6663",db=180,max=2,rank=200,r={p={{p5807=1,index=1}}}},
            {id=11,type=1,dj="p6663",db=240,max=5,rank=200,r={p={{p5806=1,index=1}}}},
            {id=12,type=1,dj="p6663",db=90,max=5,rank=200,r={p={{p5805=1,index=1}}}},
            {id=13,type=1,dj="p6663",db=140,max=10,rank=200,warTech="t2002",r={p={{p8010=5,index=1}}}},
            {id=14,type=1,dj="p6663",db=60,max=40,rank=200,warTech="t2002",r={p={{p8011=10,index=1}}}},
            {id=15,type=1,dj="p6663",db=20,max=100,rank=0,r={p={{p4961=10,index=1}}}},
            {id=16,type=1,dj="p6663",db=20,max=100,rank=0,r={p={{p4960=1,index=1}}}},
            {id=17,type=1,dj="p6663",db=20,max=100,rank=0,r={p={{p4961=10,index=1}}}},
            {id=18,type=1,dj="p6663",db=20,max=100,rank=0,r={p={{p4960=1,index=1}}}},
            {id=19,type=1,dj="p6663",db=20,max=100,rank=0,r={p={{p6355=10,index=1}}}},
            {id=20,type=1,dj="p6663",db=20,max=100,rank=0,r={p={{p4201=50,index=1}}}},
            {id=21,type=1,dj="p6663",db=10,max=999,rank=0,r={overload={{exp=500,index=1}}}},
            {id=22,type=1,dj="p6663",db=10,max=999,rank=0,r={ten={{exp=1000,index=1}}}},
        },
    },
    [6]={
        --备注
        --主题持续时间，活动开启时开始计算；主题任务持续时间、竞技场主题持续时间、竞技排行榜周期持续时间由该字段控制
        --主题持续时间到期后，活动主题刷新切换至一下主题，由生效系统切换时间字段控制切换至，最后一个主题持续至活动结束；主题刷新后，任务组及进度奖励更换，竞技场生效系统更换，竞技排行榜结算，挑战次数重置
        --积分找回持续时间，改字段只控制允许积分找回的时间段，不涉及奖励找回
        
        --活动类型
        _activeCfg=true,
        
        --活动排序id
        sortId=233,
        
        --活动类型
        type=1,
        
        --活动预告时间
        yg=86400,
        
        --活动开启天数
        kf=8,
        
        --是否可选择主题（1可选，0不可选）
        kx=1,
        
        --玩家参与等级限制
        lv=65,
        
        --积分排行榜积分限制（上榜门槛）
        Jk=1000,
        
        --竞技排行榜积分限制（上榜门槛）
        mk=1000,
        
        --兑换商店开启时间点（从活动开始时计算；商店开启时间点前，玩家仅可预览商店）
        skq=172800,
        
        --兑换商店兑换时间（秒，从兑换商店开启时计算；期间内玩家可自有兑换商品）
        dh=518400,
        
        --初始挑战次数
        tz=10,
        
        --每恢复一次挑战次数所需时间（秒）
        hf=7200,
        
        --购买挑战次数上限
        gm=-1,
        
        --单次购买挑战次数
        atz=5,
        
        --购买挑战次数价格
        mtz={100,300,500,800,1100,1500},
        
        --换一批CD时间（单位：秒）
        hyp=5,
        
        --带兵基数
        dbl=1000,
        
        --兑兵比例（1：x）填入值为x
        exchange=200,
        
        --可上阵最低等级战舰
        troopLevel=5.5,
        
        --单次匹配对手数量
        pp=5,
        
        --初始积分
        initScore=1000,
        
        --奖励预览
        -- zt : 主题
        -- r : 奖励
        yl={
            {zt={1},r={p={{p8019=0,index=1},{p8020=0,index=2},{p419=0,index=3},{p6620=0,index=4},{p5861=0,index=5},{p6663=0,index=6},{p4822=0,index=7},{p804=0,index=8}}}},
            {zt={2},r={p={{p6884=0,index=1},{p6886=0,index=2},{p419=0,index=3},{p6620=0,index=4},{p5861=0,index=5},{p6663=0,index=6},{p6654=0,index=7},{p5752=0,index=8}}}},
            {zt={3},r={p={{p55=0,index=1},{p6620=0,index=2},{p5861=0,index=3},{p6663=0,index=4},{p6065=0,index=5}}}},
        },
        --本期生效系统（1=海兵方阵，2=异星科技，3=异星武器+宝石，4=异星战略,5=组件，6=战争指挥部,7=超级装备+装备科技，8=指挥官徽章，9=战机系统，10=补给舰系统，11=配件）
        -- id : 生效系统
        -- r : 选择奖励
        ti={
            {id={11},r={e={{p4=6000,index=1}}}},
            {id={5},r={tac={{exp=6000,index=1}}}},
            {id={5,11},r={p={{p20=20,index=1}}}},
        },
        --任务排序（仅前端数据统计使用）
        rwg={
            [1]={"lt1","lt2","lt3","lt4"},
            [2]={"lt1","lt2","lt3","lt4"},
            [3]={"lt1","lt2","lt3","lt4"},
        },
        
        --历练任务（lt1=在本主题下挑战x次；lt2=在本主题下累计胜利x次；lt3=在本主题下连续胜利x次；lt4=在本主题下购买x次任意特惠礼包）
        -- num : 参数1
        -- value2 : 参数2（特殊任务会包含2个参数)
        -- xj : 推荐星级
        -- zt : 主题图（icon1-竞技场任务主题图，icon2-坦克兵种任务主题图，icon3-通用任务主题图，icon4-付费任务主题图）
        -- point : 积分
        -- r : 奖励
        rw={
            [1]={
                lt1={
                    {num=1,xj=1,zt="icon1",point=5,r={e={{p4=600,index=3}},p={{p6663=8,index=2}},lldj={{j1=5,index=1}}}},
                    {num=3,xj=1,zt="icon1",point=10,r={e={{p4=600,index=3}},p={{p6663=8,index=2}},lldj={{j1=10,index=1}}}},
                    {num=5,xj=1,zt="icon1",point=15,r={e={{p4=600,index=3}},p={{p6663=8,index=2}},lldj={{j1=15,index=1}}}},
                    {num=10,xj=2,zt="icon1",point=20,r={e={{p4=900,index=3}},p={{p6663=10,index=2}},lldj={{j1=20,index=1}}}},
                    {num=15,xj=2,zt="icon1",point=25,r={e={{p4=900,index=3}},p={{p6663=15,index=2}},lldj={{j1=25,index=1}}}},
                    {num=20,xj=2,zt="icon1",point=30,r={e={{p4=1000,index=3}},p={{p6663=18,index=2}},lldj={{j1=30,index=1}}}},
                    {num=25,xj=3,zt="icon1",point=35,r={e={{p4=1500,index=3}},p={{p6663=20,index=2}},lldj={{j1=35,index=1}}}},
                    {num=30,xj=3,zt="icon1",point=40,r={e={{p4=1500,index=3}},p={{p6663=20,index=2}},lldj={{j1=40,index=1}}}},
                    {num=40,xj=3,zt="icon1",point=45,r={e={{p4=1500,index=3}},p={{p6663=22,index=2}},lldj={{j1=45,index=1}}}},
                    {num=50,xj=3,zt="icon1",point=50,r={e={{p4=1500,index=3}},p={{p6663=22,index=2}},lldj={{j1=50,index=1}}}},
                },
                lt2={
                    {num=1,xj=2,zt="icon2",point=5,r={e={{p3=12,index=3}},p={{p6663=8,index=2}},lldj={{j1=5,index=1}}}},
                    {num=2,xj=2,zt="icon2",point=10,r={e={{p3=12,index=3}},p={{p6663=8,index=2}},lldj={{j1=10,index=1}}}},
                    {num=3,xj=2,zt="icon2",point=15,r={e={{p3=12,index=3}},p={{p6663=8,index=2}},lldj={{j1=15,index=1}}}},
                    {num=5,xj=3,zt="icon2",point=20,r={e={{p3=18,index=3}},p={{p6663=10,index=2}},lldj={{j1=20,index=1}}}},
                    {num=8,xj=3,zt="icon2",point=25,r={e={{p3=18,index=3}},p={{p6663=15,index=2}},lldj={{j1=25,index=1}}}},
                    {num=10,xj=3,zt="icon2",point=30,r={e={{p3=20,index=3}},p={{p6663=18,index=2}},lldj={{j1=30,index=1}}}},
                    {num=15,xj=4,zt="icon2",point=35,r={e={{p3=30,index=3}},p={{p6663=20,index=2}},lldj={{j1=35,index=1}}}},
                    {num=20,xj=4,zt="icon2",point=40,r={e={{p3=30,index=3}},p={{p6663=20,index=2}},lldj={{j1=40,index=1}}}},
                    {num=25,xj=4,zt="icon2",point=45,r={e={{p3=30,index=3}},p={{p6663=22,index=2}},lldj={{j1=45,index=1}}}},
                    {num=30,xj=4,zt="icon2",point=50,r={e={{p3=30,index=3}},p={{p6663=22,index=2}},lldj={{j1=50,index=1}}}},
                },
                lt3={
                    {num=1,xj=3,zt="icon3",point=20,r={e={{p2=5,index=3}},p={{p6663=12,index=2}},lldj={{j1=20,index=1}}}},
                    {num=2,xj=3,zt="icon3",point=20,r={e={{p2=5,index=3}},p={{p6663=12,index=2}},lldj={{j1=20,index=1}}}},
                    {num=3,xj=4,zt="icon3",point=20,r={e={{p2=5,index=3}},p={{p6663=12,index=2}},lldj={{j1=20,index=1}}}},
                    {num=5,xj=4,zt="icon3",point=40,r={e={{p2=5,index=3}},p={{p6663=18,index=2}},lldj={{j1=40,index=1}}}},
                    {num=8,xj=5,zt="icon3",point=60,r={e={{p2=5,index=3}},p={{p6663=22,index=2}},lldj={{j1=60,index=1}}}},
                    {num=10,xj=5,zt="icon3",point=40,r={e={{p2=5,index=3}},p={{p6663=30,index=2}},lldj={{j1=40,index=1}}}},
                },
                lt4={
                    {num=1,xj=5,zt="icon4",point=100,r={p={{p6663=15,index=2},{p5955=5,index=3}},lldj={{j1=100,index=1}}}},
                    {num=2,xj=5,zt="icon4",point=100,r={p={{p6663=15,index=2},{p5953=5,index=3}},lldj={{j1=100,index=1}}}},
                    {num=3,xj=5,zt="icon4",point=100,r={p={{p6663=15,index=2},{p5953=5,index=3}},lldj={{j1=100,index=1}}}},
                    {num=4,xj=5,zt="icon4",point=100,r={p={{p6663=15,index=2},{p5953=5,index=3}},lldj={{j1=100,index=1}}}},
                    {num=6,xj=5,zt="icon4",point=100,r={p={{p6663=30,index=2},{p5861=10,index=3}},lldj={{j1=100,index=1}}}},
                    {num=8,xj=5,zt="icon4",point=100,r={p={{p6663=30,index=2},{p5861=10,index=3}},lldj={{j1=100,index=1}}}},
                    {num=10,xj=5,zt="icon4",point=100,r={p={{p6663=30,index=2},{p5861=10,index=3}},lldj={{j1=100,index=1}}}},
                },
            },
            [2]={
                lt1={
                    {num=1,xj=1,zt="icon1",point=5,r={p={{p6663=8,index=2}},lldj={{j1=5,index=1}},tac={{exp=500,index=3}}}},
                    {num=3,xj=1,zt="icon1",point=10,r={p={{p6663=8,index=2}},lldj={{j1=10,index=1}},tac={{exp=500,index=3}}}},
                    {num=5,xj=1,zt="icon1",point=15,r={p={{p6663=8,index=2}},lldj={{j1=15,index=1}},tac={{exp=500,index=3}}}},
                    {num=10,xj=2,zt="icon1",point=20,r={p={{p6663=10,index=2}},lldj={{j1=20,index=1}},tac={{exp=600,index=3}}}},
                    {num=15,xj=2,zt="icon1",point=25,r={p={{p6663=15,index=2}},lldj={{j1=25,index=1}},tac={{exp=600,index=3}}}},
                    {num=20,xj=2,zt="icon1",point=30,r={p={{p6663=18,index=2}},lldj={{j1=30,index=1}},tac={{exp=700,index=3}}}},
                    {num=25,xj=3,zt="icon1",point=35,r={p={{p6663=20,index=2}},lldj={{j1=35,index=1}},tac={{exp=1000,index=3}}}},
                    {num=30,xj=3,zt="icon1",point=40,r={p={{p6663=20,index=2}},lldj={{j1=40,index=1}},tac={{exp=1000,index=3}}}},
                    {num=40,xj=3,zt="icon1",point=45,r={p={{p6663=22,index=2}},lldj={{j1=45,index=1}},tac={{exp=1000,index=3}}}},
                    {num=50,xj=3,zt="icon1",point=50,r={p={{p6663=22,index=2}},lldj={{j1=50,index=1}},tac={{exp=1000,index=3}}}},
                },
                lt2={
                    {num=1,xj=2,zt="icon2",point=5,r={p={{p6663=8,index=2},{p5751=100,index=3}},lldj={{j1=5,index=1}}}},
                    {num=2,xj=2,zt="icon2",point=10,r={p={{p6663=8,index=2},{p5751=100,index=3}},lldj={{j1=10,index=1}}}},
                    {num=3,xj=2,zt="icon2",point=15,r={p={{p6663=8,index=2},{p5751=100,index=3}},lldj={{j1=15,index=1}}}},
                    {num=5,xj=3,zt="icon2",point=20,r={p={{p6663=10,index=2},{p5751=100,index=3}},lldj={{j1=20,index=1}}}},
                    {num=8,xj=3,zt="icon2",point=25,r={p={{p6663=15,index=2},{p5751=100,index=3}},lldj={{j1=25,index=1}}}},
                    {num=10,xj=3,zt="icon2",point=30,r={p={{p6663=18,index=2},{p5751=150,index=3}},lldj={{j1=30,index=1}}}},
                    {num=15,xj=4,zt="icon2",point=35,r={p={{p6663=20,index=2},{p5751=150,index=3}},lldj={{j1=35,index=1}}}},
                    {num=20,xj=4,zt="icon2",point=40,r={p={{p6663=20,index=2},{p5751=150,index=3}},lldj={{j1=40,index=1}}}},
                    {num=25,xj=4,zt="icon2",point=45,r={p={{p6663=22,index=2},{p5751=150,index=3}},lldj={{j1=45,index=1}}}},
                    {num=30,xj=4,zt="icon2",point=50,r={p={{p6663=22,index=2},{p5751=150,index=3}},lldj={{j1=50,index=1}}}},
                },
                lt3={
                    {num=1,xj=3,zt="icon3",point=20,r={p={{p6663=12,index=2},{p5751=150,index=3}},lldj={{j1=20,index=1}}}},
                    {num=2,xj=3,zt="icon3",point=20,r={p={{p6663=12,index=2},{p5751=150,index=3}},lldj={{j1=20,index=1}}}},
                    {num=3,xj=4,zt="icon3",point=20,r={p={{p6663=12,index=2},{p5751=150,index=3}},lldj={{j1=20,index=1}}}},
                    {num=5,xj=4,zt="icon3",point=40,r={p={{p6663=18,index=2},{p5751=150,index=3}},lldj={{j1=40,index=1}}}},
                    {num=8,xj=5,zt="icon3",point=60,r={p={{p6663=22,index=2},{p5751=150,index=3}},lldj={{j1=60,index=1}}}},
                    {num=10,xj=5,zt="icon3",point=40,r={p={{p6663=30,index=2},{p5751=150,index=3}},lldj={{j1=40,index=1}}}},
                },
                lt4={
                    {num=1,xj=5,zt="icon4",point=100,r={p={{p6663=15,index=2},{p5955=5,index=3}},lldj={{j1=100,index=1}}}},
                    {num=2,xj=5,zt="icon4",point=100,r={p={{p6663=15,index=2},{p5953=5,index=3}},lldj={{j1=100,index=1}}}},
                    {num=3,xj=5,zt="icon4",point=100,r={p={{p6663=15,index=2},{p5953=5,index=3}},lldj={{j1=100,index=1}}}},
                    {num=4,xj=5,zt="icon4",point=100,r={p={{p6663=15,index=2},{p5953=5,index=3}},lldj={{j1=100,index=1}}}},
                    {num=6,xj=5,zt="icon4",point=100,r={p={{p6663=30,index=2},{p5861=10,index=3}},lldj={{j1=100,index=1}}}},
                    {num=8,xj=5,zt="icon4",point=100,r={p={{p6663=30,index=2},{p5861=10,index=3}},lldj={{j1=100,index=1}}}},
                    {num=10,xj=5,zt="icon4",point=100,r={p={{p6663=30,index=2},{p5861=10,index=3}},lldj={{j1=100,index=1}}}},
                },
            },
            [3]={
                lt1={
                    {num=1,xj=1,zt="icon1",point=5,r={p={{p6663=8,index=2},{p5935=1,index=3}},lldj={{j1=5,index=1}}}},
                    {num=3,xj=1,zt="icon1",point=10,r={p={{p6663=8,index=2},{p5935=1,index=3}},lldj={{j1=10,index=1}}}},
                    {num=5,xj=1,zt="icon1",point=15,r={p={{p6663=8,index=2},{p5935=1,index=3}},lldj={{j1=15,index=1}}}},
                    {num=10,xj=2,zt="icon1",point=20,r={p={{p6663=10,index=2},{p5935=1,index=3},{p6065=2,index=4}},lldj={{j1=20,index=1}}}},
                    {num=15,xj=2,zt="icon1",point=25,r={p={{p6663=15,index=2},{p5935=1,index=3},{p6065=2,index=4}},lldj={{j1=25,index=1}}}},
                    {num=20,xj=2,zt="icon1",point=30,r={p={{p6663=18,index=2},{p5935=1,index=3},{p6065=2,index=4}},lldj={{j1=30,index=1}}}},
                    {num=25,xj=3,zt="icon1",point=35,r={p={{p6663=20,index=2},{p5954=1,index=3},{p6065=3,index=4}},lldj={{j1=35,index=1}}}},
                    {num=30,xj=3,zt="icon1",point=40,r={p={{p6663=20,index=2},{p5954=1,index=3},{p6065=4,index=4}},lldj={{j1=40,index=1}}}},
                    {num=40,xj=3,zt="icon1",point=45,r={p={{p6663=22,index=2},{p5954=1,index=3},{p6065=5,index=4}},lldj={{j1=45,index=1}}}},
                    {num=50,xj=3,zt="icon1",point=50,r={p={{p6663=22,index=2},{p5954=1,index=3},{p6065=5,index=4}},lldj={{j1=50,index=1}}}},
                },
                lt2={
                    {num=1,xj=2,zt="icon2",point=5,r={p={{p6663=8,index=2},{p5935=1,index=3}},lldj={{j1=5,index=1}}}},
                    {num=2,xj=2,zt="icon2",point=10,r={p={{p6663=8,index=2},{p5935=1,index=3}},lldj={{j1=10,index=1}}}},
                    {num=3,xj=2,zt="icon2",point=15,r={p={{p6663=8,index=2},{p5935=1,index=3}},lldj={{j1=15,index=1}}}},
                    {num=5,xj=3,zt="icon2",point=20,r={p={{p6663=10,index=2},{p5935=1,index=3},{p6065=2,index=4}},lldj={{j1=20,index=1}}}},
                    {num=8,xj=3,zt="icon2",point=25,r={p={{p6663=15,index=2},{p5935=1,index=3},{p6065=2,index=4}},lldj={{j1=25,index=1}}}},
                    {num=10,xj=3,zt="icon2",point=30,r={p={{p6663=18,index=2},{p5935=1,index=3},{p6065=2,index=4}},lldj={{j1=30,index=1}}}},
                    {num=15,xj=4,zt="icon2",point=35,r={p={{p6663=20,index=2},{p5954=1,index=3},{p6065=3,index=4}},lldj={{j1=35,index=1}}}},
                    {num=20,xj=4,zt="icon2",point=40,r={p={{p6663=20,index=2},{p5954=1,index=3},{p6065=4,index=4}},lldj={{j1=40,index=1}}}},
                    {num=25,xj=4,zt="icon2",point=45,r={p={{p6663=22,index=2},{p5954=1,index=3},{p6065=5,index=4}},lldj={{j1=45,index=1}}}},
                    {num=30,xj=4,zt="icon2",point=50,r={p={{p6663=22,index=2},{p5954=1,index=3},{p6065=5,index=4}},lldj={{j1=50,index=1}}}},
                },
                lt3={
                    {num=1,xj=3,zt="icon3",point=20,r={p={{p6663=12,index=2},{p5935=1,index=3},{p6065=2,index=4}},lldj={{j1=20,index=1}}}},
                    {num=2,xj=3,zt="icon3",point=20,r={p={{p6663=12,index=2},{p5935=1,index=3},{p6065=3,index=4}},lldj={{j1=20,index=1}}}},
                    {num=3,xj=4,zt="icon3",point=20,r={p={{p6663=12,index=2},{p5935=1,index=3},{p6065=4,index=4}},lldj={{j1=20,index=1}}}},
                    {num=5,xj=4,zt="icon3",point=40,r={p={{p6663=18,index=2},{p5954=1,index=3},{p6065=5,index=4}},lldj={{j1=40,index=1}}}},
                    {num=8,xj=5,zt="icon3",point=60,r={p={{p6663=22,index=2},{p5954=1,index=3},{p6065=5,index=4}},lldj={{j1=60,index=1}}}},
                    {num=10,xj=5,zt="icon3",point=40,r={p={{p6663=30,index=2},{p5954=2,index=3},{p6065=5,index=4}},lldj={{j1=40,index=1}}}},
                },
                lt4={
                    {num=1,xj=5,zt="icon4",point=100,r={p={{p6663=15,index=2},{p5955=5,index=3}},lldj={{j1=100,index=1}}}},
                    {num=2,xj=5,zt="icon4",point=100,r={p={{p6663=15,index=2},{p5953=5,index=3}},lldj={{j1=100,index=1}}}},
                    {num=3,xj=5,zt="icon4",point=100,r={p={{p6663=15,index=2},{p5953=5,index=3}},lldj={{j1=100,index=1}}}},
                    {num=4,xj=5,zt="icon4",point=100,r={p={{p6663=15,index=2},{p5953=5,index=3}},lldj={{j1=100,index=1}}}},
                    {num=6,xj=5,zt="icon4",point=100,r={p={{p6663=30,index=2},{p5861=10,index=3}},lldj={{j1=100,index=1}}}},
                    {num=8,xj=5,zt="icon4",point=100,r={p={{p6663=30,index=2},{p5861=10,index=3}},lldj={{j1=100,index=1}}}},
                    {num=10,xj=5,zt="icon4",point=100,r={p={{p6663=30,index=2},{p5861=10,index=3}},lldj={{j1=100,index=1}}}},
                },
            },
        },
        --进度奖励
        -- mb : 目标积分
        -- id : buff
        -- value : 加成值（百分比）
        -- zs : 是否展示首个道具
        -- r : 奖励
        jd={
            [1]={
                {mb=100,id="dmg",value=0.05,zs=0,r={e={{p2=25,index=2},{p3=125,index=3}},p={{p6663=30,index=1}},lldj={{b1=1,index=4}}}},
                {mb=200,id="dmg",value=0.06,zs=0,r={e={{p2=25,index=3},{p3=125,index=4}},p={{p6663=40,index=1},{p8011=5,index=2}},lldj={{b2=1,index=5}}}},
                {mb=350,id="dmg",value=0.07,zs=1,r={e={{p1=20,index=4},{p2=40,index=5}},p={{p6663=55,index=2},{p8011=5,index=3}},lldj={{p1=1,index=1},{b3=1,index=6}}}},
                {mb=500,id="dmg",value=0.08,zs=1,r={e={{p1=25,index=4},{p2=45,index=5}},p={{p6663=70,index=2},{p8011=10,index=3}},lldj={{p2=1,index=1},{b4=1,index=6}}}},
                {mb=750,id="dmg",value=0.09,zs=1,r={e={{p1=32,index=5}},p={{p6663=100,index=2},{p8011=10,index=3},{p4822=8,index=4}},lldj={{p3=1,index=1},{b5=1,index=6}}}},
                {mb=1000,id="dmg",value=0.1,zs=1,r={e={{p1=32,index=6}},p={{p8020=1,index=1},{p6663=120,index=3},{p8011=20,index=4},{p4822=8,index=5}},lldj={{p4=1,index=2},{b6=1,index=7}}}},
            },
            [2]={
                {mb=100,id="dmg_reduce",value=0.05,zs=0,r={p={{p6663=30,index=1},{p5752=2,index=2},{p5751=500,index=3}},lldj={{b7=1,index=4}}}},
                {mb=200,id="dmg_reduce",value=0.06,zs=0,r={p={{p6663=40,index=1},{p8011=5,index=2},{p5752=2,index=3},{p5751=600,index=4}},lldj={{b8=1,index=5}}}},
                {mb=350,id="dmg_reduce",value=0.07,zs=1,r={p={{p6663=55,index=2},{p8011=5,index=3},{p5752=4,index=4},{p6656=2,index=5}},lldj={{p1=1,index=1},{b9=1,index=6}}}},
                {mb=500,id="dmg_reduce",value=0.08,zs=1,r={p={{p6663=70,index=2},{p8011=10,index=3},{p5752=5,index=4},{p6656=2,index=5}},lldj={{p2=1,index=1},{b10=1,index=6}}}},
                {mb=750,id="dmg_reduce",value=0.09,zs=1,r={p={{p6663=100,index=2},{p8011=10,index=3},{p5752=6,index=4},{p6698=6,index=5}},lldj={{p3=1,index=1},{b11=1,index=6}}}},
                {mb=1000,id="dmg_reduce",value=0.1,zs=1,r={p={{p6886=1,index=1},{p6663=120,index=3},{p8011=20,index=4},{p5752=6,index=5},{p6698=6,index=6}},lldj={{p4=1,index=2},{b12=1,index=7}}}},
            },
            [3]={
                {mb=100,zs=0,r={p={{p6663=30,index=1},{p6066=50,index=2},{p6331=5,index=3}}}},
                {mb=200,zs=0,r={p={{p6663=40,index=1},{p5955=10,index=2},{p8011=10,index=3},{p6066=60,index=4},{p6331=5,index=5}}}},
                {mb=350,zs=1,r={p={{p6663=55,index=2},{p5953=10,index=3},{p8011=10,index=4},{p6066=70,index=5},{p6333=10,index=6}},lldj={{p1=1,index=1}}}},
                {mb=500,zs=1,r={p={{p6663=70,index=2},{p5861=15,index=3},{p8011=20,index=4},{p6066=80,index=5},{p6333=10,index=6}},lldj={{p2=1,index=1}}}},
                {mb=750,zs=1,r={p={{p6663=100,index=2},{p5861=20,index=3},{p8011=20,index=4},{p6066=90,index=5},{p6333=15,index=6}},lldj={{p3=1,index=1}}}},
                {mb=1000,zs=1,r={p={{p6663=120,index=2},{p5861=25,index=3},{p8011=40,index=4},{p6066=100,index=5},{p6333=20,index=6}},lldj={{p4=1,index=1}}}},
            },
        },
        --前端buff参数展示输出
        itemValueTb={
            b100={0,0},
            b200={0,0},
            b1={1,0.05},
            b2={2,0.06},
            b3={3,0.07},
            b4={4,0.08},
            b5={5,0.09},
            b6={6,0.1},
            b7={1,0.05},
            b8={2,0.06},
            b9={3,0.07},
            b10={4,0.08},
            b11={5,0.09},
            b12={6,0.1},
            p1={cn={8,7},gem={8,1}},
            p2={cn={11,10},gem={2,9}},
            p3={cn={14,13},gem={3,7}},
            p4={cn={17,16},gem={4,3}},
        },
        
        --竞技场排行榜奖励(51及51名后的玩家均为统一档奖励）
        -- mc : 名次
        -- r : 奖励
        pre={
            [1]={
                {mc={1,1},r={p={{p6663=1400,index=1},{p8019=1,index=2},{p419=5,index=3},{p6620=5,index=4},{p4822=16,index=5},{p5195=120,index=6}}}},
                {mc={2,3},r={p={{p6663=1200,index=1},{p8019=1,index=2},{p419=3,index=3},{p6620=3,index=4},{p4822=8,index=5},{p5195=120,index=6}}}},
                {mc={4,5},r={p={{p6663=1170,index=1},{p8019=1,index=2},{p419=2,index=3},{p6620=1,index=4},{p4822=8,index=5},{p5195=120,index=6}}}},
                {mc={6,10},r={p={{p6663=980,index=1},{p419=1,index=2},{p4822=4,index=3},{p5195=120,index=4}}}},
                {mc={11,20},r={p={{p6663=700,index=1},{p6480=1,index=2},{p5195=120,index=3}}}},
                {mc={21,30},r={p={{p6663=560,index=1},{p418=3,index=2},{p5195=100,index=3}}}},
                {mc={31,50},r={p={{p6663=420,index=1},{p418=1,index=2},{p5195=75,index=3}}}},
                {mc={51,100},r={p={{p6663=336,index=1},{p5195=60,index=2}}}},
                {mc={101,200},r={p={{p6663=280,index=1},{p5195=50,index=2}}}},
                {mc={201,999999},r={p={{p6663=140,index=1},{p5195=25,index=2}}}},
            },
            [2]={
                {mc={1,1},r={p={{p6663=1400,index=1},{p6884=1,index=2},{p419=5,index=3},{p6620=5,index=4},{p6654=8,index=5},{p5752=16,index=6}}}},
                {mc={2,3},r={p={{p6663=1200,index=1},{p6884=1,index=2},{p419=3,index=3},{p6620=3,index=4},{p6654=4,index=5},{p5752=16,index=6}}}},
                {mc={4,5},r={p={{p6663=1170,index=1},{p6884=1,index=2},{p419=2,index=3},{p6620=1,index=4},{p6654=4,index=5},{p5752=16,index=6}}}},
                {mc={6,10},r={p={{p6663=980,index=1},{p419=1,index=2},{p6654=2,index=3},{p5752=16,index=4}}}},
                {mc={11,20},r={p={{p6663=700,index=1},{p6480=1,index=2},{p5752=15,index=3}}}},
                {mc={21,30},r={p={{p6663=560,index=1},{p418=3,index=2},{p5752=12,index=3}}}},
                {mc={31,50},r={p={{p6663=420,index=1},{p418=1,index=2},{p5752=9,index=3}}}},
                {mc={51,100},r={p={{p6663=336,index=1},{p5752=7,index=2}}}},
                {mc={101,200},r={p={{p6663=280,index=1},{p5752=6,index=2}}}},
                {mc={201,999999},r={p={{p6663=140,index=1},{p5752=3,index=2}}}},
            },
            [3]={
                {mc={1,1},r={p={{p6663=1400,index=1},{p6620=5,index=2},{p8010=100,index=3},{p4822=8,index=4},{p6654=4,index=5},{p5752=5,index=6}}}},
                {mc={2,3},r={p={{p6663=1200,index=1},{p6620=3,index=2},{p8010=80,index=3},{p4822=4,index=4},{p6654=2,index=5},{p5752=5,index=6}}}},
                {mc={4,5},r={p={{p6663=1170,index=1},{p6620=1,index=2},{p8010=60,index=3},{p4822=4,index=4},{p6654=2,index=5},{p5752=5,index=6}}}},
                {mc={6,10},r={p={{p6663=980,index=1},{p8010=40,index=2},{p4822=2,index=3},{p6654=1,index=4},{p5752=5,index=5}}}},
                {mc={11,20},r={p={{p6663=700,index=1},{p8010=30,index=2},{p5195=18,index=3},{p5752=5,index=4}}}},
                {mc={21,50},r={p={{p6663=560,index=1},{p8010=20,index=2},{p5195=18,index=3},{p5752=5,index=4}}}},
                {mc={51,100},r={p={{p6663=420,index=1},{p8010=10,index=2},{p5195=18,index=3},{p5752=5,index=4}}}},
                {mc={101,200},r={p={{p6663=336,index=1},{p5195=18,index=2},{p5752=5,index=3}}}},
                {mc={201,500},r={p={{p6663=280,index=1},{p5195=15,index=2},{p5752=4,index=3}}}},
                {mc={501,999999},r={p={{p6663=140,index=1},{p5195=8,index=2},{p5752=2,index=3}}}},
            },
        },
        --礼包(jf-任务积分到达num分,前端显示折扣数为后RMB/折扣前RMB）
        -- index : 
        -- chargeTypeCN : 国内购买方式（1=直购，2=消耗钻石）
        -- chargeCN : 国内档位
        -- chargeTypeGEM : 德国购买方式（1=直购，2=消耗钻石）
        -- chargeGEM : 德国档位
        -- max : 限购次数
        -- enum : 拥有折扣次数（0-不展示，1-展示；6号宝箱固定展示宝箱内首个道具）
        -- tj : 任务参数（折扣卷获取条件）
        -- value : 任务参数
        -- pool : 定制池
        -- poolG : 定制池（德国）
        th={
            [1]={
                {index=1,chargeTypeCN=1,chargeCN={8,7},chargeTypeGEM=1,chargeGEM={8,1},max=3,enum=1,tj="jf",value=350,pool={1,2},poolG={15,16}},
                {index=2,chargeTypeCN=1,chargeCN={11,10},chargeTypeGEM=1,chargeGEM={2,9},max=3,enum=1,tj="jf",value=500,pool={3,4,5},poolG={3,4,5}},
                {index=3,chargeTypeCN=1,chargeCN={14,13},chargeTypeGEM=1,chargeGEM={3,7},max=3,enum=1,tj="jf",value=750,pool={6,7,8},poolG={6,7,8}},
                {index=4,chargeTypeCN=1,chargeCN={17,16},chargeTypeGEM=1,chargeGEM={4,3},max=3,enum=1,tj="jf",value=1000,pool={9,10,11},poolG={9,10,11}},
                {index=5,chargeTypeCN=1,chargeCN={21},chargeTypeGEM=1,chargeGEM={6},max=2,enum=0,pool={12,13,14},poolG={12,13,14}},
            },
            [2]={
                {index=1,chargeTypeCN=1,chargeCN={8,7},chargeTypeGEM=1,chargeGEM={8,1},max=3,enum=1,tj="jf",value=350,pool={17,18},poolG={31,32}},
                {index=2,chargeTypeCN=1,chargeCN={11,10},chargeTypeGEM=1,chargeGEM={2,9},max=3,enum=1,tj="jf",value=500,pool={19,20,21},poolG={19,20,21}},
                {index=3,chargeTypeCN=1,chargeCN={14,13},chargeTypeGEM=1,chargeGEM={3,7},max=3,enum=1,tj="jf",value=750,pool={22,23,24},poolG={22,23,24}},
                {index=4,chargeTypeCN=1,chargeCN={17,16},chargeTypeGEM=1,chargeGEM={4,3},max=3,enum=1,tj="jf",value=1000,pool={25,26,27},poolG={25,26,27}},
                {index=5,chargeTypeCN=1,chargeCN={21},chargeTypeGEM=1,chargeGEM={6},max=2,enum=0,pool={28,29,30},poolG={28,29,30}},
            },
            [3]={
                {index=1,chargeTypeCN=1,chargeCN={8,7},chargeTypeGEM=1,chargeGEM={8,1},max=3,enum=1,tj="jf",value=350,pool={33,34},poolG={47,48}},
                {index=2,chargeTypeCN=1,chargeCN={11,10},chargeTypeGEM=1,chargeGEM={2,9},max=3,enum=1,tj="jf",value=500,pool={35,36,37},poolG={35,36,37}},
                {index=3,chargeTypeCN=1,chargeCN={14,13},chargeTypeGEM=1,chargeGEM={3,7},max=3,enum=1,tj="jf",value=750,pool={38,39,40},poolG={38,39,40}},
                {index=4,chargeTypeCN=1,chargeCN={17,16},chargeTypeGEM=1,chargeGEM={4,3},max=3,enum=1,tj="jf",value=1000,pool={41,42,43},poolG={41,42,43}},
                {index=5,chargeTypeCN=1,chargeCN={21},chargeTypeGEM=1,chargeGEM={6},max=2,enum=0,pool={44,45,46},poolG={44,45,46}},
            },
        },
        --礼包定制池
        -- num : 可选道具数量
        -- res : 是否可重复选择(0-否，1-是)
        -- prop : 选择内容
        pool1={
            [1]={num=1,res=0,prop={p={{p972=10,index=1},{p969=10,index=2},{p970=10,index=3},{p971=10,index=4}}}},
            [2]={num=1,res=0,prop={p={{p5195=4,index=1},{p20=5,index=2},{p19=20,index=3}}}},
            [3]={num=1,res=0,prop={p={{p6496=4,index=1}}}},
            [4]={num=1,res=0,prop={p={{p5195=5,index=1},{p20=8,index=2},{p19=25,index=3}}}},
            [5]={num=1,res=0,prop={p={{p972=12,index=1},{p969=12,index=2},{p970=12,index=3},{p971=12,index=4}}}},
            [6]={num=1,res=0,prop={p={{p6500=12,index=1},{p6496=12,index=2},{p4917=2,index=3}}}},
            [7]={num=1,res=0,prop={p={{p5195=30,index=1},{p20=45,index=2},{p19=150,index=3}}}},
            [8]={num=1,res=0,prop={p={{p972=40,index=1},{p969=40,index=2},{p970=40,index=3},{p971=40,index=4}}}},
            [9]={num=1,res=0,prop={p={{p6504=32,index=1},{p6500=35,index=2},{p6496=35,index=3},{p4917=8,index=4}}}},
            [10]={num=1,res=0,prop={p={{p5195=60,index=1},{p20=90,index=2},{p19=300,index=3}}}},
            [11]={num=1,res=0,prop={p={{p972=100,index=1},{p969=100,index=2},{p970=100,index=3},{p971=100,index=4}}}},
            [12]={num=1,res=0,prop={p={{p6508=160,index=1},{p6504=160,index=2},{p6500=180,index=3},{p6496=180,index=4},{p4917=36,index=5}}}},
            [13]={num=1,res=0,prop={p={{p5195=180,index=1},{p20=270,index=2},{p19=900,index=3}}}},
            [14]={num=1,res=0,prop={p={{p972=400,index=1},{p969=400,index=2},{p970=400,index=3},{p971=400,index=4}}}},
            [15]={num=1,res=0,prop={p={{p972=25,index=1},{p969=25,index=2},{p970=25,index=3},{p971=25,index=4}}}},
            [16]={num=1,res=0,prop={p={{p5195=5,index=1},{p20=8,index=2},{p19=25,index=3}}}},
            [17]={num=1,res=0,prop={p={{p5955=10,index=1},{p5752=2,index=2}}}},
            [18]={num=1,res=0,prop={p={{p20=5,index=1},{p19=20,index=2},{p5751=160,index=4}},tac={{exp=1000,index=3}}}},
            [19]={num=1,res=0,prop={p={{p5955=25,index=1},{p6654=4,index=2},{p6653=5,index=3},{p6652=8,index=4},{p5752=5,index=5}}}},
            [20]={num=1,res=0,prop={p={{p393=20,index=1},{p394=20,index=2},{p395=20,index=3},{p396=20,index=4},{p6066=20,index=5}}}},
            [21]={num=1,res=0,prop={p={{p20=30,index=1},{p19=100,index=2},{p5751=1000,index=4}},tac={{exp=5000,index=3}}}},
            [22]={num=1,res=0,prop={p={{p5953=50,index=1},{p6654=10,index=2},{p6653=12,index=3},{p6652=20,index=4},{p5752=15,index=5}}}},
            [23]={num=1,res=0,prop={p={{p393=120,index=1},{p394=120,index=2},{p395=120,index=3},{p396=120,index=4},{p6066=120,index=5}}}},
            [24]={num=1,res=0,prop={p={{p20=100,index=1},{p3302=20,index=2},{p19=350,index=3},{p5751=3200,index=5}},tac={{exp=20000,index=4}}}},
            [25]={num=1,res=0,prop={p={{p5861=100,index=1},{p6654=32,index=2},{p6653=35,index=3},{p6652=65,index=4},{p5752=45,index=5}}}},
            [26]={num=1,res=0,prop={p={{p393=240,index=1},{p394=240,index=2},{p395=240,index=3},{p396=240,index=4},{p6066=240,index=5}}}},
            [27]={num=1,res=0,prop={p={{p20=250,index=1},{p3303=5,index=2},{p3302=50,index=3},{p19=900,index=4},{p5751=8000,index=6}},tac={{exp=50000,index=5}}}},
            [28]={num=1,res=0,prop={p={{p5861=500,index=1},{p6654=170,index=2},{p6653=185,index=3},{p6652=320,index=4},{p5752=225,index=5}}}},
            [29]={num=1,res=0,prop={p={{p393=720,index=1},{p394=720,index=2},{p395=720,index=3},{p396=720,index=4},{p6066=720,index=5}}}},
            [30]={num=1,res=0,prop={p={{p20=1000,index=1},{p3303=20,index=2},{p3302=200,index=3},{p19=3500,index=4},{p5751=32000,index=6}},tac={{exp=200000,index=5}}}},
            [31]={num=1,res=0,prop={p={{p5955=25,index=1},{p5752=5,index=2}}}},
            [32]={num=1,res=0,prop={p={{p20=10,index=1},{p19=40,index=2},{p5751=360,index=4}},tac={{exp=2000,index=3}}}},
            [33]={num=1,res=0,prop={p={{p5059=10,index=1},{p5752=2,index=2}}}},
            [34]={num=1,res=0,prop={p={{p5195=4,index=1},{p5751=160,index=3}},tac={{exp=1000,index=2}}}},
            [35]={num=1,res=0,prop={p={{p6496=4,index=1},{p6654=4,index=2},{p6653=5,index=3},{p6652=8,index=4}}}},
            [36]={num=1,res=0,prop={p={{p5195=5,index=1},{p5751=240,index=3}},tac={{exp=1600,index=2}}}},
            [37]={num=1,res=0,prop={p={{p5059=12,index=1},{p5752=3,index=2}}}},
            [38]={num=1,res=0,prop={p={{p6500=12,index=1},{p6496=12,index=2},{p6654=10,index=3},{p6653=12,index=4},{p6652=20,index=5},{p4917=2,index=6}}}},
            [39]={num=1,res=0,prop={p={{p5195=30,index=1},{p5751=1440,index=3}},tac={{exp=8000,index=2}}}},
            [40]={num=1,res=0,prop={p={{p5059=40,index=1},{p5752=8,index=2}}}},
            [41]={num=1,res=0,prop={p={{p6504=32,index=1},{p6500=35,index=2},{p6654=32,index=3},{p6653=35,index=4},{p6652=65,index=5},{p4917=8,index=6}}}},
            [42]={num=1,res=0,prop={p={{p5195=60,index=1},{p5751=3000,index=3}},tac={{exp=18000,index=2}}}},
            [43]={num=1,res=0,prop={p={{p5059=100,index=1},{p5752=20,index=2}}}},
            [44]={num=1,res=0,prop={p={{p6508=160,index=1},{p6504=160,index=2},{p6654=170,index=3},{p6653=185,index=4},{p6652=320,index=5},{p4917=36,index=6}}}},
            [45]={num=1,res=0,prop={p={{p5195=180,index=1},{p5751=8000,index=3}},tac={{exp=54000,index=2}}}},
            [46]={num=1,res=0,prop={p={{p5059=400,index=1},{p5752=80,index=2}}}},
            [47]={num=1,res=0,prop={p={{p5059=25,index=1},{p5752=5,index=2}}}},
            [48]={num=1,res=0,prop={p={{p5195=5,index=1},{p5751=360,index=3}},tac={{exp=2000,index=2}}}},
        },
        --兑换商店商品
        -- id : 
        -- type : 消耗类型（1-历练币，2-金币）
        -- dj : 消耗道具
        -- db : 价格
        -- max : 限购次数
        -- rank : 限购条件（积分排行榜名次在rank以内含rank，若没有排名限制，则填0）
        -- warTech : 解锁兑换需要天梯科技对应科技id（不填表示初始就存在，与天梯科技无关）
        -- r : 奖励
        sp={
            {id=1,type=1,dj="p6663",db=999,max=3,rank=50,r={p={{p6618=1,index=1}}}},
            {id=2,type=1,dj="p6663",db=3200,max=6,rank=100,r={p={{p5650=1,index=1}}}},
            {id=3,type=1,dj="p6663",db=2400,max=6,rank=100,r={p={{p5645=1,index=1}}}},
            {id=4,type=1,dj="p6663",db=1800,max=6,rank=100,r={p={{p5640=1,index=1}}}},
            {id=5,type=1,dj="p6663",db=400,max=5,rank=100,r={p={{p230=1,index=1}}}},
            {id=6,type=1,dj="p6663",db=180,max=30,rank=100,r={p={{p5115=5,index=1}}}},
            {id=7,type=1,dj="p6663",db=180,max=30,rank=100,r={p={{p5114=5,index=1}}}},
            {id=8,type=1,dj="p6663",db=150,max=24,rank=100,r={p={{p5113=5,index=1}}}},
            {id=9,type=1,dj="p6663",db=150,max=24,rank=100,r={p={{p5112=5,index=1}}}},
            {id=10,type=1,dj="p6663",db=1600,max=5,rank=200,r={p={{p5649=1,index=1}}}},
            {id=11,type=1,dj="p6663",db=1200,max=5,rank=200,r={p={{p5644=1,index=1}}}},
            {id=12,type=1,dj="p6663",db=600,max=5,rank=200,r={p={{p5639=1,index=1}}}},
            {id=13,type=1,dj="p6663",db=100,max=24,rank=200,r={p={{p4823=5,index=1}}}},
            {id=14,type=1,dj="p6663",db=70,max=24,rank=200,r={p={{p4822=5,index=1}}}},
            {id=15,type=1,dj="p6663",db=60,max=10,rank=200,r={p={{p4821=5,index=1}}}},
            {id=16,type=1,dj="p6663",db=50,max=10,rank=200,r={p={{p4820=5,index=1}}}},
            {id=17,type=1,dj="p6663",db=150,max=10,rank=200,warTech="t2002",r={p={{p8010=5,index=1}}}},
            {id=18,type=1,dj="p6663",db=60,max=20,rank=200,warTech="t2002",r={p={{p8011=10,index=1}}}},
            {id=19,type=1,dj="p6663",db=99,max=1,rank=200,r={p={{p8021=1,index=1}}}},
            {id=20,type=1,dj="p6663",db=99,max=1,rank=200,r={p={{p6888=1,index=1}}}},
            {id=21,type=1,dj="p6663",db=120,max=5,rank=200,r={p={{p4917=1,index=1}}}},
            {id=22,type=1,dj="p6663",db=100,max=50,rank=0,r={p={{p5752=5,index=1}}}},
            {id=23,type=1,dj="p6663",db=10,max=999,rank=0,r={p={{p5751=200,index=1}}}},
            {id=24,type=1,dj="p6663",db=10,max=999,rank=0,r={tac={{exp=1000,index=1}}}},
            {id=25,type=1,dj="p6663",db=32,max=999,rank=0,r={e={{p1=10,index=1}}}},
            {id=26,type=1,dj="p6663",db=16,max=999,rank=0,r={e={{p6=10,index=1}}}},
            {id=27,type=1,dj="p6663",db=16,max=999,rank=0,r={e={{p2=10,index=1}}}},
            {id=28,type=1,dj="p6663",db=16,max=999,rank=0,r={e={{p3=50,index=1}}}},
            {id=29,type=1,dj="p6663",db=6,max=999,rank=0,r={e={{p4=1000,index=1}}}},
        },
    },
    [7]={
        --备注
        --主题持续时间，活动开启时开始计算；主题任务持续时间、竞技场主题持续时间、竞技排行榜周期持续时间由该字段控制
        --主题持续时间到期后，活动主题刷新切换至一下主题，由生效系统切换时间字段控制切换至，最后一个主题持续至活动结束；主题刷新后，任务组及进度奖励更换，竞技场生效系统更换，竞技排行榜结算，挑战次数重置
        --积分找回持续时间，改字段只控制允许积分找回的时间段，不涉及奖励找回
        
        --活动类型
        _activeCfg=true,
        
        --活动排序id
        sortId=233,
        
        --活动类型
        type=1,
        
        --活动预告时间
        yg=86400,
        
        --活动开启天数
        kf=8,
        
        --是否可选择主题（1可选，0不可选）
        kx=1,
        
        --玩家参与等级限制
        lv=65,
        
        --积分排行榜积分限制（上榜门槛）
        Jk=1000,
        
        --竞技排行榜积分限制（上榜门槛）
        mk=1000,
        
        --兑换商店开启时间点（从活动开始时计算；商店开启时间点前，玩家仅可预览商店）
        skq=172800,
        
        --兑换商店兑换时间（秒，从兑换商店开启时计算；期间内玩家可自有兑换商品）
        dh=518400,
        
        --初始挑战次数
        tz=10,
        
        --每恢复一次挑战次数所需时间（秒）
        hf=7200,
        
        --购买挑战次数上限
        gm=-1,
        
        --单次购买挑战次数
        atz=5,
        
        --购买挑战次数价格
        mtz={100,300,500,800,1100,1500},
        
        --换一批CD时间（单位：秒）
        hyp=5,
        
        --带兵基数
        dbl=1000,
        
        --兑兵比例（1：x）填入值为x
        exchange=200,
        
        --可上阵最低等级战舰
        troopLevel=5.5,
        
        --单次匹配对手数量
        pp=5,
        
        --初始积分
        initScore=1000,
        
        --奖励预览
        -- zt : 主题
        -- r : 奖励
        yl={
            {zt={1},r={p={{p7374=0,index=1},{p7375=0,index=2},{p419=0,index=3},{p6620=0,index=4},{p5861=0,index=5},{p6663=0,index=6}},minister={{p4=0,index=7},{p3=0,index=8}}}},
            {zt={2},r={p={{p7377=0,index=1},{p7378=0,index=2},{p419=0,index=3},{p6620=0,index=4},{p5861=0,index=5},{p6663=0,index=6},{p6950=0,index=7},{p6123=0,index=8}}}},
            {zt={3},r={p={{p55=0,index=1},{p6620=0,index=2},{p5861=0,index=3},{p6663=0,index=4},{p6065=0,index=5}}}},
        },
        --本期生效系统（1=海兵方阵，2=异星科技，3=异星武器+宝石，4=异星战略,5=组件，6=战争指挥部,7=超级装备+装备科技，8=指挥官徽章，9=战机系统，10=补给舰系统，11=配件，12=内政官，13=ai部队）
        -- id : 生效系统
        -- r : 选择奖励
        ti={
            {id={12},r={p={{p5956=5,index=1}}}},
            {id={13},r={at={{exp=20000,index=1}}}},
            {id={12,13},r={p={{p20=20,index=1}}}},
        },
        --任务排序（仅前端数据统计使用）
        rwg={
            [1]={"lt1","lt2","lt3","lt4"},
            [2]={"lt1","lt2","lt3","lt4"},
            [3]={"lt1","lt2","lt3","lt4"},
        },
        
        --历练任务（lt1=在本主题下挑战x次；lt2=在本主题下累计胜利x次；lt3=在本主题下连续胜利x次；lt4=在本主题下购买x次任意特惠礼包）
        -- num : 参数1
        -- value2 : 参数2（特殊任务会包含2个参数)
        -- xj : 推荐星级
        -- zt : 主题图（icon1-竞技场任务主题图，icon2-坦克兵种任务主题图，icon3-通用任务主题图，icon4-付费任务主题图）
        -- point : 积分
        -- r : 奖励
        rw={
            [1]={
                lt1={
                    {num=1,xj=1,zt="icon1",point=5,r={p={{p6663=8,index=2}},lldj={{j1=5,index=1}},minister={{p1=1500,index=3}}}},
                    {num=3,xj=1,zt="icon1",point=10,r={p={{p6663=8,index=2}},lldj={{j1=10,index=1}},minister={{p1=1500,index=3}}}},
                    {num=5,xj=1,zt="icon1",point=15,r={p={{p6663=8,index=2}},lldj={{j1=15,index=1}},minister={{p1=1500,index=3}}}},
                    {num=10,xj=2,zt="icon1",point=20,r={p={{p6663=10,index=2}},lldj={{j1=20,index=1}},minister={{p1=2400,index=3}}}},
                    {num=15,xj=2,zt="icon1",point=25,r={p={{p6663=15,index=2}},lldj={{j1=25,index=1}},minister={{p1=2400,index=3}}}},
                    {num=20,xj=2,zt="icon1",point=30,r={p={{p6663=18,index=2}},lldj={{j1=30,index=1}},minister={{p1=3000,index=3}}}},
                    {num=25,xj=3,zt="icon1",point=35,r={p={{p6663=20,index=2}},lldj={{j1=35,index=1}},minister={{p1=4000,index=3}}}},
                    {num=30,xj=3,zt="icon1",point=40,r={p={{p6663=20,index=2}},lldj={{j1=40,index=1}},minister={{p1=4000,index=3}}}},
                    {num=40,xj=3,zt="icon1",point=45,r={p={{p6663=22,index=2}},lldj={{j1=45,index=1}},minister={{p1=4000,index=3}}}},
                    {num=50,xj=3,zt="icon1",point=50,r={p={{p6663=22,index=2}},lldj={{j1=50,index=1}},minister={{p1=4000,index=3}}}},
                },
                lt2={
                    {num=1,xj=2,zt="icon2",point=5,r={p={{p6663=8,index=2}},lldj={{j1=5,index=1}},minister={{p2=50,index=3}}}},
                    {num=2,xj=2,zt="icon2",point=10,r={p={{p6663=8,index=2}},lldj={{j1=10,index=1}},minister={{p2=50,index=3}}}},
                    {num=3,xj=2,zt="icon2",point=15,r={p={{p6663=8,index=2}},lldj={{j1=15,index=1}},minister={{p2=50,index=3}}}},
                    {num=5,xj=3,zt="icon2",point=20,r={p={{p6663=10,index=2}},lldj={{j1=20,index=1}},minister={{p2=80,index=3}}}},
                    {num=8,xj=3,zt="icon2",point=25,r={p={{p6663=15,index=2}},lldj={{j1=25,index=1}},minister={{p2=80,index=3}}}},
                    {num=10,xj=3,zt="icon2",point=30,r={p={{p6663=18,index=2}},lldj={{j1=30,index=1}},minister={{p2=120,index=3}}}},
                    {num=15,xj=4,zt="icon2",point=35,r={p={{p6663=20,index=2}},lldj={{j1=35,index=1}},minister={{p2=150,index=3}}}},
                    {num=20,xj=4,zt="icon2",point=40,r={p={{p6663=20,index=2}},lldj={{j1=40,index=1}},minister={{p2=150,index=3}}}},
                    {num=25,xj=4,zt="icon2",point=45,r={p={{p6663=22,index=2}},lldj={{j1=45,index=1}},minister={{p2=150,index=3}}}},
                    {num=30,xj=4,zt="icon2",point=50,r={p={{p6663=22,index=2}},lldj={{j1=50,index=1}},minister={{p2=150,index=3}}}},
                },
                lt3={
                    {num=1,xj=3,zt="icon3",point=20,r={p={{p6663=12,index=2},{p5984=3,index=3}},lldj={{j1=20,index=1}}}},
                    {num=2,xj=3,zt="icon3",point=20,r={p={{p6663=12,index=2},{p5984=3,index=3}},lldj={{j1=20,index=1}}}},
                    {num=3,xj=4,zt="icon3",point=20,r={p={{p6663=12,index=2},{p5984=3,index=3}},lldj={{j1=20,index=1}}}},
                    {num=5,xj=4,zt="icon3",point=40,r={p={{p6663=18,index=2},{p5984=4,index=3}},lldj={{j1=40,index=1}}}},
                    {num=8,xj=5,zt="icon3",point=60,r={p={{p6663=22,index=2},{p5984=4,index=3}},lldj={{j1=60,index=1}}}},
                    {num=10,xj=5,zt="icon3",point=40,r={p={{p6663=30,index=2},{p5984=5,index=3}},lldj={{j1=40,index=1}}}},
                },
                lt4={
                    {num=1,xj=5,zt="icon4",point=100,r={p={{p6663=15,index=2},{p5955=5,index=3}},lldj={{j1=100,index=1}}}},
                    {num=2,xj=5,zt="icon4",point=100,r={p={{p6663=15,index=2},{p5953=5,index=3}},lldj={{j1=100,index=1}}}},
                    {num=3,xj=5,zt="icon4",point=100,r={p={{p6663=15,index=2},{p5953=5,index=3}},lldj={{j1=100,index=1}}}},
                    {num=4,xj=5,zt="icon4",point=100,r={p={{p6663=15,index=2},{p5953=5,index=3}},lldj={{j1=100,index=1}}}},
                    {num=6,xj=5,zt="icon4",point=100,r={p={{p6663=30,index=2},{p5861=10,index=3}},lldj={{j1=100,index=1}}}},
                    {num=8,xj=5,zt="icon4",point=100,r={p={{p6663=30,index=2},{p5861=10,index=3}},lldj={{j1=100,index=1}}}},
                    {num=10,xj=5,zt="icon4",point=100,r={p={{p6663=30,index=2},{p5861=10,index=3}},lldj={{j1=100,index=1}}}},
                },
            },
            [2]={
                lt1={
                    {num=1,xj=1,zt="icon1",point=5,r={p={{p6663=8,index=2}},lldj={{j1=5,index=1}},at={{exp=2000,index=3}}}},
                    {num=3,xj=1,zt="icon1",point=10,r={p={{p6663=8,index=2}},lldj={{j1=10,index=1}},at={{exp=2000,index=3}}}},
                    {num=5,xj=1,zt="icon1",point=15,r={p={{p6663=8,index=2}},lldj={{j1=15,index=1}},at={{exp=2000,index=3}}}},
                    {num=10,xj=2,zt="icon1",point=20,r={p={{p6663=10,index=2}},lldj={{j1=20,index=1}},at={{exp=3000,index=3}}}},
                    {num=15,xj=2,zt="icon1",point=25,r={p={{p6663=15,index=2}},lldj={{j1=25,index=1}},at={{exp=3000,index=3}}}},
                    {num=20,xj=2,zt="icon1",point=30,r={p={{p6663=18,index=2}},lldj={{j1=30,index=1}},at={{exp=4000,index=3}}}},
                    {num=25,xj=3,zt="icon1",point=35,r={p={{p6663=20,index=2}},lldj={{j1=35,index=1}},at={{exp=5000,index=3}}}},
                    {num=30,xj=3,zt="icon1",point=40,r={p={{p6663=20,index=2}},lldj={{j1=40,index=1}},at={{exp=5000,index=3}}}},
                    {num=40,xj=3,zt="icon1",point=45,r={p={{p6663=22,index=2}},lldj={{j1=45,index=1}},at={{exp=5000,index=3}}}},
                    {num=50,xj=3,zt="icon1",point=50,r={p={{p6663=22,index=2}},lldj={{j1=50,index=1}},at={{exp=5000,index=3}}}},
                },
                lt2={
                    {num=1,xj=2,zt="icon2",point=5,r={p={{p6663=8,index=2}},lldj={{j1=5,index=1}},at={{p1=8,index=3}}}},
                    {num=2,xj=2,zt="icon2",point=10,r={p={{p6663=8,index=2}},lldj={{j1=10,index=1}},at={{p1=8,index=3}}}},
                    {num=3,xj=2,zt="icon2",point=15,r={p={{p6663=8,index=2}},lldj={{j1=15,index=1}},at={{p1=8,index=3}}}},
                    {num=5,xj=3,zt="icon2",point=20,r={p={{p6663=10,index=2}},lldj={{j1=20,index=1}},at={{p1=10,index=3}}}},
                    {num=8,xj=3,zt="icon2",point=25,r={p={{p6663=15,index=2}},lldj={{j1=25,index=1}},at={{p1=10,index=3}}}},
                    {num=10,xj=3,zt="icon2",point=30,r={p={{p6663=18,index=2}},lldj={{j1=30,index=1}},at={{p1=12,index=3}}}},
                    {num=15,xj=4,zt="icon2",point=35,r={p={{p6663=20,index=2}},lldj={{j1=35,index=1}},at={{p1=16,index=3}}}},
                    {num=20,xj=4,zt="icon2",point=40,r={p={{p6663=20,index=2}},lldj={{j1=40,index=1}},at={{p1=16,index=3}}}},
                    {num=25,xj=4,zt="icon2",point=45,r={p={{p6663=22,index=2}},lldj={{j1=45,index=1}},at={{p1=16,index=3}}}},
                    {num=30,xj=4,zt="icon2",point=50,r={p={{p6663=22,index=2}},lldj={{j1=50,index=1}},at={{p1=16,index=3}}}},
                },
                lt3={
                    {num=1,xj=3,zt="icon3",point=20,r={p={{p6663=12,index=2}},lldj={{j1=20,index=1}},at={{p2=2,index=3}}}},
                    {num=2,xj=3,zt="icon3",point=20,r={p={{p6663=12,index=2}},lldj={{j1=20,index=1}},at={{p2=2,index=3}}}},
                    {num=3,xj=4,zt="icon3",point=20,r={p={{p6663=12,index=2}},lldj={{j1=20,index=1}},at={{p2=2,index=3}}}},
                    {num=5,xj=4,zt="icon3",point=40,r={p={{p6663=18,index=2}},lldj={{j1=40,index=1}},at={{p2=2,index=3}}}},
                    {num=8,xj=5,zt="icon3",point=60,r={p={{p6663=22,index=2}},lldj={{j1=60,index=1}},at={{p2=3,index=3}}}},
                    {num=10,xj=5,zt="icon3",point=40,r={p={{p6663=30,index=2}},lldj={{j1=40,index=1}},at={{p2=3,index=3}}}},
                },
                lt4={
                    {num=1,xj=5,zt="icon4",point=100,r={p={{p6663=15,index=2},{p5955=5,index=3}},lldj={{j1=100,index=1}},at={{p3=1,index=4}}}},
                    {num=2,xj=5,zt="icon4",point=100,r={p={{p6663=15,index=2},{p5953=5,index=3}},lldj={{j1=100,index=1}},at={{p3=1,index=4}}}},
                    {num=3,xj=5,zt="icon4",point=100,r={p={{p6663=15,index=2},{p5953=5,index=3}},lldj={{j1=100,index=1}},at={{p3=1,index=4}}}},
                    {num=4,xj=5,zt="icon4",point=100,r={p={{p6663=15,index=2},{p5953=5,index=3}},lldj={{j1=100,index=1}},at={{p3=1,index=4}}}},
                    {num=6,xj=5,zt="icon4",point=100,r={p={{p6663=30,index=2},{p5861=10,index=3}},lldj={{j1=100,index=1}},at={{p3=2,index=4}}}},
                    {num=8,xj=5,zt="icon4",point=100,r={p={{p6663=30,index=2},{p5861=10,index=3}},lldj={{j1=100,index=1}},at={{p3=2,index=4}}}},
                    {num=10,xj=5,zt="icon4",point=100,r={p={{p6663=30,index=2},{p5861=10,index=3}},lldj={{j1=100,index=1}},at={{p3=2,index=4}}}},
                },
            },
            [3]={
                lt1={
                    {num=1,xj=1,zt="icon1",point=5,r={p={{p6663=8,index=2},{p5935=1,index=3}},lldj={{j1=5,index=1}}}},
                    {num=3,xj=1,zt="icon1",point=10,r={p={{p6663=8,index=2},{p5935=1,index=3}},lldj={{j1=10,index=1}}}},
                    {num=5,xj=1,zt="icon1",point=15,r={p={{p6663=8,index=2},{p5935=1,index=3}},lldj={{j1=15,index=1}}}},
                    {num=10,xj=2,zt="icon1",point=20,r={p={{p6663=10,index=2},{p5935=1,index=3},{p6065=2,index=4}},lldj={{j1=20,index=1}}}},
                    {num=15,xj=2,zt="icon1",point=25,r={p={{p6663=15,index=2},{p5935=1,index=3},{p6065=2,index=4}},lldj={{j1=25,index=1}}}},
                    {num=20,xj=2,zt="icon1",point=30,r={p={{p6663=18,index=2},{p5935=1,index=3},{p6065=2,index=4}},lldj={{j1=30,index=1}}}},
                    {num=25,xj=3,zt="icon1",point=35,r={p={{p6663=20,index=2},{p5954=1,index=3},{p6065=3,index=4}},lldj={{j1=35,index=1}}}},
                    {num=30,xj=3,zt="icon1",point=40,r={p={{p6663=20,index=2},{p5954=1,index=3},{p6065=4,index=4}},lldj={{j1=40,index=1}}}},
                    {num=40,xj=3,zt="icon1",point=45,r={p={{p6663=22,index=2},{p5954=1,index=3},{p6065=5,index=4}},lldj={{j1=45,index=1}}}},
                    {num=50,xj=3,zt="icon1",point=50,r={p={{p6663=22,index=2},{p5954=1,index=3},{p6065=5,index=4}},lldj={{j1=50,index=1}}}},
                },
                lt2={
                    {num=1,xj=2,zt="icon2",point=5,r={p={{p6663=8,index=2},{p5935=1,index=3}},lldj={{j1=5,index=1}}}},
                    {num=2,xj=2,zt="icon2",point=10,r={p={{p6663=8,index=2},{p5935=1,index=3}},lldj={{j1=10,index=1}}}},
                    {num=3,xj=2,zt="icon2",point=15,r={p={{p6663=8,index=2},{p5935=1,index=3}},lldj={{j1=15,index=1}}}},
                    {num=5,xj=3,zt="icon2",point=20,r={p={{p6663=10,index=2},{p5935=1,index=3},{p6065=2,index=4}},lldj={{j1=20,index=1}}}},
                    {num=8,xj=3,zt="icon2",point=25,r={p={{p6663=15,index=2},{p5935=1,index=3},{p6065=2,index=4}},lldj={{j1=25,index=1}}}},
                    {num=10,xj=3,zt="icon2",point=30,r={p={{p6663=18,index=2},{p5935=1,index=3},{p6065=2,index=4}},lldj={{j1=30,index=1}}}},
                    {num=15,xj=4,zt="icon2",point=35,r={p={{p6663=20,index=2},{p5954=1,index=3},{p6065=3,index=4}},lldj={{j1=35,index=1}}}},
                    {num=20,xj=4,zt="icon2",point=40,r={p={{p6663=20,index=2},{p5954=1,index=3},{p6065=4,index=4}},lldj={{j1=40,index=1}}}},
                    {num=25,xj=4,zt="icon2",point=45,r={p={{p6663=22,index=2},{p5954=1,index=3},{p6065=5,index=4}},lldj={{j1=45,index=1}}}},
                    {num=30,xj=4,zt="icon2",point=50,r={p={{p6663=22,index=2},{p5954=1,index=3},{p6065=5,index=4}},lldj={{j1=50,index=1}}}},
                },
                lt3={
                    {num=1,xj=3,zt="icon3",point=20,r={p={{p6663=12,index=2},{p5935=1,index=3},{p6065=2,index=4}},lldj={{j1=20,index=1}}}},
                    {num=2,xj=3,zt="icon3",point=20,r={p={{p6663=12,index=2},{p5935=1,index=3},{p6065=3,index=4}},lldj={{j1=20,index=1}}}},
                    {num=3,xj=4,zt="icon3",point=20,r={p={{p6663=12,index=2},{p5935=1,index=3},{p6065=4,index=4}},lldj={{j1=20,index=1}}}},
                    {num=5,xj=4,zt="icon3",point=40,r={p={{p6663=18,index=2},{p5954=1,index=3},{p6065=5,index=4}},lldj={{j1=40,index=1}}}},
                    {num=8,xj=5,zt="icon3",point=60,r={p={{p6663=22,index=2},{p5954=1,index=3},{p6065=5,index=4}},lldj={{j1=60,index=1}}}},
                    {num=10,xj=5,zt="icon3",point=40,r={p={{p6663=30,index=2},{p5954=2,index=3},{p6065=5,index=4}},lldj={{j1=40,index=1}}}},
                },
                lt4={
                    {num=1,xj=5,zt="icon4",point=100,r={p={{p6663=15,index=2},{p5955=5,index=3}},lldj={{j1=100,index=1}}}},
                    {num=2,xj=5,zt="icon4",point=100,r={p={{p6663=15,index=2},{p5953=5,index=3}},lldj={{j1=100,index=1}}}},
                    {num=3,xj=5,zt="icon4",point=100,r={p={{p6663=15,index=2},{p5953=5,index=3}},lldj={{j1=100,index=1}}}},
                    {num=4,xj=5,zt="icon4",point=100,r={p={{p6663=15,index=2},{p5953=5,index=3}},lldj={{j1=100,index=1}}}},
                    {num=6,xj=5,zt="icon4",point=100,r={p={{p6663=30,index=2},{p5861=10,index=3}},lldj={{j1=100,index=1}}}},
                    {num=8,xj=5,zt="icon4",point=100,r={p={{p6663=30,index=2},{p5861=10,index=3}},lldj={{j1=100,index=1}}}},
                    {num=10,xj=5,zt="icon4",point=100,r={p={{p6663=30,index=2},{p5861=10,index=3}},lldj={{j1=100,index=1}}}},
                },
            },
        },
        --进度奖励
        -- mb : 目标积分
        -- id : buff
        -- value : 加成值（百分比）
        -- zs : 是否展示首个道具
        -- r : 奖励
        jd={
            [1]={
                {mb=100,id="dmg",value=0.05,zs=0,r={p={{p6663=30,index=1}},minister={{p3=3,index=2},{p1=15000,index=3}},lldj={{b1=1,index=4}}}},
                {mb=200,id="dmg",value=0.06,zs=0,r={p={{p6663=40,index=1},{p8011=5,index=2},{p5985=10,index=3}},minister={{p2=800,index=4}},lldj={{b2=1,index=5}}}},
                {mb=350,id="dmg",value=0.07,zs=1,r={p={{p6663=55,index=2},{p8011=5,index=3}},lldj={{p1=1,index=1},{b3=1,index=6}},minister={{p3=5,index=4},{p1=20000,index=5}}}},
                {mb=500,id="dmg",value=0.08,zs=1,r={p={{p6663=70,index=2},{p8011=10,index=3},{p5985=20,index=4}},lldj={{p2=1,index=1},{b4=1,index=6}},minister={{p2=1500,index=5}}}},
                {mb=750,id="dmg",value=0.09,zs=1,r={p={{p6663=100,index=2},{p8011=10,index=3}},lldj={{p3=1,index=1},{b5=1,index=6}},minister={{p3=10,index=4},{p1=30000,index=5}}}},
                {mb=1000,id="dmg",value=0.1,zs=1,r={p={{p7375=1,index=1},{p6663=120,index=3},{p8011=20,index=4},{p5985=20,index=6}},lldj={{p4=1,index=2},{b6=1,index=7}},minister={{p3=10,index=5}}}},
            },
            [2]={
                {mb=100,id="dmg_reduce",value=0.05,zs=0,r={p={{p6663=30,index=1},{p5951=3,index=2},{p6124=10,index=3}},lldj={{b7=1,index=4}}}},
                {mb=200,id="dmg_reduce",value=0.06,zs=0,r={p={{p6663=40,index=1},{p8011=5,index=2},{p5951=3,index=3},{p6124=10,index=4}},lldj={{b8=1,index=5}}}},
                {mb=350,id="dmg_reduce",value=0.07,zs=1,r={p={{p6663=55,index=2},{p8011=5,index=3},{p5951=5,index=4},{p6124=10,index=5}},lldj={{p1=1,index=1},{b9=1,index=6}}}},
                {mb=500,id="dmg_reduce",value=0.08,zs=1,r={p={{p6663=70,index=2},{p8011=10,index=3},{p5988=3,index=4},{p6124=10,index=5}},lldj={{p2=1,index=1},{b10=1,index=6}}}},
                {mb=750,id="dmg_reduce",value=0.09,zs=1,r={p={{p6663=100,index=2},{p8011=10,index=3},{p5988=5,index=4},{p6124=10,index=5}},lldj={{p3=1,index=1},{b11=1,index=6}}}},
                {mb=1000,id="dmg_reduce",value=0.1,zs=1,r={p={{p7378=1,index=1},{p6663=120,index=3},{p8011=20,index=4},{p5988=10,index=5},{p6124=10,index=6}},lldj={{p4=1,index=2},{b12=1,index=7}}}},
            },
            [3]={
                {mb=100,zs=0,r={p={{p6663=30,index=1},{p6066=50,index=2},{p6331=5,index=3}}}},
                {mb=200,zs=0,r={p={{p6663=40,index=1},{p5955=10,index=2},{p8011=10,index=3},{p6066=60,index=4},{p6331=5,index=5}}}},
                {mb=350,zs=1,r={p={{p6663=55,index=2},{p5953=10,index=3},{p8011=10,index=4},{p6066=70,index=5},{p6333=10,index=6}},lldj={{p1=1,index=1}}}},
                {mb=500,zs=1,r={p={{p6663=70,index=2},{p5861=15,index=3},{p8011=20,index=4},{p6066=80,index=5},{p6333=10,index=6}},lldj={{p2=1,index=1}}}},
                {mb=750,zs=1,r={p={{p6663=100,index=2},{p5861=20,index=3},{p8011=20,index=4},{p6066=90,index=5},{p6333=15,index=6}},lldj={{p3=1,index=1}}}},
                {mb=1000,zs=1,r={p={{p6663=120,index=2},{p5861=25,index=3},{p8011=40,index=4},{p6066=100,index=5},{p6333=20,index=6}},lldj={{p4=1,index=1}}}},
            },
        },
        --前端buff参数展示输出
        itemValueTb={
            b100={0,0},
            b200={0,0},
            b1={1,0.05},
            b2={2,0.06},
            b3={3,0.07},
            b4={4,0.08},
            b5={5,0.09},
            b6={6,0.1},
            b7={1,0.05},
            b8={2,0.06},
            b9={3,0.07},
            b10={4,0.08},
            b11={5,0.09},
            b12={6,0.1},
            p1={cn={8,7},gem={8,1}},
            p2={cn={11,10},gem={2,9}},
            p3={cn={14,13},gem={3,7}},
            p4={cn={17,16},gem={4,3}},
        },
        
        --竞技场排行榜奖励(51及51名后的玩家均为统一档奖励）
        -- mc : 名次
        -- r : 奖励
        pre={
            [1]={
                {mc={1,1},r={p={{p6663=1400,index=1},{p7374=1,index=2},{p419=5,index=3},{p6620=5,index=4},{p5987=50,index=6}},minister={{p4=10,index=5}}}},
                {mc={2,3},r={p={{p6663=1200,index=1},{p7374=1,index=2},{p419=3,index=3},{p6620=3,index=4},{p5987=40,index=6}},minister={{p4=6,index=5}}}},
                {mc={4,5},r={p={{p6663=1170,index=1},{p7374=1,index=2},{p419=2,index=3},{p6620=1,index=4},{p5987=40,index=6}},minister={{p4=5,index=5}}}},
                {mc={6,10},r={p={{p6663=980,index=1},{p419=1,index=2},{p5987=40,index=4}},minister={{p4=3,index=3}}}},
                {mc={11,20},r={p={{p6663=700,index=1},{p6480=1,index=2},{p5987=30,index=4}},minister={{p4=1,index=3}}}},
                {mc={21,30},r={p={{p6663=560,index=1},{p418=3,index=2},{p5987=25,index=3}}}},
                {mc={31,50},r={p={{p6663=420,index=1},{p418=1,index=2},{p5987=20,index=3}}}},
                {mc={51,100},r={p={{p6663=336,index=1},{p5987=15,index=2}}}},
                {mc={101,200},r={p={{p6663=280,index=1},{p5987=10,index=2}}}},
                {mc={201,999999},r={p={{p6663=140,index=1},{p5987=5,index=2}}}},
            },
            [2]={
                {mc={1,1},r={p={{p6663=1400,index=1},{p7377=1,index=2},{p419=5,index=3},{p6620=5,index=4},{p6950=10,index=5},{p6123=15,index=6}}}},
                {mc={2,3},r={p={{p6663=1200,index=1},{p7377=1,index=2},{p419=3,index=3},{p6620=3,index=4},{p6950=8,index=5},{p6123=15,index=6}}}},
                {mc={4,5},r={p={{p6663=1170,index=1},{p7377=1,index=2},{p419=2,index=3},{p6620=1,index=4},{p6950=5,index=5},{p6123=15,index=6}}}},
                {mc={6,10},r={p={{p6663=980,index=1},{p419=1,index=2},{p6949=5,index=3},{p6123=15,index=4}}}},
                {mc={11,20},r={p={{p6663=700,index=1},{p6480=1,index=2},{p6123=15,index=3}}}},
                {mc={21,30},r={p={{p6663=560,index=1},{p418=3,index=2},{p6123=12,index=3}}}},
                {mc={31,50},r={p={{p6663=420,index=1},{p418=1,index=2},{p6123=10,index=3}}}},
                {mc={51,100},r={p={{p6663=336,index=1},{p6123=8,index=2}}}},
                {mc={101,200},r={p={{p6663=280,index=1},{p6123=6,index=2}}}},
                {mc={201,999999},r={p={{p6663=140,index=1},{p6123=3,index=2}}}},
            },
            [3]={
                {mc={1,1},r={p={{p6663=1400,index=1},{p6620=5,index=2},{p8010=100,index=3},{p6950=10,index=5},{p5987=20,index=6}},minister={{p4=5,index=4}}}},
                {mc={2,3},r={p={{p6663=1200,index=1},{p6620=3,index=2},{p8010=80,index=3},{p6950=8,index=5},{p5987=15,index=6}},minister={{p4=3,index=4}}}},
                {mc={4,5},r={p={{p6663=1170,index=1},{p6620=1,index=2},{p8010=60,index=3},{p6950=6,index=5},{p5987=10,index=6}},minister={{p4=3,index=4}}}},
                {mc={6,10},r={p={{p6663=980,index=1},{p8010=40,index=2},{p6950=5,index=4},{p5987=10,index=5}},minister={{p4=2,index=3}}}},
                {mc={11,20},r={p={{p6663=700,index=1},{p8010=30,index=2},{p6949=5,index=4},{p5987=5,index=5}},minister={{p4=1,index=3}}}},
                {mc={21,50},r={p={{p6663=560,index=1},{p8010=20,index=2},{p6949=3,index=4},{p5987=5,index=5}},minister={{p3=1,index=3}}}},
                {mc={51,100},r={p={{p6663=420,index=1},{p8010=10,index=2},{p6949=2,index=3},{p5987=5,index=4}}}},
                {mc={101,200},r={p={{p6663=336,index=1},{p6949=2,index=2},{p5987=5,index=3}}}},
                {mc={201,500},r={p={{p6663=280,index=1},{p6949=1,index=2},{p5987=5,index=3}}}},
                {mc={501,999999},r={p={{p6663=140,index=1},{p6949=1,index=2},{p5987=5,index=3}}}},
            },
        },
        --礼包(jf-任务积分到达num分,前端显示折扣数为后RMB/折扣前RMB）
        -- index : 
        -- chargeTypeCN : 国内购买方式（1=直购，2=消耗钻石）
        -- chargeCN : 国内档位
        -- chargeTypeGEM : 德国购买方式（1=直购，2=消耗钻石）
        -- chargeGEM : 德国档位
        -- max : 限购次数
        -- enum : 拥有折扣次数（0-不展示，1-展示；6号宝箱固定展示宝箱内首个道具）
        -- tj : 任务参数（折扣卷获取条件）
        -- value : 任务参数
        -- pool : 定制池
        -- poolG : 定制池（德国）
        th={
            [1]={
                {index=1,chargeTypeCN=1,chargeCN={8,7},chargeTypeGEM=1,chargeGEM={8,1},max=3,enum=1,tj="jf",value=350,pool={1,2},poolG={15,16}},
                {index=2,chargeTypeCN=1,chargeCN={11,10},chargeTypeGEM=1,chargeGEM={2,9},max=3,enum=1,tj="jf",value=500,pool={3,4,5},poolG={3,4,5}},
                {index=3,chargeTypeCN=1,chargeCN={14,13},chargeTypeGEM=1,chargeGEM={3,7},max=3,enum=1,tj="jf",value=750,pool={6,7,8},poolG={6,7,8}},
                {index=4,chargeTypeCN=1,chargeCN={17,16},chargeTypeGEM=1,chargeGEM={4,3},max=3,enum=1,tj="jf",value=1000,pool={9,10,11},poolG={9,10,11}},
                {index=5,chargeTypeCN=1,chargeCN={21},chargeTypeGEM=1,chargeGEM={6},max=2,enum=0,pool={12,13,14},poolG={12,13,14}},
            },
            [2]={
                {index=1,chargeTypeCN=1,chargeCN={8,7},chargeTypeGEM=1,chargeGEM={8,1},max=3,enum=1,tj="jf",value=350,pool={17,18},poolG={31,32}},
                {index=2,chargeTypeCN=1,chargeCN={11,10},chargeTypeGEM=1,chargeGEM={2,9},max=3,enum=1,tj="jf",value=500,pool={19,20,21},poolG={19,20,21}},
                {index=3,chargeTypeCN=1,chargeCN={14,13},chargeTypeGEM=1,chargeGEM={3,7},max=3,enum=1,tj="jf",value=750,pool={22,23,24},poolG={22,23,24}},
                {index=4,chargeTypeCN=1,chargeCN={17,16},chargeTypeGEM=1,chargeGEM={4,3},max=3,enum=1,tj="jf",value=1000,pool={25,26,27},poolG={25,26,27}},
                {index=5,chargeTypeCN=1,chargeCN={21},chargeTypeGEM=1,chargeGEM={6},max=2,enum=0,pool={28,29,30},poolG={28,29,30}},
            },
            [3]={
                {index=1,chargeTypeCN=1,chargeCN={8,7},chargeTypeGEM=1,chargeGEM={8,1},max=3,enum=1,tj="jf",value=350,pool={33,34},poolG={47,48}},
                {index=2,chargeTypeCN=1,chargeCN={11,10},chargeTypeGEM=1,chargeGEM={2,9},max=3,enum=1,tj="jf",value=500,pool={35,36,37},poolG={35,36,37}},
                {index=3,chargeTypeCN=1,chargeCN={14,13},chargeTypeGEM=1,chargeGEM={3,7},max=3,enum=1,tj="jf",value=750,pool={38,39,40},poolG={38,39,40}},
                {index=4,chargeTypeCN=1,chargeCN={17,16},chargeTypeGEM=1,chargeGEM={4,3},max=3,enum=1,tj="jf",value=1000,pool={41,42,43},poolG={41,42,43}},
                {index=5,chargeTypeCN=1,chargeCN={21},chargeTypeGEM=1,chargeGEM={6},max=2,enum=0,pool={44,45,46},poolG={44,45,46}},
            },
        },
        --礼包定制池
        -- num : 可选道具数量
        -- res : 是否可重复选择(0-否，1-是)
        -- prop : 选择内容
        pool1={
            [1]={num=1,res=0,prop={p={{p5975=3,index=1},{p5973=12,index=2},{p5956=6,index=3}}}},
            [2]={num=1,res=0,prop={p={{p20=6,index=3},{p19=20,index=4}},minister={{p1=5000,index=1},{p2=200,index=2}}}},
            [3]={num=1,res=0,prop={minister={{p4=2,index=1},{p3=6,index=2}}}},
            [4]={num=1,res=0,prop={p={{p5977=3,index=1},{p5975=4,index=2},{p5973=15,index=3}}}},
            [5]={num=1,res=0,prop={p={{p5956=4,index=1},{p20=12,index=4},{p19=40,index=5}},minister={{p1=10000,index=2},{p2=400,index=3}}}},
            [6]={num=1,res=0,prop={p={{p5981=5,index=2},{p5979=8,index=3}},minister={{p4=6,index=1}}}},
            [7]={num=1,res=0,prop={p={{p5977=10,index=2},{p5975=12,index=3},{p5973=55,index=4}},minister={{p3=10,index=1}}}},
            [8]={num=1,res=0,prop={p={{p5956=15,index=1},{p20=50,index=4},{p19=160,index=5}},minister={{p1=40000,index=2},{p2=1600,index=3}}}},
            [9]={num=1,res=0,prop={p={{p5981=16,index=2},{p5979=25,index=3}},minister={{p4=18,index=1}}}},
            [10]={num=1,res=0,prop={p={{p5977=28,index=2},{p5975=35,index=3},{p5973=160,index=4}},minister={{p3=30,index=1}}}},
            [11]={num=1,res=0,prop={p={{p5956=20,index=1},{p20=70,index=4},{p19=250,index=5}},minister={{p1=60000,index=2},{p2=2400,index=3}}}},
            [12]={num=1,res=0,prop={p={{p5981=55,index=2},{p5979=80,index=3}},minister={{p4=60,index=1}}}},
            [13]={num=1,res=0,prop={p={{p5977=95,index=2},{p5975=120,index=3},{p5973=550,index=4}},minister={{p3=100,index=1}}}},
            [14]={num=1,res=0,prop={p={{p5956=150,index=1},{p20=480,index=4},{p19=1700,index=5}},minister={{p1=400000,index=2},{p2=16000,index=3}}}},
            [15]={num=1,res=0,prop={p={{p5975=7,index=1},{p5973=30,index=2},{p5956=15,index=3}}}},
            [16]={num=1,res=0,prop={p={{p20=6,index=3},{p19=20,index=4}},minister={{p1=5000,index=1},{p2=200,index=2}}}},
            [17]={num=1,res=0,prop={p={{p6948=1,index=1},{p7380=2,index=2}}}},
            [18]={num=1,res=0,prop={at={{p3=1,index=1},{p2=4,index=2},{p1=40,index=3},{exp=10000,index=4}}}},
            [19]={num=1,res=0,prop={p={{p6949=2,index=1},{p6948=5,index=2},{p7380=10,index=3}}}},
            [20]={num=1,res=0,prop={p={{p5955=10,index=4}},at={{f73=1,index=1},{f72=2,index=2},{a701=5,index=3}}}},
            [21]={num=1,res=0,prop={at={{p3=2,index=1},{p2=8,index=2},{p1=80,index=3},{exp=20000,index=4},{p4=12,index=5}}}},
            [22]={num=1,res=0,prop={p={{p6950=3,index=1},{p6949=5,index=2},{p6948=12,index=3},{p7380=25,index=4}}}},
            [23]={num=1,res=0,prop={p={{p5953=35,index=5}},at={{f74=3,index=1},{f73=5,index=2},{f72=12,index=3},{a701=25,index=4}}}},
            [24]={num=1,res=0,prop={at={{p3=5,index=1},{p2=20,index=2},{p1=200,index=3},{exp=50000,index=4},{p4=30,index=5}}}},
            [25]={num=1,res=0,prop={p={{p6951=5,index=1},{p6950=9,index=2},{p6949=16,index=3},{p6948=36,index=4},{p7380=80,index=5}}}},
            [26]={num=1,res=0,prop={p={{p5861=55,index=6}},at={{f75=4,index=1},{f74=7,index=2},{f73=12,index=3},{f72=28,index=4},{a701=65,index=5}}}},
            [27]={num=1,res=0,prop={at={{p3=8,index=1},{p2=32,index=2},{p1=320,index=3},{exp=80000,index=4},{p4=50,index=5}}}},
            [28]={num=1,res=0,prop={p={{p6951=20,index=1},{p6950=35,index=2},{p6949=65,index=3},{p6948=150,index=4},{p7380=330,index=5}}}},
            [29]={num=1,res=0,prop={p={{p5861=220,index=6}},at={{f75=15,index=1},{f74=26,index=2},{f73=46,index=3},{f72=110,index=4},{a701=260,index=5}}}},
            [30]={num=1,res=0,prop={at={{p3=30,index=1},{p2=120,index=2},{p1=1200,index=3},{exp=300000,index=4},{p4=200,index=5}}}},
            [31]={num=1,res=0,prop={p={{p6948=5,index=1},{p7380=10,index=2}}}},
            [32]={num=1,res=0,prop={at={{p3=1,index=1},{p2=4,index=2},{p1=40,index=3},{exp=10000,index=4}}}},
            [33]={num=1,res=0,prop={p={{p5975=3,index=1},{p5973=12,index=2},{p5956=6,index=3},{p6948=2,index=4},{p7380=5,index=5}}}},
            [34]={num=1,res=0,prop={minister={{p1=5000,index=1},{p2=200,index=2}},at={{p1=20,index=3},{exp=5000,index=4}}}},
            [35]={num=1,res=0,prop={p={{p6949=2,index=3},{p6948=5,index=4},{p7380=10,index=5}},minister={{p4=2,index=1},{p3=6,index=2}}}},
            [36]={num=1,res=0,prop={p={{p5977=3,index=1},{p5975=4,index=2},{p5973=15,index=3}},at={{f73=1,index=4},{f72=3,index=5},{a701=6,index=6}}}},
            [37]={num=1,res=0,prop={p={{p5956=4,index=1}},minister={{p1=10000,index=2},{p2=400,index=3}},at={{p3=1,index=4},{p2=4,index=5},{p1=40,index=6},{exp=10000,index=7}}}},
            [38]={num=1,res=0,prop={p={{p5981=5,index=2},{p5979=8,index=3},{p6950=4,index=4},{p6949=6,index=5},{p6948=15,index=6}},minister={{p4=6,index=1}}}},
            [39]={num=1,res=0,prop={p={{p5977=10,index=2},{p5975=12,index=3}},minister={{p3=10,index=1}},at={{f74=2,index=4},{f73=4,index=5},{f72=8,index=6}}}},
            [40]={num=1,res=0,prop={minister={{p1=40000,index=1},{p2=1600,index=2}},at={{p3=4,index=3},{p2=16,index=4},{p1=160,index=5},{exp=40000,index=6},{p4=25,index=7}}}},
            [41]={num=1,res=0,prop={p={{p5981=16,index=2},{p5979=25,index=3},{p6951=7,index=4},{p6950=12,index=5},{p6949=22,index=6}},minister={{p4=18,index=1}}}},
            [42]={num=1,res=0,prop={p={{p5977=28,index=2},{p5975=35,index=3}},minister={{p3=30,index=1}},at={{f75=3,index=4},{f74=5,index=5},{f73=9,index=6}}}},
            [43]={num=1,res=0,prop={minister={{p1=60000,index=1},{p2=2400,index=2}},at={{p3=6,index=3},{p2=24,index=4},{p1=240,index=5},{exp=60000,index=6},{p4=40,index=7}}}},
            [44]={num=1,res=0,prop={p={{p5981=55,index=2},{p5979=80,index=3},{p6951=22,index=4},{p6950=38,index=5},{p6949=70,index=6}},minister={{p4=60,index=1}}}},
            [45]={num=1,res=0,prop={p={{p5977=95,index=2},{p5975=120,index=3}},minister={{p3=100,index=1}},at={{f75=12,index=4},{f74=20,index=5},{f73=38,index=6}}}},
            [46]={num=1,res=0,prop={minister={{p1=400000,index=1},{p2=16000,index=2}},at={{p3=40,index=3},{p2=160,index=4},{p1=1600,index=5},{exp=400000,index=6},{p4=260,index=7}}}},
            [47]={num=1,res=0,prop={p={{p5975=7,index=1},{p5973=30,index=2},{p5956=15,index=3},{p6948=5,index=4},{p7380=10,index=5}}}},
            [48]={num=1,res=0,prop={minister={{p1=5000,index=1},{p2=200,index=2}},at={{p2=2,index=3},{p1=20,index=4},{exp=5000,index=5}}}},
        },
        --兑换商店商品
        -- id : 
        -- type : 消耗类型（1-历练币，2-金币）
        -- dj : 消耗道具
        -- db : 价格
        -- max : 限购次数
        -- rank : 限购条件（积分排行榜名次在rank以内含rank，若没有排名限制，则填0）
        -- warTech : 解锁兑换需要天梯科技对应科技id（不填表示初始就存在，与天梯科技无关）
        -- r : 奖励
        sp={
            {id=1,type=1,dj="p6663",db=999,max=3,rank=50,r={p={{p6618=1,index=1}}}},
            {id=2,type=1,dj="p6663",db=660,max=5,rank=100,r={p={{p6951=5,index=1}}}},
            {id=3,type=1,dj="p6663",db=660,max=5,rank=100,r={at={{f75=5,index=1}}}},
            {id=4,type=1,dj="p6663",db=380,max=5,rank=100,r={p={{p6950=5,index=1}}}},
            {id=5,type=1,dj="p6663",db=380,max=5,rank=100,r={at={{f74=5,index=1}}}},
            {id=6,type=1,dj="p6663",db=480,max=2,rank=100,r={minister={{p4=10,index=1}}}},
            {id=7,type=1,dj="p6663",db=520,max=5,rank=100,r={p={{p5981=10,index=1}}}},
            {id=8,type=1,dj="p6663",db=350,max=5,rank=200,r={p={{p5979=10,index=1}}}},
            {id=9,type=1,dj="p6663",db=420,max=5,rank=200,r={p={{p6949=10,index=1}}}},
            {id=10,type=1,dj="p6663",db=420,max=5,rank=200,r={at={{f73=10,index=1}}}},
            {id=11,type=1,dj="p6663",db=155,max=3,rank=200,r={minister={{p3=10,index=1}}}},
            {id=12,type=1,dj="p6663",db=165,max=5,rank=200,r={p={{p5977=10,index=1}}}},
            {id=13,type=1,dj="p6663",db=150,max=10,rank=200,warTech="t2002",r={p={{p8010=5,index=1}}}},
            {id=14,type=1,dj="p6663",db=60,max=20,rank=200,warTech="t2002",r={p={{p8011=10,index=1}}}},
            {id=15,type=1,dj="p6663",db=99,max=1,rank=200,r={p={{p7376=1,index=1}}}},
            {id=16,type=1,dj="p6663",db=99,max=1,rank=200,r={p={{p7379=1,index=1}}}},
            {id=17,type=1,dj="p6663",db=120,max=5,rank=0,r={p={{p5975=10,index=1}}}},
            {id=18,type=1,dj="p6663",db=180,max=5,rank=0,r={p={{p6948=10,index=1}}}},
            {id=19,type=1,dj="p6663",db=180,max=5,rank=0,r={at={{f72=10,index=1}}}},
            {id=20,type=1,dj="p6663",db=30,max=5,rank=0,r={p={{p5973=10,index=1}}}},
            {id=21,type=1,dj="p6663",db=60,max=5,rank=0,r={p={{p5987=10,index=1}}}},
            {id=22,type=1,dj="p6663",db=32,max=5,rank=0,r={p={{p5985=10,index=1}}}},
            {id=23,type=1,dj="p6663",db=25,max=5,rank=0,r={p={{p5983=10,index=1}}}},
            {id=24,type=1,dj="p6663",db=60,max=5,rank=0,r={p={{p6030=10,index=1}}}},
            {id=25,type=1,dj="p6663",db=75,max=5,rank=0,r={at={{a701=10,index=1}}}},
            {id=26,type=1,dj="p6663",db=120,max=999,rank=0,r={p={{p6123=5,index=1}}}},
            {id=27,type=1,dj="p6663",db=30,max=999,rank=0,r={at={{p4=10,index=1}}}},
            {id=28,type=1,dj="p6663",db=10,max=999,rank=0,r={minister={{p1=5000,index=1}}}},
            {id=29,type=1,dj="p6663",db=10,max=999,rank=0,r={minister={{p2=200,index=1}}}},
        },
    },
    [8]={
        --备注
        --主题持续时间，活动开启时开始计算；主题任务持续时间、竞技场主题持续时间、竞技排行榜周期持续时间由该字段控制
        --主题持续时间到期后，活动主题刷新切换至一下主题，由生效系统切换时间字段控制切换至，最后一个主题持续至活动结束；主题刷新后，任务组及进度奖励更换，竞技场生效系统更换，竞技排行榜结算，挑战次数重置
        --积分找回持续时间，改字段只控制允许积分找回的时间段，不涉及奖励找回
        
        --活动类型
        _activeCfg=true,
        
        --活动排序id
        sortId=233,
        
        --活动类型
        type=1,
        
        --活动预告时间
        yg=86400,
        
        --活动开启天数
        kf=8,
        
        --是否可选择主题（1可选，0不可选）
        kx=1,
        
        --玩家参与等级限制
        lv=65,
        
        --积分排行榜积分限制（上榜门槛）
        Jk=1000,
        
        --竞技排行榜积分限制（上榜门槛）
        mk=1000,
        
        --兑换商店开启时间点（从活动开始时计算；商店开启时间点前，玩家仅可预览商店）
        skq=172800,
        
        --兑换商店兑换时间（秒，从兑换商店开启时计算；期间内玩家可自有兑换商品）
        dh=518400,
        
        --初始挑战次数
        tz=10,
        
        --每恢复一次挑战次数所需时间（秒）
        hf=7200,
        
        --购买挑战次数上限
        gm=-1,
        
        --单次购买挑战次数
        atz=5,
        
        --购买挑战次数价格
        mtz={100,300,500,800,1100,1500},
        
        --换一批CD时间（单位：秒）
        hyp=5,
        
        --带兵基数
        dbl=1000,
        
        --兑兵比例（1：x）填入值为x
        exchange=200,
        
        --可上阵最低等级战舰
        troopLevel=5.5,
        
        --单次匹配对手数量
        pp=5,
        
        --初始积分
        initScore=1000,
        
        --奖励预览
        -- zt : 主题
        -- r : 奖励
        yl={
            {zt={1},r={p={{p7495=0,index=1},{p7496=0,index=2},{p419=0,index=3},{p6620=0,index=4},{p5861=0,index=5},{p6663=0,index=6},{p5651=0,index=7}},uniadj={{p2=0,index=8}}}},
            {zt={2},r={p={{p7377=0,index=1},{p7378=0,index=2},{p419=0,index=3},{p6620=0,index=4},{p5861=0,index=5},{p6663=0,index=6},{p6950=0,index=7},{p6123=0,index=8}}}},
            {zt={3},r={p={{p55=0,index=1},{p6620=0,index=2},{p5861=0,index=3},{p6663=0,index=4},{p6065=0,index=5}}}},
        },
        --本期生效系统（1=海兵方阵，2=异星科技，3=异星武器+宝石，4=异星战略,5=组件，6=战争指挥部,7=超级装备+装备科技，8=指挥官徽章，9=战机系统，10=补给舰系统，11=配件，12=内政官，13=ai部队，14=将领（含副官））
        -- id : 生效系统
        -- r : 选择奖励
        ti={
            {id={14},r={p={{p6666=3,index=1}}}},
            {id={13},r={at={{exp=20000,index=1}}}},
            {id={14,13},r={p={{p20=20,index=1}}}},
        },
        --任务排序（仅前端数据统计使用）
        rwg={
            [1]={"lt1","lt2","lt3","lt4"},
            [2]={"lt1","lt2","lt3","lt4"},
            [3]={"lt1","lt2","lt3","lt4"},
        },
        
        --历练任务（lt1=在本主题下挑战x次；lt2=在本主题下累计胜利x次；lt3=在本主题下连续胜利x次；lt4=在本主题下购买x次任意特惠礼包）
        -- num : 参数1
        -- value2 : 参数2（特殊任务会包含2个参数)
        -- xj : 推荐星级
        -- zt : 主题图（icon1-竞技场任务主题图，icon2-坦克兵种任务主题图，icon3-通用任务主题图，icon4-付费任务主题图）
        -- point : 积分
        -- r : 奖励
        rw={
            [1]={
                lt1={
                    {num=1,xj=1,zt="icon1",point=5,r={p={{p6663=8,index=2},{p448=1,index=3}},lldj={{j1=5,index=1}}}},
                    {num=3,xj=1,zt="icon1",point=10,r={p={{p6663=8,index=2},{p448=1,index=3}},lldj={{j1=10,index=1}}}},
                    {num=5,xj=1,zt="icon1",point=15,r={p={{p6663=8,index=2},{p448=1,index=3}},lldj={{j1=15,index=1}}}},
                    {num=10,xj=2,zt="icon1",point=20,r={p={{p6663=10,index=2},{p448=2,index=3}},lldj={{j1=20,index=1}}}},
                    {num=15,xj=2,zt="icon1",point=25,r={p={{p6663=15,index=2},{p448=2,index=3}},lldj={{j1=25,index=1}}}},
                    {num=20,xj=2,zt="icon1",point=30,r={p={{p6663=18,index=2},{p448=2,index=3}},lldj={{j1=30,index=1}}}},
                    {num=25,xj=3,zt="icon1",point=35,r={p={{p6663=20,index=2},{p448=3,index=3}},lldj={{j1=35,index=1}}}},
                    {num=30,xj=3,zt="icon1",point=40,r={p={{p6663=20,index=2},{p448=3,index=3}},lldj={{j1=40,index=1}}}},
                    {num=40,xj=3,zt="icon1",point=45,r={p={{p6663=22,index=2},{p448=3,index=3}},lldj={{j1=45,index=1}}}},
                    {num=50,xj=3,zt="icon1",point=50,r={p={{p6663=22,index=2},{p448=3,index=3}},lldj={{j1=50,index=1}}}},
                },
                lt2={
                    {num=1,xj=2,zt="icon2",point=5,r={p={{p6663=8,index=2},{p6666=1,index=3}},lldj={{j1=5,index=1}}}},
                    {num=2,xj=2,zt="icon2",point=10,r={p={{p6663=8,index=2},{p6666=1,index=3}},lldj={{j1=10,index=1}}}},
                    {num=3,xj=2,zt="icon2",point=15,r={p={{p6663=8,index=2},{p6666=1,index=3}},lldj={{j1=15,index=1}}}},
                    {num=5,xj=3,zt="icon2",point=20,r={p={{p6663=10,index=2},{p6666=1,index=3}},lldj={{j1=20,index=1}}}},
                    {num=8,xj=3,zt="icon2",point=25,r={p={{p6663=15,index=2},{p6666=1,index=3}},lldj={{j1=25,index=1}}}},
                    {num=10,xj=3,zt="icon2",point=30,r={p={{p6663=18,index=2},{p6666=1,index=3}},lldj={{j1=30,index=1}}}},
                    {num=15,xj=4,zt="icon2",point=35,r={p={{p6663=20,index=2},{p6666=1,index=3}},lldj={{j1=35,index=1}}}},
                    {num=20,xj=4,zt="icon2",point=40,r={p={{p6663=20,index=2},{p6666=1,index=3}},lldj={{j1=40,index=1}}}},
                    {num=25,xj=4,zt="icon2",point=45,r={p={{p6663=22,index=2},{p6666=1,index=3}},lldj={{j1=45,index=1}}}},
                    {num=30,xj=4,zt="icon2",point=50,r={p={{p6663=22,index=2},{p6666=1,index=3}},lldj={{j1=50,index=1}}}},
                },
                lt3={
                    {num=1,xj=3,zt="icon3",point=20,r={p={{p6663=12,index=2},{p5827=2,index=3}},lldj={{j1=20,index=1}}}},
                    {num=2,xj=3,zt="icon3",point=20,r={p={{p6663=12,index=2},{p5827=2,index=3}},lldj={{j1=20,index=1}}}},
                    {num=3,xj=4,zt="icon3",point=20,r={p={{p6663=12,index=2},{p5827=2,index=3}},lldj={{j1=20,index=1}}}},
                    {num=5,xj=4,zt="icon3",point=40,r={p={{p6663=18,index=2},{p5827=3,index=3}},lldj={{j1=40,index=1}}}},
                    {num=8,xj=5,zt="icon3",point=60,r={p={{p6663=22,index=2},{p5827=3,index=3}},lldj={{j1=60,index=1}}}},
                    {num=10,xj=5,zt="icon3",point=40,r={p={{p6663=30,index=2},{p5827=3,index=3}},lldj={{j1=40,index=1}}}},
                },
                lt4={
                    {num=1,xj=5,zt="icon4",point=100,r={p={{p6663=15,index=2},{p5955=5,index=3}},lldj={{j1=100,index=1}}}},
                    {num=2,xj=5,zt="icon4",point=100,r={p={{p6663=15,index=2},{p5953=5,index=3}},lldj={{j1=100,index=1}}}},
                    {num=3,xj=5,zt="icon4",point=100,r={p={{p6663=15,index=2},{p5953=5,index=3}},lldj={{j1=100,index=1}}}},
                    {num=4,xj=5,zt="icon4",point=100,r={p={{p6663=15,index=2},{p5953=5,index=3}},lldj={{j1=100,index=1}}}},
                    {num=6,xj=5,zt="icon4",point=100,r={p={{p6663=30,index=2},{p5861=10,index=3}},lldj={{j1=100,index=1}}}},
                    {num=8,xj=5,zt="icon4",point=100,r={p={{p6663=30,index=2},{p5861=10,index=3}},lldj={{j1=100,index=1}}}},
                    {num=10,xj=5,zt="icon4",point=100,r={p={{p6663=30,index=2},{p5861=10,index=3}},lldj={{j1=100,index=1}}}},
                },
            },
            [2]={
                lt1={
                    {num=1,xj=1,zt="icon1",point=5,r={p={{p6663=8,index=2}},lldj={{j1=5,index=1}},at={{exp=2000,index=3}}}},
                    {num=3,xj=1,zt="icon1",point=10,r={p={{p6663=8,index=2}},lldj={{j1=10,index=1}},at={{exp=2000,index=3}}}},
                    {num=5,xj=1,zt="icon1",point=15,r={p={{p6663=8,index=2}},lldj={{j1=15,index=1}},at={{exp=2000,index=3}}}},
                    {num=10,xj=2,zt="icon1",point=20,r={p={{p6663=10,index=2}},lldj={{j1=20,index=1}},at={{exp=3000,index=3}}}},
                    {num=15,xj=2,zt="icon1",point=25,r={p={{p6663=15,index=2}},lldj={{j1=25,index=1}},at={{exp=3000,index=3}}}},
                    {num=20,xj=2,zt="icon1",point=30,r={p={{p6663=18,index=2}},lldj={{j1=30,index=1}},at={{exp=4000,index=3}}}},
                    {num=25,xj=3,zt="icon1",point=35,r={p={{p6663=20,index=2}},lldj={{j1=35,index=1}},at={{exp=5000,index=3}}}},
                    {num=30,xj=3,zt="icon1",point=40,r={p={{p6663=20,index=2}},lldj={{j1=40,index=1}},at={{exp=5000,index=3}}}},
                    {num=40,xj=3,zt="icon1",point=45,r={p={{p6663=22,index=2}},lldj={{j1=45,index=1}},at={{exp=5000,index=3}}}},
                    {num=50,xj=3,zt="icon1",point=50,r={p={{p6663=22,index=2}},lldj={{j1=50,index=1}},at={{exp=5000,index=3}}}},
                },
                lt2={
                    {num=1,xj=2,zt="icon2",point=5,r={p={{p6663=8,index=2}},lldj={{j1=5,index=1}},at={{p1=8,index=3}}}},
                    {num=2,xj=2,zt="icon2",point=10,r={p={{p6663=8,index=2}},lldj={{j1=10,index=1}},at={{p1=8,index=3}}}},
                    {num=3,xj=2,zt="icon2",point=15,r={p={{p6663=8,index=2}},lldj={{j1=15,index=1}},at={{p1=8,index=3}}}},
                    {num=5,xj=3,zt="icon2",point=20,r={p={{p6663=10,index=2}},lldj={{j1=20,index=1}},at={{p1=10,index=3}}}},
                    {num=8,xj=3,zt="icon2",point=25,r={p={{p6663=15,index=2}},lldj={{j1=25,index=1}},at={{p1=10,index=3}}}},
                    {num=10,xj=3,zt="icon2",point=30,r={p={{p6663=18,index=2}},lldj={{j1=30,index=1}},at={{p1=12,index=3}}}},
                    {num=15,xj=4,zt="icon2",point=35,r={p={{p6663=20,index=2}},lldj={{j1=35,index=1}},at={{p1=16,index=3}}}},
                    {num=20,xj=4,zt="icon2",point=40,r={p={{p6663=20,index=2}},lldj={{j1=40,index=1}},at={{p1=16,index=3}}}},
                    {num=25,xj=4,zt="icon2",point=45,r={p={{p6663=22,index=2}},lldj={{j1=45,index=1}},at={{p1=16,index=3}}}},
                    {num=30,xj=4,zt="icon2",point=50,r={p={{p6663=22,index=2}},lldj={{j1=50,index=1}},at={{p1=16,index=3}}}},
                },
                lt3={
                    {num=1,xj=3,zt="icon3",point=20,r={p={{p6663=12,index=2}},lldj={{j1=20,index=1}},at={{p2=2,index=3}}}},
                    {num=2,xj=3,zt="icon3",point=20,r={p={{p6663=12,index=2}},lldj={{j1=20,index=1}},at={{p2=2,index=3}}}},
                    {num=3,xj=4,zt="icon3",point=20,r={p={{p6663=12,index=2}},lldj={{j1=20,index=1}},at={{p2=2,index=3}}}},
                    {num=5,xj=4,zt="icon3",point=40,r={p={{p6663=18,index=2}},lldj={{j1=40,index=1}},at={{p2=2,index=3}}}},
                    {num=8,xj=5,zt="icon3",point=60,r={p={{p6663=22,index=2}},lldj={{j1=60,index=1}},at={{p2=3,index=3}}}},
                    {num=10,xj=5,zt="icon3",point=40,r={p={{p6663=30,index=2}},lldj={{j1=40,index=1}},at={{p2=3,index=3}}}},
                },
                lt4={
                    {num=1,xj=5,zt="icon4",point=100,r={p={{p6663=15,index=2},{p5955=5,index=3}},lldj={{j1=100,index=1}},at={{p3=1,index=4}}}},
                    {num=2,xj=5,zt="icon4",point=100,r={p={{p6663=15,index=2},{p5953=5,index=3}},lldj={{j1=100,index=1}},at={{p3=1,index=4}}}},
                    {num=3,xj=5,zt="icon4",point=100,r={p={{p6663=15,index=2},{p5953=5,index=3}},lldj={{j1=100,index=1}},at={{p3=1,index=4}}}},
                    {num=4,xj=5,zt="icon4",point=100,r={p={{p6663=15,index=2},{p5953=5,index=3}},lldj={{j1=100,index=1}},at={{p3=1,index=4}}}},
                    {num=6,xj=5,zt="icon4",point=100,r={p={{p6663=30,index=2},{p5861=10,index=3}},lldj={{j1=100,index=1}},at={{p3=2,index=4}}}},
                    {num=8,xj=5,zt="icon4",point=100,r={p={{p6663=30,index=2},{p5861=10,index=3}},lldj={{j1=100,index=1}},at={{p3=2,index=4}}}},
                    {num=10,xj=5,zt="icon4",point=100,r={p={{p6663=30,index=2},{p5861=10,index=3}},lldj={{j1=100,index=1}},at={{p3=2,index=4}}}},
                },
            },
            [3]={
                lt1={
                    {num=1,xj=1,zt="icon1",point=5,r={p={{p6663=8,index=2},{p5935=1,index=3}},lldj={{j1=5,index=1}}}},
                    {num=3,xj=1,zt="icon1",point=10,r={p={{p6663=8,index=2},{p5935=1,index=3}},lldj={{j1=10,index=1}}}},
                    {num=5,xj=1,zt="icon1",point=15,r={p={{p6663=8,index=2},{p5935=1,index=3}},lldj={{j1=15,index=1}}}},
                    {num=10,xj=2,zt="icon1",point=20,r={p={{p6663=10,index=2},{p5935=1,index=3},{p6065=2,index=4}},lldj={{j1=20,index=1}}}},
                    {num=15,xj=2,zt="icon1",point=25,r={p={{p6663=15,index=2},{p5935=1,index=3},{p6065=2,index=4}},lldj={{j1=25,index=1}}}},
                    {num=20,xj=2,zt="icon1",point=30,r={p={{p6663=18,index=2},{p5935=1,index=3},{p6065=2,index=4}},lldj={{j1=30,index=1}}}},
                    {num=25,xj=3,zt="icon1",point=35,r={p={{p6663=20,index=2},{p5954=1,index=3},{p6065=3,index=4}},lldj={{j1=35,index=1}}}},
                    {num=30,xj=3,zt="icon1",point=40,r={p={{p6663=20,index=2},{p5954=1,index=3},{p6065=4,index=4}},lldj={{j1=40,index=1}}}},
                    {num=40,xj=3,zt="icon1",point=45,r={p={{p6663=22,index=2},{p5954=1,index=3},{p6065=5,index=4}},lldj={{j1=45,index=1}}}},
                    {num=50,xj=3,zt="icon1",point=50,r={p={{p6663=22,index=2},{p5954=1,index=3},{p6065=5,index=4}},lldj={{j1=50,index=1}}}},
                },
                lt2={
                    {num=1,xj=2,zt="icon2",point=5,r={p={{p6663=8,index=2},{p5935=1,index=3}},lldj={{j1=5,index=1}}}},
                    {num=2,xj=2,zt="icon2",point=10,r={p={{p6663=8,index=2},{p5935=1,index=3}},lldj={{j1=10,index=1}}}},
                    {num=3,xj=2,zt="icon2",point=15,r={p={{p6663=8,index=2},{p5935=1,index=3}},lldj={{j1=15,index=1}}}},
                    {num=5,xj=3,zt="icon2",point=20,r={p={{p6663=10,index=2},{p5935=1,index=3},{p6065=2,index=4}},lldj={{j1=20,index=1}}}},
                    {num=8,xj=3,zt="icon2",point=25,r={p={{p6663=15,index=2},{p5935=1,index=3},{p6065=2,index=4}},lldj={{j1=25,index=1}}}},
                    {num=10,xj=3,zt="icon2",point=30,r={p={{p6663=18,index=2},{p5935=1,index=3},{p6065=2,index=4}},lldj={{j1=30,index=1}}}},
                    {num=15,xj=4,zt="icon2",point=35,r={p={{p6663=20,index=2},{p5954=1,index=3},{p6065=3,index=4}},lldj={{j1=35,index=1}}}},
                    {num=20,xj=4,zt="icon2",point=40,r={p={{p6663=20,index=2},{p5954=1,index=3},{p6065=4,index=4}},lldj={{j1=40,index=1}}}},
                    {num=25,xj=4,zt="icon2",point=45,r={p={{p6663=22,index=2},{p5954=1,index=3},{p6065=5,index=4}},lldj={{j1=45,index=1}}}},
                    {num=30,xj=4,zt="icon2",point=50,r={p={{p6663=22,index=2},{p5954=1,index=3},{p6065=5,index=4}},lldj={{j1=50,index=1}}}},
                },
                lt3={
                    {num=1,xj=3,zt="icon3",point=20,r={p={{p6663=12,index=2},{p5935=1,index=3},{p6065=2,index=4}},lldj={{j1=20,index=1}}}},
                    {num=2,xj=3,zt="icon3",point=20,r={p={{p6663=12,index=2},{p5935=1,index=3},{p6065=3,index=4}},lldj={{j1=20,index=1}}}},
                    {num=3,xj=4,zt="icon3",point=20,r={p={{p6663=12,index=2},{p5935=1,index=3},{p6065=4,index=4}},lldj={{j1=20,index=1}}}},
                    {num=5,xj=4,zt="icon3",point=40,r={p={{p6663=18,index=2},{p5954=1,index=3},{p6065=5,index=4}},lldj={{j1=40,index=1}}}},
                    {num=8,xj=5,zt="icon3",point=60,r={p={{p6663=22,index=2},{p5954=1,index=3},{p6065=5,index=4}},lldj={{j1=60,index=1}}}},
                    {num=10,xj=5,zt="icon3",point=40,r={p={{p6663=30,index=2},{p5954=2,index=3},{p6065=5,index=4}},lldj={{j1=40,index=1}}}},
                },
                lt4={
                    {num=1,xj=5,zt="icon4",point=100,r={p={{p6663=15,index=2},{p5955=5,index=3}},lldj={{j1=100,index=1}}}},
                    {num=2,xj=5,zt="icon4",point=100,r={p={{p6663=15,index=2},{p5953=5,index=3}},lldj={{j1=100,index=1}}}},
                    {num=3,xj=5,zt="icon4",point=100,r={p={{p6663=15,index=2},{p5953=5,index=3}},lldj={{j1=100,index=1}}}},
                    {num=4,xj=5,zt="icon4",point=100,r={p={{p6663=15,index=2},{p5953=5,index=3}},lldj={{j1=100,index=1}}}},
                    {num=6,xj=5,zt="icon4",point=100,r={p={{p6663=30,index=2},{p5861=10,index=3}},lldj={{j1=100,index=1}}}},
                    {num=8,xj=5,zt="icon4",point=100,r={p={{p6663=30,index=2},{p5861=10,index=3}},lldj={{j1=100,index=1}}}},
                    {num=10,xj=5,zt="icon4",point=100,r={p={{p6663=30,index=2},{p5861=10,index=3}},lldj={{j1=100,index=1}}}},
                },
            },
        },
        --进度奖励
        -- mb : 目标积分
        -- id : buff
        -- value : 加成值（百分比）
        -- zs : 是否展示首个道具
        -- r : 奖励
        jd={
            [1]={
                {mb=100,id="dmg",value=0.05,zs=0,r={f={{e1=20000,index=3}},p={{p6663=30,index=1},{p933=10,index=2}},lldj={{b1=1,index=4}}}},
                {mb=200,id="dmg",value=0.06,zs=0,r={p={{p6663=40,index=1},{p8011=5,index=2},{p5829=5,index=4}},uniadj={{p1=5,index=3}},lldj={{b2=1,index=5}}}},
                {mb=350,id="dmg",value=0.07,zs=1,r={f={{e3=20000,index=5}},p={{p6663=55,index=2},{p8011=5,index=3},{p5652=10,index=4}},lldj={{p1=1,index=1},{b3=1,index=6}}}},
                {mb=500,id="dmg",value=0.08,zs=1,r={p={{p6663=70,index=2},{p8011=10,index=3},{p5829=10,index=5}},lldj={{p2=1,index=1},{b4=1,index=6}},uniadj={{p1=8,index=4}}}},
                {mb=750,id="dmg",value=0.09,zs=1,r={f={{e2=20000,index=5}},p={{p6663=100,index=2},{p8011=10,index=3},{p5652=20,index=4}},lldj={{p3=1,index=1},{b5=1,index=6}}}},
                {mb=1000,id="dmg",value=0.1,zs=1,r={p={{p7496=1,index=1},{p6663=120,index=3},{p8011=20,index=4},{p5652=20,index=6}},lldj={{p4=1,index=2},{b6=1,index=7}},uniadj={{p2=5,index=5}}}},
            },
            [2]={
                {mb=100,id="dmg_reduce",value=0.05,zs=0,r={p={{p6663=30,index=1},{p5951=3,index=2},{p6124=10,index=3}},lldj={{b7=1,index=4}}}},
                {mb=200,id="dmg_reduce",value=0.06,zs=0,r={p={{p6663=40,index=1},{p8011=5,index=2},{p5951=3,index=3},{p6124=10,index=4}},lldj={{b8=1,index=5}}}},
                {mb=350,id="dmg_reduce",value=0.07,zs=1,r={p={{p6663=55,index=2},{p8011=5,index=3},{p5951=5,index=4},{p6124=10,index=5}},lldj={{p1=1,index=1},{b9=1,index=6}}}},
                {mb=500,id="dmg_reduce",value=0.08,zs=1,r={p={{p6663=70,index=2},{p8011=10,index=3},{p5988=3,index=4},{p6124=10,index=5}},lldj={{p2=1,index=1},{b10=1,index=6}}}},
                {mb=750,id="dmg_reduce",value=0.09,zs=1,r={p={{p6663=100,index=2},{p8011=10,index=3},{p5988=5,index=4},{p6124=10,index=5}},lldj={{p3=1,index=1},{b11=1,index=6}}}},
                {mb=1000,id="dmg_reduce",value=0.1,zs=1,r={p={{p7378=1,index=1},{p6663=120,index=3},{p8011=20,index=4},{p5988=10,index=5},{p6124=10,index=6}},lldj={{p4=1,index=2},{b12=1,index=7}}}},
            },
            [3]={
                {mb=100,zs=0,r={p={{p6663=30,index=1},{p6066=50,index=2},{p6331=5,index=3}}}},
                {mb=200,zs=0,r={p={{p6663=40,index=1},{p5955=10,index=2},{p8011=10,index=3},{p6066=60,index=4},{p6331=5,index=5}}}},
                {mb=350,zs=1,r={p={{p6663=55,index=2},{p5953=10,index=3},{p8011=10,index=4},{p6066=70,index=5},{p6333=10,index=6}},lldj={{p1=1,index=1}}}},
                {mb=500,zs=1,r={p={{p6663=70,index=2},{p5861=15,index=3},{p8011=20,index=4},{p6066=80,index=5},{p6333=10,index=6}},lldj={{p2=1,index=1}}}},
                {mb=750,zs=1,r={p={{p6663=100,index=2},{p5861=20,index=3},{p8011=20,index=4},{p6066=90,index=5},{p6333=15,index=6}},lldj={{p3=1,index=1}}}},
                {mb=1000,zs=1,r={p={{p6663=120,index=2},{p5861=25,index=3},{p8011=40,index=4},{p6066=100,index=5},{p6333=20,index=6}},lldj={{p4=1,index=1}}}},
            },
        },
        --前端buff参数展示输出
        itemValueTb={
            b100={0,0},
            b200={0,0},
            b1={1,0.05},
            b2={2,0.06},
            b3={3,0.07},
            b4={4,0.08},
            b5={5,0.09},
            b6={6,0.1},
            b7={1,0.05},
            b8={2,0.06},
            b9={3,0.07},
            b10={4,0.08},
            b11={5,0.09},
            b12={6,0.1},
            p1={cn={8,7},gem={8,1}},
            p2={cn={11,10},gem={2,9}},
            p3={cn={14,13},gem={3,7}},
            p4={cn={17,16},gem={4,3}},
        },
        
        --竞技场排行榜奖励(51及51名后的玩家均为统一档奖励）
        -- mc : 名次
        -- r : 奖励
        pre={
            [1]={
                {mc={1,1},r={p={{p6663=1400,index=1},{p7495=1,index=2},{p419=5,index=3},{p6620=5,index=4},{p5652=60,index=5}},uniadj={{p2=20,index=6}}}},
                {mc={2,3},r={p={{p6663=1200,index=1},{p7495=1,index=2},{p419=3,index=3},{p6620=3,index=4},{p5652=50,index=5}},uniadj={{p2=15,index=6}}}},
                {mc={4,5},r={p={{p6663=1170,index=1},{p7495=1,index=2},{p419=2,index=3},{p6620=1,index=4},{p5652=40,index=5}},uniadj={{p2=15,index=6}}}},
                {mc={6,10},r={p={{p6663=980,index=1},{p419=1,index=2},{p5652=30,index=3}},uniadj={{p2=10,index=4}}}},
                {mc={11,20},r={p={{p6663=700,index=1},{p6480=1,index=2},{p5652=20,index=3}},uniadj={{p2=8,index=4}}}},
                {mc={21,30},r={p={{p6663=560,index=1},{p418=3,index=2},{p5652=15,index=3}},uniadj={{p2=5,index=4}}}},
                {mc={31,50},r={p={{p6663=420,index=1},{p418=1,index=2},{p5652=10,index=3}},uniadj={{p2=3,index=4}}}},
                {mc={51,100},r={p={{p6663=336,index=1},{p5652=10,index=2}}}},
                {mc={101,200},r={p={{p6663=280,index=1},{p5652=10,index=2}}}},
                {mc={201,999999},r={p={{p6663=140,index=1},{p5652=10,index=2}}}},
            },
            [2]={
                {mc={1,1},r={p={{p6663=1400,index=1},{p7377=1,index=2},{p419=5,index=3},{p6620=5,index=4},{p6950=10,index=5},{p6123=15,index=6}}}},
                {mc={2,3},r={p={{p6663=1200,index=1},{p7377=1,index=2},{p419=3,index=3},{p6620=3,index=4},{p6950=8,index=5},{p6123=15,index=6}}}},
                {mc={4,5},r={p={{p6663=1170,index=1},{p7377=1,index=2},{p419=2,index=3},{p6620=1,index=4},{p6950=5,index=5},{p6123=15,index=6}}}},
                {mc={6,10},r={p={{p6663=980,index=1},{p419=1,index=2},{p6949=5,index=3},{p6123=15,index=4}}}},
                {mc={11,20},r={p={{p6663=700,index=1},{p6480=1,index=2},{p6123=15,index=3}}}},
                {mc={21,30},r={p={{p6663=560,index=1},{p418=3,index=2},{p6123=12,index=3}}}},
                {mc={31,50},r={p={{p6663=420,index=1},{p418=1,index=2},{p6123=10,index=3}}}},
                {mc={51,100},r={p={{p6663=336,index=1},{p6123=8,index=2}}}},
                {mc={101,200},r={p={{p6663=280,index=1},{p6123=6,index=2}}}},
                {mc={201,999999},r={p={{p6663=140,index=1},{p6123=3,index=2}}}},
            },
            [3]={
                {mc={1,1},r={p={{p6663=1400,index=1},{p6620=5,index=2},{p8010=100,index=3},{p6950=10,index=5},{p933=150,index=6}},uniadj={{p2=10,index=4}}}},
                {mc={2,3},r={p={{p6663=1200,index=1},{p6620=3,index=2},{p8010=80,index=3},{p6950=8,index=5},{p933=120,index=6}},uniadj={{p2=8,index=4}}}},
                {mc={4,5},r={p={{p6663=1170,index=1},{p6620=1,index=2},{p8010=60,index=3},{p6950=6,index=5},{p933=80,index=6}},uniadj={{p2=5,index=4}}}},
                {mc={6,10},r={p={{p6663=980,index=1},{p8010=40,index=2},{p6950=5,index=4},{p933=50,index=5}},uniadj={{p2=3,index=3}}}},
                {mc={11,20},r={p={{p6663=700,index=1},{p8010=30,index=2},{p6949=5,index=4},{p933=30,index=5}},uniadj={{p2=2,index=3}}}},
                {mc={21,50},r={p={{p6663=560,index=1},{p8010=20,index=2},{p6949=3,index=4},{p933=10,index=5}},uniadj={{p2=1,index=3}}}},
                {mc={51,100},r={p={{p6663=420,index=1},{p8010=10,index=2},{p6949=2,index=3},{p933=10,index=4}}}},
                {mc={101,200},r={p={{p6663=336,index=1},{p6949=2,index=2},{p933=10,index=3}}}},
                {mc={201,500},r={p={{p6663=280,index=1},{p6949=1,index=2},{p933=10,index=3}}}},
                {mc={501,999999},r={p={{p6663=140,index=1},{p6949=1,index=2},{p933=10,index=3}}}},
            },
        },
        --礼包(jf-任务积分到达num分,前端显示折扣数为后RMB/折扣前RMB）
        -- index : 
        -- chargeTypeCN : 国内购买方式（1=直购，2=消耗钻石）
        -- chargeCN : 国内档位
        -- chargeTypeGEM : 德国购买方式（1=直购，2=消耗钻石）
        -- chargeGEM : 德国档位
        -- max : 限购次数
        -- enum : 拥有折扣次数（0-不展示，1-展示；6号宝箱固定展示宝箱内首个道具）
        -- tj : 任务参数（折扣卷获取条件）
        -- value : 任务参数
        -- pool : 定制池
        -- poolG : 定制池（德国）
        th={
            [1]={
                {index=1,chargeTypeCN=1,chargeCN={8,7},chargeTypeGEM=1,chargeGEM={8,1},max=3,enum=1,tj="jf",value=350,pool={1,2},poolG={15,16}},
                {index=2,chargeTypeCN=1,chargeCN={11,10},chargeTypeGEM=1,chargeGEM={2,9},max=3,enum=1,tj="jf",value=500,pool={3,4,5},poolG={3,4,5}},
                {index=3,chargeTypeCN=1,chargeCN={14,13},chargeTypeGEM=1,chargeGEM={3,7},max=3,enum=1,tj="jf",value=750,pool={6,7,8},poolG={6,7,8}},
                {index=4,chargeTypeCN=1,chargeCN={17,16},chargeTypeGEM=1,chargeGEM={4,3},max=3,enum=1,tj="jf",value=1000,pool={9,10,11},poolG={9,10,11}},
                {index=5,chargeTypeCN=1,chargeCN={21},chargeTypeGEM=1,chargeGEM={6},max=2,enum=0,pool={12,13,14},poolG={12,13,14}},
            },
            [2]={
                {index=1,chargeTypeCN=1,chargeCN={8,7},chargeTypeGEM=1,chargeGEM={8,1},max=3,enum=1,tj="jf",value=350,pool={17,18},poolG={31,32}},
                {index=2,chargeTypeCN=1,chargeCN={11,10},chargeTypeGEM=1,chargeGEM={2,9},max=3,enum=1,tj="jf",value=500,pool={19,20,21},poolG={19,20,21}},
                {index=3,chargeTypeCN=1,chargeCN={14,13},chargeTypeGEM=1,chargeGEM={3,7},max=3,enum=1,tj="jf",value=750,pool={22,23,24},poolG={22,23,24}},
                {index=4,chargeTypeCN=1,chargeCN={17,16},chargeTypeGEM=1,chargeGEM={4,3},max=3,enum=1,tj="jf",value=1000,pool={25,26,27},poolG={25,26,27}},
                {index=5,chargeTypeCN=1,chargeCN={21},chargeTypeGEM=1,chargeGEM={6},max=2,enum=0,pool={28,29,30},poolG={28,29,30}},
            },
            [3]={
                {index=1,chargeTypeCN=1,chargeCN={8,7},chargeTypeGEM=1,chargeGEM={8,1},max=3,enum=1,tj="jf",value=350,pool={33,34},poolG={47,48}},
                {index=2,chargeTypeCN=1,chargeCN={11,10},chargeTypeGEM=1,chargeGEM={2,9},max=3,enum=1,tj="jf",value=500,pool={35,36,37},poolG={35,36,37}},
                {index=3,chargeTypeCN=1,chargeCN={14,13},chargeTypeGEM=1,chargeGEM={3,7},max=3,enum=1,tj="jf",value=750,pool={38,39,40},poolG={38,39,40}},
                {index=4,chargeTypeCN=1,chargeCN={17,16},chargeTypeGEM=1,chargeGEM={4,3},max=3,enum=1,tj="jf",value=1000,pool={41,42,43},poolG={41,42,43}},
                {index=5,chargeTypeCN=1,chargeCN={21},chargeTypeGEM=1,chargeGEM={6},max=2,enum=0,pool={44,45,46},poolG={44,45,46}},
            },
        },
        --礼包定制池
        -- num : 可选道具数量
        -- res : 是否可重复选择(0-否，1-是)
        -- prop : 选择内容
        pool1={
            [1]={num=1,res=0,prop={p={{p6666=2,index=1},{p933=20,index=2},{p866=5,index=3}}}},
            [2]={num=1,res=0,prop={f={{e1=5000,index=1},{e3=5000,index=2},{e2=5000,index=3}},p={{p20=8,index=4},{p19=30,index=5}}}},
            [3]={num=1,res=0,prop={p={{p6666=4,index=2},{p6832=5,index=3},{p6834=5,index=4},{p6836=5,index=5},{p6838=5,index=6},{p6841=5,index=7}},uniadj={{p1=6,index=1}}}},
            [4]={num=1,res=0,prop={p={{p5829=10,index=1},{p866=10,index=2},{p6833=5,index=3},{p6835=5,index=4},{p6837=5,index=5},{p6839=5,index=6},{p6840=5,index=7}}}},
            [5]={num=1,res=0,prop={f={{e1=10000,index=3},{e3=10000,index=4},{e2=10000,index=5}},p={{p933=10,index=1},{p601=60,index=2},{p20=18,index=6},{p19=60,index=7}}}},
            [6]={num=1,res=0,prop={p={{p6666=12,index=2},{p6832=15,index=3},{p6834=15,index=4},{p6836=15,index=5},{p6838=15,index=6},{p6841=15,index=7}},uniadj={{p2=10,index=1}}}},
            [7]={num=1,res=0,prop={p={{p5829=30,index=1},{p866=30,index=2},{p6833=15,index=3},{p6835=15,index=4},{p6837=15,index=5},{p6839=15,index=6},{p6840=15,index=7}}}},
            [8]={num=1,res=0,prop={f={{e1=40000,index=3},{e3=40000,index=4},{e2=40000,index=5}},p={{p933=45,index=1},{p601=240,index=2},{p20=70,index=6},{p19=240,index=7}}}},
            [9]={num=1,res=0,prop={p={{p6666=32,index=2},{p6832=40,index=3},{p6834=40,index=4},{p6836=40,index=5},{p6838=40,index=6},{p6841=40,index=7}},uniadj={{p2=30,index=1}}}},
            [10]={num=1,res=0,prop={p={{p5829=90,index=1},{p866=80,index=2},{p6833=40,index=3},{p6835=40,index=4},{p6837=40,index=5},{p6839=40,index=6},{p6840=40,index=7}}}},
            [11]={num=1,res=0,prop={f={{e1=60000,index=3},{e3=60000,index=4},{e2=60000,index=5}},p={{p5652=20,index=1},{p933=65,index=2},{p20=105,index=6},{p19=360,index=7}}}},
            [12]={num=1,res=0,prop={p={{p6666=120,index=2},{p6832=150,index=3},{p6834=150,index=4},{p6836=150,index=5},{p6838=150,index=6},{p6841=150,index=7}},uniadj={{p2=115,index=1}}}},
            [13]={num=1,res=0,prop={p={{p5829=300,index=1},{p866=300,index=2},{p6833=150,index=3},{p6835=150,index=4},{p6837=150,index=5},{p6839=150,index=6},{p6840=150,index=7}}}},
            [14]={num=1,res=0,prop={f={{e1=400000,index=3},{e3=400000,index=4},{e2=400000,index=5}},p={{p5652=120,index=1},{p933=400,index=2},{p20=700,index=6},{p19=2500,index=7}}}},
            [15]={num=1,res=0,prop={p={{p6666=5,index=1},{p933=50,index=2},{p866=12,index=3}}}},
            [16]={num=1,res=0,prop={f={{e1=5000,index=1},{e3=5000,index=2},{e2=5000,index=3}},p={{p20=8,index=4},{p19=30,index=5}}}},
            [17]={num=1,res=0,prop={p={{p6948=1,index=1},{p7380=2,index=2}}}},
            [18]={num=1,res=0,prop={at={{p3=1,index=1},{p2=4,index=2},{p1=40,index=3},{exp=10000,index=4}}}},
            [19]={num=1,res=0,prop={p={{p6949=2,index=1},{p6948=5,index=2},{p7380=10,index=3}}}},
            [20]={num=1,res=0,prop={p={{p5955=10,index=4}},at={{f73=1,index=1},{f72=2,index=2},{a701=5,index=3}}}},
            [21]={num=1,res=0,prop={at={{p3=2,index=1},{p2=8,index=2},{p1=80,index=3},{exp=20000,index=4},{p4=12,index=5}}}},
            [22]={num=1,res=0,prop={p={{p6950=3,index=1},{p6949=5,index=2},{p6948=12,index=3},{p7380=25,index=4}}}},
            [23]={num=1,res=0,prop={p={{p5953=35,index=5}},at={{f74=3,index=1},{f73=5,index=2},{f72=12,index=3},{a701=25,index=4}}}},
            [24]={num=1,res=0,prop={at={{p3=5,index=1},{p2=20,index=2},{p1=200,index=3},{exp=50000,index=4},{p4=30,index=5}}}},
            [25]={num=1,res=0,prop={p={{p6951=5,index=1},{p6950=9,index=2},{p6949=16,index=3},{p6948=36,index=4},{p7380=80,index=5}}}},
            [26]={num=1,res=0,prop={p={{p5861=55,index=6}},at={{f75=4,index=1},{f74=7,index=2},{f73=12,index=3},{f72=28,index=4},{a701=65,index=5}}}},
            [27]={num=1,res=0,prop={at={{p3=8,index=1},{p2=32,index=2},{p1=320,index=3},{exp=80000,index=4},{p4=50,index=5}}}},
            [28]={num=1,res=0,prop={p={{p6951=20,index=1},{p6950=35,index=2},{p6949=65,index=3},{p6948=150,index=4},{p7380=330,index=5}}}},
            [29]={num=1,res=0,prop={p={{p5861=220,index=6}},at={{f75=15,index=1},{f74=26,index=2},{f73=46,index=3},{f72=110,index=4},{a701=260,index=5}}}},
            [30]={num=1,res=0,prop={at={{p3=30,index=1},{p2=120,index=2},{p1=1200,index=3},{exp=300000,index=4},{p4=200,index=5}}}},
            [31]={num=1,res=0,prop={p={{p6948=5,index=1},{p7380=10,index=2}}}},
            [32]={num=1,res=0,prop={at={{p3=1,index=1},{p2=4,index=2},{p1=40,index=3},{exp=10000,index=4}}}},
            [33]={num=1,res=0,prop={p={{p5975=3,index=1},{p5973=12,index=2},{p5956=6,index=3},{p6948=2,index=4},{p7380=5,index=5}}}},
            [34]={num=1,res=0,prop={minister={{p1=5000,index=1},{p2=200,index=2}},at={{p1=20,index=3},{exp=5000,index=4}}}},
            [35]={num=1,res=0,prop={p={{p6949=2,index=3},{p6948=5,index=4},{p7380=10,index=5}},minister={{p4=2,index=1},{p3=6,index=2}}}},
            [36]={num=1,res=0,prop={p={{p5977=3,index=1},{p5975=4,index=2},{p5973=15,index=3}},at={{f73=1,index=4},{f72=3,index=5},{a701=6,index=6}}}},
            [37]={num=1,res=0,prop={p={{p5956=4,index=1}},minister={{p1=10000,index=2},{p2=400,index=3}},at={{p3=1,index=4},{p2=4,index=5},{p1=40,index=6},{exp=10000,index=7}}}},
            [38]={num=1,res=0,prop={p={{p5981=5,index=2},{p5979=8,index=3},{p6950=4,index=4},{p6949=6,index=5},{p6948=15,index=6}},minister={{p4=6,index=1}}}},
            [39]={num=1,res=0,prop={p={{p5977=10,index=2},{p5975=12,index=3}},minister={{p3=10,index=1}},at={{f74=2,index=4},{f73=4,index=5},{f72=8,index=6}}}},
            [40]={num=1,res=0,prop={minister={{p1=40000,index=1},{p2=1600,index=2}},at={{p3=4,index=3},{p2=16,index=4},{p1=160,index=5},{exp=40000,index=6},{p4=25,index=7}}}},
            [41]={num=1,res=0,prop={p={{p5981=16,index=2},{p5979=25,index=3},{p6951=7,index=4},{p6950=12,index=5},{p6949=22,index=6}},minister={{p4=18,index=1}}}},
            [42]={num=1,res=0,prop={p={{p5977=28,index=2},{p5975=35,index=3}},minister={{p3=30,index=1}},at={{f75=3,index=4},{f74=5,index=5},{f73=9,index=6}}}},
            [43]={num=1,res=0,prop={minister={{p1=60000,index=1},{p2=2400,index=2}},at={{p3=6,index=3},{p2=24,index=4},{p1=240,index=5},{exp=60000,index=6},{p4=40,index=7}}}},
            [44]={num=1,res=0,prop={p={{p5981=55,index=2},{p5979=80,index=3},{p6951=22,index=4},{p6950=38,index=5},{p6949=70,index=6}},minister={{p4=60,index=1}}}},
            [45]={num=1,res=0,prop={p={{p5977=95,index=2},{p5975=120,index=3}},minister={{p3=100,index=1}},at={{f75=12,index=4},{f74=20,index=5},{f73=38,index=6}}}},
            [46]={num=1,res=0,prop={minister={{p1=400000,index=1},{p2=16000,index=2}},at={{p3=40,index=3},{p2=160,index=4},{p1=1600,index=5},{exp=400000,index=6},{p4=260,index=7}}}},
            [47]={num=1,res=0,prop={p={{p5975=7,index=1},{p5973=30,index=2},{p5956=15,index=3},{p6948=5,index=4},{p7380=10,index=5}}}},
            [48]={num=1,res=0,prop={minister={{p1=5000,index=1},{p2=200,index=2}},at={{p2=2,index=3},{p1=20,index=4},{exp=5000,index=5}}}},
        },
        --兑换商店商品
        -- id : 
        -- type : 消耗类型（1-历练币，2-金币）
        -- dj : 消耗道具
        -- db : 价格
        -- max : 限购次数
        -- rank : 限购条件（积分排行榜名次在rank以内含rank，若没有排名限制，则填0）
        -- warTech : 解锁兑换需要天梯科技对应科技id（不填表示初始就存在，与天梯科技无关）
        -- r : 奖励
        sp={
            {id=1,type=1,dj="p6663",db=999,max=3,rank=50,r={p={{p6618=1,index=1}}}},
            {id=2,type=1,dj="p6663",db=660,max=5,rank=100,r={p={{p6951=5,index=1}}}},
            {id=3,type=1,dj="p6663",db=660,max=5,rank=100,r={at={{f75=5,index=1}}}},
            {id=4,type=1,dj="p6663",db=380,max=5,rank=100,r={p={{p6950=5,index=1}}}},
            {id=5,type=1,dj="p6663",db=380,max=5,rank=100,r={at={{f74=5,index=1}}}},
            {id=6,type=1,dj="p6663",db=240,max=2,rank=100,r={uniadj={{p2=10,index=1}}}},
            {id=7,type=1,dj="p6663",db=240,max=5,rank=200,r={uniadj={{p1=20,index=1}}}},
            {id=8,type=1,dj="p6663",db=380,max=5,rank=200,r={p={{p6666=20,index=1}}}},
            {id=9,type=1,dj="p6663",db=420,max=5,rank=200,r={p={{p6949=10,index=1}}}},
            {id=10,type=1,dj="p6663",db=420,max=5,rank=200,r={at={{f73=10,index=1}}}},
            {id=11,type=1,dj="p6663",db=160,max=3,rank=200,r={p={{p4900=2,index=1}}}},
            {id=12,type=1,dj="p6663",db=100,max=5,rank=200,r={p={{p933=50,index=1}}}},
            {id=13,type=1,dj="p6663",db=150,max=10,rank=200,warTech="t2002",r={p={{p8010=5,index=1}}}},
            {id=14,type=1,dj="p6663",db=60,max=20,rank=200,warTech="t2002",r={p={{p8011=10,index=1}}}},
            {id=15,type=1,dj="p6663",db=99,max=1,rank=200,r={p={{p7497=1,index=1}}}},
            {id=16,type=1,dj="p6663",db=99,max=1,rank=200,r={p={{p7379=1,index=1}}}},
            {id=17,type=1,dj="p6663",db=180,max=5,rank=0,r={p={{p6948=10,index=1}}}},
            {id=18,type=1,dj="p6663",db=180,max=5,rank=0,r={at={{f72=10,index=1}}}},
            {id=19,type=1,dj="p6663",db=60,max=5,rank=0,r={p={{p6030=10,index=1}}}},
            {id=20,type=1,dj="p6663",db=75,max=5,rank=0,r={at={{a701=10,index=1}}}},
            {id=21,type=1,dj="p6663",db=40,max=5,rank=0,r={p={{p4812=10,index=1}}}},
            {id=22,type=1,dj="p6663",db=40,max=5,rank=0,r={p={{p4811=20,index=1}}}},
            {id=23,type=1,dj="p6663",db=40,max=5,rank=0,r={p={{p4810=40,index=1}}}},
            {id=24,type=1,dj="p6663",db=80,max=10,rank=0,r={p={{p866=10,index=1}}}},
            {id=25,type=1,dj="p6663",db=30,max=10,rank=0,r={p={{p448=10,index=1}}}},
            {id=26,type=1,dj="p6663",db=10,max=999,rank=0,r={f={{e1=3200,index=1}}}},
            {id=27,type=1,dj="p6663",db=10,max=999,rank=0,r={f={{e3=3200,index=1}}}},
            {id=28,type=1,dj="p6663",db=10,max=999,rank=0,r={f={{e2=3200,index=1}}}},
            {id=29,type=1,dj="p6663",db=120,max=999,rank=0,r={p={{p6123=5,index=1}}}},
            {id=30,type=1,dj="p6663",db=30,max=999,rank=0,r={at={{p4=10,index=1}}}},
        },
    },
    [9]={
        --备注
        --主题持续时间，活动开启时开始计算；主题任务持续时间、竞技场主题持续时间、竞技排行榜周期持续时间由该字段控制
        --主题持续时间到期后，活动主题刷新切换至一下主题，由生效系统切换时间字段控制切换至，最后一个主题持续至活动结束；主题刷新后，任务组及进度奖励更换，竞技场生效系统更换，竞技排行榜结算，挑战次数重置
        --积分找回持续时间，改字段只控制允许积分找回的时间段，不涉及奖励找回
        
        --活动类型
        _activeCfg=true,
        
        --活动排序id
        sortId=233,
        
        --活动类型
        type=1,
        
        --活动预告时间
        yg=86400,
        
        --活动开启天数
        kf=8,
        
        --是否可选择主题（1可选，0不可选）
        kx=1,
        
        --玩家参与等级限制
        lv=65,
        
        --积分排行榜积分限制（上榜门槛）
        Jk=1000,
        
        --竞技排行榜积分限制（上榜门槛）
        mk=1000,
        
        --兑换商店开启时间点（从活动开始时计算；商店开启时间点前，玩家仅可预览商店）
        skq=172800,
        
        --兑换商店兑换时间（秒，从兑换商店开启时计算；期间内玩家可自有兑换商品）
        dh=518400,
        
        --初始挑战次数
        tz=10,
        
        --每恢复一次挑战次数所需时间（秒）
        hf=7200,
        
        --购买挑战次数上限
        gm=-1,
        
        --单次购买挑战次数
        atz=5,
        
        --购买挑战次数价格
        mtz={100,300,500,800,1100,1500},
        
        --换一批CD时间（单位：秒）
        hyp=5,
        
        --带兵基数
        dbl=1000,
        
        --兑兵比例（1：x）填入值为x
        exchange=200,
        
        --可上阵最低等级战舰
        troopLevel=5.5,
        
        --单次匹配对手数量
        pp=5,
        
        --初始积分
        initScore=1000,
        
        --奖励预览
        -- zt : 主题
        -- r : 奖励
        yl={
            {zt={1},r={p={{p7668=0,index=1},{p7669=0,index=2},{p419=0,index=3},{p6620=0,index=4},{p5861=0,index=5},{p6663=0,index=6},{p6151=0,index=7}},aum={{p10=0,index=8}}}},
            {zt={2},r={p={{p7671=0,index=1},{p7672=0,index=2},{p419=0,index=3},{p6620=0,index=4},{p5861=0,index=5},{p6663=0,index=6},{p7303=0,index=7},{p7302=0,index=8}}}},
            {zt={3},r={p={{p55=0,index=1},{p6620=0,index=2},{p5861=0,index=3},{p6663=0,index=4},{p6065=0,index=5}}}},
        },
        --本期生效系统（1=海兵方阵，2=异星科技，3=异星武器+宝石，4=异星战略,5=组件，6=战争指挥部,7=超级装备+装备科技，8=指挥官徽章，9=战机系统，10=补给舰系统，11=配件，12=内政官，13=ai部队，14=将领（含副官），15=军装，16=飞艇）
        -- id : 生效系统
        -- r : 选择奖励
        ti={
            {id={15},r={p={{p6666=3,index=1}}}},
            {id={16},r={at={{exp=20000,index=1}}}},
            {id={15,16},r={p={{p20=20,index=1}}}},
        },
        --任务排序（仅前端数据统计使用）
        rwg={
            [1]={"lt1","lt2","lt3","lt4"},
            [2]={"lt1","lt2","lt3","lt4"},
            [3]={"lt1","lt2","lt3","lt4"},
        },
        
        --历练任务（lt1=在本主题下挑战x次；lt2=在本主题下累计胜利x次；lt3=在本主题下连续胜利x次；lt4=在本主题下购买x次任意特惠礼包）
        -- num : 参数1
        -- value2 : 参数2（特殊任务会包含2个参数)
        -- xj : 推荐星级
        -- zt : 主题图（icon1-竞技场任务主题图，icon2-坦克兵种任务主题图，icon3-通用任务主题图，icon4-付费任务主题图）
        -- point : 积分
        -- r : 奖励
        rw={
            [1]={
                lt1={
                    {num=1,xj=1,zt="icon1",point=5,r={p={{p6663=8,index=2}},lldj={{j1=5,index=1}},aum={{p9=40,index=3}}}},
                    {num=3,xj=1,zt="icon1",point=10,r={p={{p6663=8,index=2}},lldj={{j1=10,index=1}},aum={{p9=40,index=3}}}},
                    {num=5,xj=1,zt="icon1",point=15,r={p={{p6663=8,index=2}},lldj={{j1=15,index=1}},aum={{p9=40,index=3}}}},
                    {num=10,xj=2,zt="icon1",point=20,r={p={{p6663=10,index=2}},lldj={{j1=20,index=1}},aum={{p9=60,index=3}}}},
                    {num=15,xj=2,zt="icon1",point=25,r={p={{p6663=15,index=2}},lldj={{j1=25,index=1}},aum={{p9=60,index=3}}}},
                    {num=20,xj=2,zt="icon1",point=30,r={p={{p6663=18,index=2}},lldj={{j1=30,index=1}},aum={{p9=60,index=3}}}},
                    {num=25,xj=3,zt="icon1",point=35,r={p={{p6663=20,index=2}},lldj={{j1=35,index=1}},aum={{p9=100,index=3}}}},
                    {num=30,xj=3,zt="icon1",point=40,r={p={{p6663=20,index=2}},lldj={{j1=40,index=1}},aum={{p9=100,index=3}}}},
                    {num=40,xj=3,zt="icon1",point=45,r={p={{p6663=22,index=2}},lldj={{j1=45,index=1}},aum={{p9=100,index=3}}}},
                    {num=50,xj=3,zt="icon1",point=50,r={p={{p6663=22,index=2}},lldj={{j1=50,index=1}},aum={{p9=100,index=3}}}},
                },
                lt2={
                    {num=1,xj=2,zt="icon2",point=5,r={p={{p6663=8,index=2}},lldj={{j1=5,index=1}},aum={{p9=40,index=3}}}},
                    {num=2,xj=2,zt="icon2",point=10,r={p={{p6663=8,index=2}},lldj={{j1=10,index=1}},aum={{p9=40,index=3}}}},
                    {num=3,xj=2,zt="icon2",point=15,r={p={{p6663=8,index=2}},lldj={{j1=15,index=1}},aum={{p9=40,index=3}}}},
                    {num=5,xj=3,zt="icon2",point=20,r={p={{p6663=10,index=2}},lldj={{j1=20,index=1}},aum={{p9=60,index=3}}}},
                    {num=8,xj=3,zt="icon2",point=25,r={p={{p6663=15,index=2}},lldj={{j1=25,index=1}},aum={{p9=60,index=3}}}},
                    {num=10,xj=3,zt="icon2",point=30,r={p={{p6663=18,index=2}},lldj={{j1=30,index=1}},aum={{p9=60,index=3}}}},
                    {num=15,xj=4,zt="icon2",point=35,r={p={{p6663=20,index=2}},lldj={{j1=35,index=1}},uniformTech={{p2=500,index=3}}}},
                    {num=20,xj=4,zt="icon2",point=40,r={p={{p6663=20,index=2}},lldj={{j1=40,index=1}},uniformTech={{p2=500,index=3}}}},
                    {num=25,xj=4,zt="icon2",point=45,r={p={{p6663=22,index=2}},lldj={{j1=45,index=1}},uniformTech={{p2=500,index=3}}}},
                    {num=30,xj=4,zt="icon2",point=50,r={p={{p6663=22,index=2}},lldj={{j1=50,index=1}},uniformTech={{p2=500,index=3}}}},
                },
                lt3={
                    {num=1,xj=3,zt="icon3",point=20,r={p={{p6663=12,index=2}},lldj={{j1=20,index=1}},uniformTech={{p2=400,index=3}}}},
                    {num=2,xj=3,zt="icon3",point=20,r={p={{p6663=12,index=2}},lldj={{j1=20,index=1}},uniformTech={{p2=400,index=3}}}},
                    {num=3,xj=4,zt="icon3",point=20,r={p={{p6663=12,index=2}},lldj={{j1=20,index=1}},uniformTech={{p2=400,index=3}}}},
                    {num=5,xj=4,zt="icon3",point=40,r={p={{p6663=18,index=2}},lldj={{j1=40,index=1}},uniformTech={{p2=400,index=3}}}},
                    {num=8,xj=5,zt="icon3",point=60,r={p={{p6663=22,index=2}},lldj={{j1=60,index=1}},uniformTech={{p1=50,index=3}}}},
                    {num=10,xj=5,zt="icon3",point=40,r={p={{p6663=30,index=2}},lldj={{j1=40,index=1}},uniformTech={{p1=50,index=3}}}},
                },
                lt4={
                    {num=1,xj=5,zt="icon4",point=100,r={p={{p6663=15,index=2}},lldj={{j1=100,index=1}},uniformTech={{p1=120,index=3}}}},
                    {num=2,xj=5,zt="icon4",point=100,r={p={{p6663=15,index=2}},lldj={{j1=100,index=1}},uniformTech={{p1=120,index=3}}}},
                    {num=3,xj=5,zt="icon4",point=100,r={p={{p6663=15,index=2}},lldj={{j1=100,index=1}},uniformTech={{p1=120,index=3}}}},
                    {num=4,xj=5,zt="icon4",point=100,r={p={{p6663=15,index=2}},lldj={{j1=100,index=1}},uniformTech={{p1=120,index=3}}}},
                    {num=6,xj=5,zt="icon4",point=100,r={p={{p6663=30,index=2}},lldj={{j1=100,index=1}},uniformTech={{p1=360,index=3}}}},
                    {num=8,xj=5,zt="icon4",point=100,r={p={{p6663=30,index=2}},lldj={{j1=100,index=1}},uniformTech={{p1=360,index=3}}}},
                    {num=10,xj=5,zt="icon4",point=100,r={p={{p6663=30,index=2}},lldj={{j1=100,index=1}},uniformTech={{p1=360,index=3}}}},
                },
            },
            [2]={
                lt1={
                    {num=1,xj=1,zt="icon1",point=5,r={p={{p6663=8,index=2},{p6434=20,index=3}},lldj={{j1=5,index=1}}}},
                    {num=3,xj=1,zt="icon1",point=10,r={p={{p6663=8,index=2},{p6434=20,index=3}},lldj={{j1=10,index=1}}}},
                    {num=5,xj=1,zt="icon1",point=15,r={p={{p6663=8,index=2},{p6434=20,index=3}},lldj={{j1=15,index=1}}}},
                    {num=10,xj=2,zt="icon1",point=20,r={p={{p6663=10,index=2},{p6434=30,index=3}},lldj={{j1=20,index=1}}}},
                    {num=15,xj=2,zt="icon1",point=25,r={p={{p6663=15,index=2},{p6434=30,index=3}},lldj={{j1=25,index=1}}}},
                    {num=20,xj=2,zt="icon1",point=30,r={p={{p6663=18,index=2},{p6434=30,index=3}},lldj={{j1=30,index=1}}}},
                    {num=25,xj=3,zt="icon1",point=35,r={p={{p6663=20,index=2},{p6434=50,index=3}},lldj={{j1=35,index=1}}}},
                    {num=30,xj=3,zt="icon1",point=40,r={p={{p6663=20,index=2},{p6434=50,index=3}},lldj={{j1=40,index=1}}}},
                    {num=40,xj=3,zt="icon1",point=45,r={p={{p6663=22,index=2},{p6434=50,index=3}},lldj={{j1=45,index=1}}}},
                    {num=50,xj=3,zt="icon1",point=50,r={p={{p6663=22,index=2},{p6434=50,index=3}},lldj={{j1=50,index=1}}}},
                },
                lt2={
                    {num=1,xj=2,zt="icon2",point=5,r={p={{p6663=8,index=2},{p7212=5,index=3}},lldj={{j1=5,index=1}}}},
                    {num=2,xj=2,zt="icon2",point=10,r={p={{p6663=8,index=2},{p7212=5,index=3}},lldj={{j1=10,index=1}}}},
                    {num=3,xj=2,zt="icon2",point=15,r={p={{p6663=8,index=2},{p7212=5,index=3}},lldj={{j1=15,index=1}}}},
                    {num=5,xj=3,zt="icon2",point=20,r={p={{p6663=10,index=2},{p7212=6,index=3}},lldj={{j1=20,index=1}}}},
                    {num=8,xj=3,zt="icon2",point=25,r={p={{p6663=15,index=2},{p7212=6,index=3}},lldj={{j1=25,index=1}}}},
                    {num=10,xj=3,zt="icon2",point=30,r={p={{p6663=18,index=2},{p7212=6,index=3}},lldj={{j1=30,index=1}}}},
                    {num=15,xj=4,zt="icon2",point=35,r={p={{p6663=20,index=2},{p7212=8,index=3}},lldj={{j1=35,index=1}}}},
                    {num=20,xj=4,zt="icon2",point=40,r={p={{p6663=20,index=2},{p7212=8,index=3}},lldj={{j1=40,index=1}}}},
                    {num=25,xj=4,zt="icon2",point=45,r={p={{p6663=22,index=2},{p7212=8,index=3}},lldj={{j1=45,index=1}}}},
                    {num=30,xj=4,zt="icon2",point=50,r={p={{p6663=22,index=2},{p7212=8,index=3}},lldj={{j1=50,index=1}}}},
                },
                lt3={
                    {num=1,xj=3,zt="icon3",point=20,r={p={{p6663=12,index=2},{p7169=5,index=3}},lldj={{j1=20,index=1}}}},
                    {num=2,xj=3,zt="icon3",point=20,r={p={{p6663=12,index=2},{p7169=5,index=3}},lldj={{j1=20,index=1}}}},
                    {num=3,xj=4,zt="icon3",point=20,r={p={{p6663=12,index=2},{p7169=5,index=3}},lldj={{j1=20,index=1}}}},
                    {num=5,xj=4,zt="icon3",point=40,r={p={{p6663=18,index=2},{p7169=5,index=3}},lldj={{j1=40,index=1}}}},
                    {num=8,xj=5,zt="icon3",point=60,r={p={{p6663=22,index=2},{p7169=6,index=3}},lldj={{j1=60,index=1}}}},
                    {num=10,xj=5,zt="icon3",point=40,r={p={{p6663=30,index=2},{p7169=6,index=3}},lldj={{j1=40,index=1}}}},
                },
                lt4={
                    {num=1,xj=5,zt="icon4",point=100,r={p={{p6663=15,index=2},{p7167=1,index=3}},lldj={{j1=100,index=1}}}},
                    {num=2,xj=5,zt="icon4",point=100,r={p={{p6663=15,index=2},{p7167=1,index=3}},lldj={{j1=100,index=1}}}},
                    {num=3,xj=5,zt="icon4",point=100,r={p={{p6663=15,index=2},{p7167=1,index=3}},lldj={{j1=100,index=1}}}},
                    {num=4,xj=5,zt="icon4",point=100,r={p={{p6663=15,index=2},{p7167=1,index=3}},lldj={{j1=100,index=1}}}},
                    {num=6,xj=5,zt="icon4",point=100,r={p={{p6663=30,index=2},{p7167=2,index=3}},lldj={{j1=100,index=1}}}},
                    {num=8,xj=5,zt="icon4",point=100,r={p={{p6663=30,index=2},{p7167=2,index=3}},lldj={{j1=100,index=1}}}},
                    {num=10,xj=5,zt="icon4",point=100,r={p={{p6663=30,index=2},{p7167=2,index=3}},lldj={{j1=100,index=1}}}},
                },
            },
            [3]={
                lt1={
                    {num=1,xj=1,zt="icon1",point=5,r={p={{p6663=8,index=2},{p5935=1,index=3}},lldj={{j1=5,index=1}}}},
                    {num=3,xj=1,zt="icon1",point=10,r={p={{p6663=8,index=2},{p5935=1,index=3}},lldj={{j1=10,index=1}}}},
                    {num=5,xj=1,zt="icon1",point=15,r={p={{p6663=8,index=2},{p5935=1,index=3}},lldj={{j1=15,index=1}}}},
                    {num=10,xj=2,zt="icon1",point=20,r={p={{p6663=10,index=2},{p5935=1,index=3},{p6065=2,index=4}},lldj={{j1=20,index=1}}}},
                    {num=15,xj=2,zt="icon1",point=25,r={p={{p6663=15,index=2},{p5935=1,index=3},{p6065=2,index=4}},lldj={{j1=25,index=1}}}},
                    {num=20,xj=2,zt="icon1",point=30,r={p={{p6663=18,index=2},{p5935=1,index=3},{p6065=2,index=4}},lldj={{j1=30,index=1}}}},
                    {num=25,xj=3,zt="icon1",point=35,r={p={{p6663=20,index=2},{p5954=1,index=3},{p6065=3,index=4}},lldj={{j1=35,index=1}}}},
                    {num=30,xj=3,zt="icon1",point=40,r={p={{p6663=20,index=2},{p5954=1,index=3},{p6065=4,index=4}},lldj={{j1=40,index=1}}}},
                    {num=40,xj=3,zt="icon1",point=45,r={p={{p6663=22,index=2},{p5954=1,index=3},{p6065=5,index=4}},lldj={{j1=45,index=1}}}},
                    {num=50,xj=3,zt="icon1",point=50,r={p={{p6663=22,index=2},{p5954=1,index=3},{p6065=5,index=4}},lldj={{j1=50,index=1}}}},
                },
                lt2={
                    {num=1,xj=2,zt="icon2",point=5,r={p={{p6663=8,index=2},{p5935=1,index=3}},lldj={{j1=5,index=1}}}},
                    {num=2,xj=2,zt="icon2",point=10,r={p={{p6663=8,index=2},{p5935=1,index=3}},lldj={{j1=10,index=1}}}},
                    {num=3,xj=2,zt="icon2",point=15,r={p={{p6663=8,index=2},{p5935=1,index=3}},lldj={{j1=15,index=1}}}},
                    {num=5,xj=3,zt="icon2",point=20,r={p={{p6663=10,index=2},{p5935=1,index=3},{p6065=2,index=4}},lldj={{j1=20,index=1}}}},
                    {num=8,xj=3,zt="icon2",point=25,r={p={{p6663=15,index=2},{p5935=1,index=3},{p6065=2,index=4}},lldj={{j1=25,index=1}}}},
                    {num=10,xj=3,zt="icon2",point=30,r={p={{p6663=18,index=2},{p5935=1,index=3},{p6065=2,index=4}},lldj={{j1=30,index=1}}}},
                    {num=15,xj=4,zt="icon2",point=35,r={p={{p6663=20,index=2},{p5954=1,index=3},{p6065=3,index=4}},lldj={{j1=35,index=1}}}},
                    {num=20,xj=4,zt="icon2",point=40,r={p={{p6663=20,index=2},{p5954=1,index=3},{p6065=4,index=4}},lldj={{j1=40,index=1}}}},
                    {num=25,xj=4,zt="icon2",point=45,r={p={{p6663=22,index=2},{p5954=1,index=3},{p6065=5,index=4}},lldj={{j1=45,index=1}}}},
                    {num=30,xj=4,zt="icon2",point=50,r={p={{p6663=22,index=2},{p5954=1,index=3},{p6065=5,index=4}},lldj={{j1=50,index=1}}}},
                },
                lt3={
                    {num=1,xj=3,zt="icon3",point=20,r={p={{p6663=12,index=2},{p5935=1,index=3},{p6065=2,index=4}},lldj={{j1=20,index=1}}}},
                    {num=2,xj=3,zt="icon3",point=20,r={p={{p6663=12,index=2},{p5935=1,index=3},{p6065=3,index=4}},lldj={{j1=20,index=1}}}},
                    {num=3,xj=4,zt="icon3",point=20,r={p={{p6663=12,index=2},{p5935=1,index=3},{p6065=4,index=4}},lldj={{j1=20,index=1}}}},
                    {num=5,xj=4,zt="icon3",point=40,r={p={{p6663=18,index=2},{p5954=1,index=3},{p6065=5,index=4}},lldj={{j1=40,index=1}}}},
                    {num=8,xj=5,zt="icon3",point=60,r={p={{p6663=22,index=2},{p5954=1,index=3},{p6065=5,index=4}},lldj={{j1=60,index=1}}}},
                    {num=10,xj=5,zt="icon3",point=40,r={p={{p6663=30,index=2},{p5954=2,index=3},{p6065=5,index=4}},lldj={{j1=40,index=1}}}},
                },
                lt4={
                    {num=1,xj=5,zt="icon4",point=100,r={p={{p6663=15,index=2},{p5955=5,index=3}},lldj={{j1=100,index=1}}}},
                    {num=2,xj=5,zt="icon4",point=100,r={p={{p6663=15,index=2},{p5953=5,index=3}},lldj={{j1=100,index=1}}}},
                    {num=3,xj=5,zt="icon4",point=100,r={p={{p6663=15,index=2},{p5953=5,index=3}},lldj={{j1=100,index=1}}}},
                    {num=4,xj=5,zt="icon4",point=100,r={p={{p6663=15,index=2},{p5953=5,index=3}},lldj={{j1=100,index=1}}}},
                    {num=6,xj=5,zt="icon4",point=100,r={p={{p6663=30,index=2},{p5861=10,index=3}},lldj={{j1=100,index=1}}}},
                    {num=8,xj=5,zt="icon4",point=100,r={p={{p6663=30,index=2},{p5861=10,index=3}},lldj={{j1=100,index=1}}}},
                    {num=10,xj=5,zt="icon4",point=100,r={p={{p6663=30,index=2},{p5861=10,index=3}},lldj={{j1=100,index=1}}}},
                },
            },
        },
        --进度奖励
        -- mb : 目标积分
        -- id : buff
        -- value : 加成值（百分比）
        -- zs : 是否展示首个道具
        -- r : 奖励
        jd={
            [1]={
                {mb=100,id="dmg",value=0.05,zs=0,r={p={{p6663=30,index=1}},aum={{p10=200,index=2}},uniformTech={{p2=2000,index=3}},lldj={{b1=1,index=4}}}},
                {mb=200,id="dmg",value=0.06,zs=0,r={p={{p6663=40,index=1},{p8011=5,index=2}},aum={{p10=200,index=3}},uniformTech={{p2=2000,index=4}},lldj={{b2=1,index=5}}}},
                {mb=350,id="dmg",value=0.07,zs=1,r={p={{p6663=55,index=2},{p8011=5,index=3}},lldj={{p1=1,index=1},{b3=1,index=6}},aum={{p10=300,index=4}},uniformTech={{p2=3000,index=5}}}},
                {mb=500,id="dmg",value=0.08,zs=1,r={p={{p6663=70,index=2},{p8011=10,index=3}},lldj={{p2=1,index=1},{b4=1,index=6}},aum={{p11=3,index=4},{p10=400,index=5}}}},
                {mb=750,id="dmg",value=0.09,zs=1,r={p={{p6663=100,index=2},{p8011=10,index=3}},lldj={{p3=1,index=1},{b5=1,index=6}},aum={{p11=5,index=4},{p10=650,index=5}}}},
                {mb=1000,id="dmg",value=0.1,zs=1,r={p={{p7669=1,index=1},{p6663=120,index=3},{p8011=20,index=4},{p6151=1,index=5}},lldj={{p4=1,index=2},{b6=1,index=7}},aum={{p11=6,index=6}}}},
            },
            [2]={
                {mb=100,id="dmg_reduce",value=0.05,zs=0,r={p={{p6663=30,index=1},{p7167=1,index=2},{p6437=250,index=3}},lldj={{b7=1,index=4}}}},
                {mb=200,id="dmg_reduce",value=0.06,zs=0,r={p={{p6663=40,index=1},{p8011=5,index=2},{p7167=1,index=3},{p6437=250,index=4}},lldj={{b8=1,index=5}}}},
                {mb=350,id="dmg_reduce",value=0.07,zs=1,r={p={{p6663=55,index=2},{p8011=5,index=3},{p7167=2,index=4},{p6437=300,index=5}},lldj={{p1=1,index=1},{b9=1,index=6}}}},
                {mb=500,id="dmg_reduce",value=0.08,zs=1,r={p={{p6663=70,index=2},{p8011=10,index=3},{p7167=3,index=4},{p7302=40,index=5}},lldj={{p2=1,index=1},{b10=1,index=6}}}},
                {mb=750,id="dmg_reduce",value=0.09,zs=1,r={p={{p6663=100,index=2},{p8011=10,index=3},{p7303=3,index=4},{p7302=60,index=5}},lldj={{p3=1,index=1},{b11=1,index=6}}}},
                {mb=1000,id="dmg_reduce",value=0.1,zs=1,r={p={{p7672=1,index=1},{p6663=120,index=3},{p8011=20,index=4},{p7303=3,index=5},{p7302=60,index=6}},lldj={{p4=1,index=2},{b12=1,index=7}}}},
            },
            [3]={
                {mb=100,zs=0,r={p={{p6663=30,index=1},{p6066=50,index=2},{p6331=5,index=3}}}},
                {mb=200,zs=0,r={p={{p6663=40,index=1},{p5955=10,index=2},{p8011=10,index=3},{p6066=60,index=4},{p6331=5,index=5}}}},
                {mb=350,zs=1,r={p={{p6663=55,index=2},{p5953=10,index=3},{p8011=10,index=4},{p6066=70,index=5},{p6333=10,index=6}},lldj={{p1=1,index=1}}}},
                {mb=500,zs=1,r={p={{p6663=70,index=2},{p5861=15,index=3},{p8011=20,index=4},{p6066=80,index=5},{p6333=10,index=6}},lldj={{p2=1,index=1}}}},
                {mb=750,zs=1,r={p={{p6663=100,index=2},{p5861=20,index=3},{p8011=20,index=4},{p6066=90,index=5},{p6333=15,index=6}},lldj={{p3=1,index=1}}}},
                {mb=1000,zs=1,r={p={{p6663=120,index=2},{p5861=25,index=3},{p8011=40,index=4},{p6066=100,index=5},{p6333=20,index=6}},lldj={{p4=1,index=1}}}},
            },
        },
        --前端buff参数展示输出
        itemValueTb={
            b100={0,0},
            b200={0,0},
            b1={1,0.05},
            b2={2,0.06},
            b3={3,0.07},
            b4={4,0.08},
            b5={5,0.09},
            b6={6,0.1},
            b7={1,0.05},
            b8={2,0.06},
            b9={3,0.07},
            b10={4,0.08},
            b11={5,0.09},
            b12={6,0.1},
            p1={cn={8,7},gem={8,1}},
            p2={cn={11,10},gem={2,9}},
            p3={cn={14,13},gem={3,7}},
            p4={cn={17,16},gem={4,3}},
        },
        
        --竞技场排行榜奖励(51及51名后的玩家均为统一档奖励）
        -- mc : 名次
        -- r : 奖励
        pre={
            [1]={
                {mc={1,1},r={p={{p6663=1400,index=1},{p7668=1,index=2},{p419=5,index=3},{p6620=5,index=4},{p6151=3,index=5}},aum={{p10=3000,index=6}}}},
                {mc={2,3},r={p={{p6663=1200,index=1},{p7668=1,index=2},{p419=3,index=3},{p6620=3,index=4},{p6151=2,index=5}},aum={{p10=2500,index=6}}}},
                {mc={4,5},r={p={{p6663=1170,index=1},{p7668=1,index=2},{p419=2,index=3},{p6620=1,index=4},{p6151=2,index=5}},aum={{p10=2000,index=6}}}},
                {mc={6,10},r={p={{p6663=980,index=1},{p419=1,index=2},{p6151=1,index=3}},aum={{p10=1500,index=4}}}},
                {mc={11,20},r={p={{p6663=700,index=1},{p6480=1,index=2}},aum={{p10=1500,index=3}}}},
                {mc={21,30},r={p={{p6663=560,index=1},{p418=3,index=2}},aum={{p10=1200,index=3}}}},
                {mc={31,50},r={p={{p6663=420,index=1},{p418=1,index=2}},aum={{p10=1000,index=3}}}},
                {mc={51,100},r={p={{p6663=336,index=1}},aum={{p10=800,index=2}}}},
                {mc={101,200},r={p={{p6663=280,index=1}},aum={{p10=600,index=2}}}},
                {mc={201,999999},r={p={{p6663=140,index=1}},aum={{p10=300,index=2}}}},
            },
            [2]={
                {mc={1,1},r={p={{p6663=1400,index=1},{p7671=1,index=2},{p419=5,index=3},{p6620=5,index=4},{p7301=10,index=5},{p6437=2000,index=6}}}},
                {mc={2,3},r={p={{p6663=1200,index=1},{p7671=1,index=2},{p419=3,index=3},{p6620=3,index=4},{p7301=8,index=5},{p6437=1800,index=6}}}},
                {mc={4,5},r={p={{p6663=1170,index=1},{p7671=1,index=2},{p419=2,index=3},{p6620=1,index=4},{p7301=6,index=5},{p6437=1500,index=6}}}},
                {mc={6,10},r={p={{p6663=980,index=1},{p419=1,index=2},{p7301=5,index=3},{p6437=1200,index=4}}}},
                {mc={11,20},r={p={{p6663=700,index=1},{p6480=1,index=2},{p7301=3,index=3},{p6437=1000,index=4}}}},
                {mc={21,30},r={p={{p6663=560,index=1},{p418=3,index=2},{p7301=2,index=3},{p6437=800,index=4}}}},
                {mc={31,50},r={p={{p6663=420,index=1},{p418=1,index=2},{p7301=1,index=3},{p6437=700,index=4}}}},
                {mc={51,100},r={p={{p6663=336,index=1},{p6437=700,index=2}}}},
                {mc={101,200},r={p={{p6663=280,index=1},{p6437=600,index=2}}}},
                {mc={201,999999},r={p={{p6663=140,index=1},{p6437=300,index=2}}}},
            },
            [3]={
                {mc={1,1},r={p={{p6663=1400,index=1},{p6620=5,index=2},{p8010=100,index=3},{p7301=5,index=4}},aum={{p11=30,index=5},{p9=3000,index=6}}}},
                {mc={2,3},r={p={{p6663=1200,index=1},{p6620=3,index=2},{p8010=80,index=3},{p7301=4,index=4}},aum={{p11=25,index=5},{p9=2500,index=6}}}},
                {mc={4,5},r={p={{p6663=1170,index=1},{p6620=1,index=2},{p8010=60,index=3},{p7301=3,index=4}},aum={{p11=20,index=5},{p9=2000,index=6}}}},
                {mc={6,10},r={p={{p6663=980,index=1},{p8010=40,index=2},{p7301=2,index=3}},aum={{p11=10,index=4},{p9=2000,index=5}}}},
                {mc={11,20},r={p={{p6663=700,index=1},{p8010=30,index=2},{p7301=1,index=3}},aum={{p11=8,index=4},{p9=1500,index=5}}}},
                {mc={21,50},r={p={{p6663=560,index=1},{p8010=20,index=2},{p7301=1,index=3}},aum={{p11=5,index=4},{p9=1000,index=5}}}},
                {mc={51,100},r={p={{p6663=420,index=1},{p8010=10,index=2},{p7301=1,index=3}},aum={{p9=1000,index=4}}}},
                {mc={101,200},r={p={{p6663=336,index=1},{p7301=1,index=2}},aum={{p9=500,index=3}}}},
                {mc={201,500},r={p={{p6663=280,index=1},{p7301=1,index=2}},aum={{p9=300,index=3}}}},
                {mc={501,999999},r={p={{p6663=140,index=1},{p7301=1,index=2}},aum={{p9=200,index=3}}}},
            },
        },
        --礼包(jf-任务积分到达num分,前端显示折扣数为后RMB/折扣前RMB）
        -- index : 
        -- chargeTypeCN : 国内购买方式（1=直购，2=消耗钻石）
        -- chargeCN : 国内档位
        -- chargeTypeGEM : 德国购买方式（1=直购，2=消耗钻石）
        -- chargeGEM : 德国档位
        -- max : 限购次数
        -- enum : 拥有折扣次数（0-不展示，1-展示；6号宝箱固定展示宝箱内首个道具）
        -- tj : 任务参数（折扣卷获取条件）
        -- value : 任务参数
        -- pool : 定制池
        -- poolG : 定制池（德国）
        th={
            [1]={
                {index=1,chargeTypeCN=1,chargeCN={8,7},chargeTypeGEM=1,chargeGEM={8,1},max=3,enum=1,tj="jf",value=350,pool={1,2},poolG={15,16}},
                {index=2,chargeTypeCN=1,chargeCN={11,10},chargeTypeGEM=1,chargeGEM={2,9},max=3,enum=1,tj="jf",value=500,pool={3,4,5},poolG={3,4,5}},
                {index=3,chargeTypeCN=1,chargeCN={14,13},chargeTypeGEM=1,chargeGEM={3,7},max=3,enum=1,tj="jf",value=750,pool={6,7,8},poolG={6,7,8}},
                {index=4,chargeTypeCN=1,chargeCN={17,16},chargeTypeGEM=1,chargeGEM={4,3},max=3,enum=1,tj="jf",value=1000,pool={9,10,11},poolG={9,10,11}},
                {index=5,chargeTypeCN=1,chargeCN={21},chargeTypeGEM=1,chargeGEM={6},max=2,enum=0,pool={12,13,14},poolG={12,13,14}},
            },
            [2]={
                {index=1,chargeTypeCN=1,chargeCN={8,7},chargeTypeGEM=1,chargeGEM={8,1},max=3,enum=1,tj="jf",value=350,pool={17,18},poolG={31,32}},
                {index=2,chargeTypeCN=1,chargeCN={11,10},chargeTypeGEM=1,chargeGEM={2,9},max=3,enum=1,tj="jf",value=500,pool={19,20,21},poolG={19,20,21}},
                {index=3,chargeTypeCN=1,chargeCN={14,13},chargeTypeGEM=1,chargeGEM={3,7},max=3,enum=1,tj="jf",value=750,pool={22,23,24},poolG={22,23,24}},
                {index=4,chargeTypeCN=1,chargeCN={17,16},chargeTypeGEM=1,chargeGEM={4,3},max=3,enum=1,tj="jf",value=1000,pool={25,26,27},poolG={25,26,27}},
                {index=5,chargeTypeCN=1,chargeCN={21},chargeTypeGEM=1,chargeGEM={6},max=2,enum=0,pool={28,29,30},poolG={28,29,30}},
            },
            [3]={
                {index=1,chargeTypeCN=1,chargeCN={8,7},chargeTypeGEM=1,chargeGEM={8,1},max=3,enum=1,tj="jf",value=350,pool={33,34},poolG={47,48}},
                {index=2,chargeTypeCN=1,chargeCN={11,10},chargeTypeGEM=1,chargeGEM={2,9},max=3,enum=1,tj="jf",value=500,pool={35,36,37},poolG={35,36,37}},
                {index=3,chargeTypeCN=1,chargeCN={14,13},chargeTypeGEM=1,chargeGEM={3,7},max=3,enum=1,tj="jf",value=750,pool={38,39,40},poolG={38,39,40}},
                {index=4,chargeTypeCN=1,chargeCN={17,16},chargeTypeGEM=1,chargeGEM={4,3},max=3,enum=1,tj="jf",value=1000,pool={41,42,43},poolG={41,42,43}},
                {index=5,chargeTypeCN=1,chargeCN={21},chargeTypeGEM=1,chargeGEM={6},max=2,enum=0,pool={44,45,46},poolG={44,45,46}},
            },
        },
        --礼包定制池
        -- num : 可选道具数量
        -- res : 是否可重复选择(0-否，1-是)
        -- prop : 选择内容
        pool1={
            [1]={num=1,res=0,prop={aum={{p8=1,index=1}},uniformTech={{p1=200,index=2}}}},
            [2]={num=1,res=0,prop={uniformTech={{p2=500,index=1}},aum={{p9=120,index=2}}}},
            [3]={num=1,res=0,prop={aum={{p8=2,index=1},{p11=5,index=2}}}},
            [4]={num=1,res=0,prop={uniformTech={{p1=300,index=1}},aum={{p10=300,index=2}}}},
            [5]={num=1,res=0,prop={uniformTech={{p2=1000,index=1}},aum={{p9=250,index=2}}}},
            [6]={num=1,res=0,prop={p={{p6151=2,index=1}},aum={{p8=5,index=2},{p11=10,index=3}}}},
            [7]={num=1,res=0,prop={uniformTech={{p1=1200,index=1}},aum={{p10=1200,index=2}}}},
            [8]={num=1,res=0,prop={uniformTech={{p2=4000,index=1}},aum={{p9=1000,index=2}}}},
            [9]={num=1,res=0,prop={p={{p6621=1,index=1},{p6622=1,index=2},{p6151=5,index=3}},aum={{p11=30,index=4}}}},
            [10]={num=1,res=0,prop={p={{p6625=3,index=1}},uniformTech={{p1=3000,index=2}},aum={{p10=3000,index=3}}}},
            [11]={num=1,res=0,prop={aum={{p8=3,index=1},{p9=1600,index=3}},uniformTech={{p2=6400,index=2}}}},
            [12]={num=1,res=0,prop={p={{p6623=1,index=1},{p6624=1,index=2},{p6151=15,index=3}},aum={{p11=100,index=4}}}},
            [13]={num=1,res=0,prop={p={{p6625=9,index=1}},uniformTech={{p1=9000,index=2}},aum={{p10=9000,index=3}}}},
            [14]={num=1,res=0,prop={aum={{p8=15,index=1},{p9=10000,index=3}},uniformTech={{p2=40000,index=2}}}},
            [15]={num=1,res=0,prop={aum={{p8=2,index=1}},uniformTech={{p1=500,index=2}}}},
            [16]={num=1,res=0,prop={uniformTech={{p2=1000,index=1}},aum={{p9=250,index=2}}}},
            [17]={num=1,res=0,prop={p={{p7302=10,index=3}},airs={{p14=10,index=1},{p15=10,index=2}}}},
            [18]={num=1,res=0,prop={airs={{p2=180,index=1},{p3=90,index=2},{p4=36,index=3},{p5=18,index=4}}}},
            [19]={num=1,res=0,prop={p={{p7301=2,index=1}},airs={{sf7=2,index=2},{sf6=2,index=3}}}},
            [20]={num=1,res=0,prop={p={{p7302=20,index=2}},airs={{sf1=3,index=1}}}},
            [21]={num=1,res=0,prop={airs={{p2=400,index=1},{p3=200,index=2},{p4=80,index=3},{p5=40,index=4}}}},
            [22]={num=1,res=0,prop={p={{p7301=4,index=1}},airs={{sf7=5,index=2},{sf6=5,index=3}}}},
            [23]={num=1,res=0,prop={p={{p7302=100,index=6}},airs={{sf1=12,index=1},{sf2=8,index=2},{sf3=8,index=3},{sf4=8,index=4},{sf5=8,index=5}}}},
            [24]={num=1,res=0,prop={airs={{p2=1000,index=1},{p3=500,index=2},{p4=200,index=3},{p5=100,index=4}}}},
            [25]={num=1,res=0,prop={p={{p7301=12,index=3}},airs={{f10=12,index=1},{f9=12,index=2},{sf9=15,index=4},{sf8=15,index=5},{sf7=15,index=6},{sf6=15,index=7}}}},
            [26]={num=1,res=0,prop={airs={{p14=250,index=1},{p15=250,index=2},{sf1=30,index=3},{sf2=20,index=4},{sf3=20,index=5},{sf4=20,index=6},{sf5=20,index=7}}}},
            [27]={num=1,res=0,prop={p={{p7302=80,index=1}},airs={{p2=1600,index=2},{p3=800,index=3},{p4=320,index=4},{p5=160,index=5}}}},
            [28]={num=1,res=0,prop={p={{p7301=50,index=3}},airs={{f10=50,index=1},{f9=50,index=2},{sf9=60,index=4},{sf8=60,index=5},{sf7=60,index=6},{sf6=60,index=7}}}},
            [29]={num=1,res=0,prop={airs={{p14=800,index=1},{p15=800,index=2},{sf1=100,index=3},{sf2=60,index=4},{sf3=60,index=5},{sf4=60,index=6},{sf5=60,index=7}}}},
            [30]={num=1,res=0,prop={p={{p7302=300,index=1}},airs={{p2=6000,index=2},{p3=3000,index=3},{p4=1200,index=4},{p5=600,index=5}}}},
            [31]={num=1,res=0,prop={p={{p7302=35,index=3}},airs={{p14=35,index=1},{p15=35,index=2}}}},
            [32]={num=1,res=0,prop={airs={{p2=500,index=1},{p3=250,index=2},{p4=100,index=3},{p5=50,index=4}}}},
            [33]={num=1,res=0,prop={aum={{p8=1,index=1},{p8=1,index=3}},uniformTech={{p1=200,index=2},{p1=200,index=4}}}},
            [34]={num=1,res=0,prop={uniformTech={{p2=500,index=1},{p2=500,index=3}},aum={{p9=120,index=2},{p9=120,index=4}}}},
            [35]={num=1,res=0,prop={p={{p7301=2,index=1}},airs={{sf7=2,index=2},{sf6=2,index=3}},aum={{p8=2,index=4},{p11=5,index=5}}}},
            [36]={num=1,res=0,prop={p={{p7302=20,index=2}},airs={{sf1=3,index=1}},uniformTech={{p1=200,index=3}},aum={{p10=200,index=4}}}},
            [37]={num=1,res=0,prop={airs={{p2=400,index=1},{p3=200,index=2},{p4=80,index=3},{p5=40,index=4}},uniformTech={{p2=2000,index=5}},aum={{p9=500,index=6}}}},
            [38]={num=1,res=0,prop={p={{p7301=5,index=1},{p6151=2,index=4}},airs={{sf7=6,index=2},{sf6=6,index=3}},aum={{p8=6,index=5},{p11=15,index=6}}}},
            [39]={num=1,res=0,prop={p={{p7302=80,index=2}},airs={{sf1=10,index=1}},uniformTech={{p1=800,index=3}},aum={{p10=800,index=4}}}},
            [40]={num=1,res=0,prop={airs={{p2=1000,index=1},{p3=500,index=2},{p4=200,index=3},{p5=100,index=4}},uniformTech={{p2=5000,index=5}},aum={{p9=1250,index=6}}}},
            [41]={num=1,res=0,prop={p={{p7301=12,index=3},{p6151=5,index=4}},airs={{f10=12,index=1},{f9=12,index=2}},aum={{p11=30,index=5}}}},
            [42]={num=1,res=0,prop={p={{p7302=300,index=3},{p6625=3,index=4}},airs={{p14=300,index=1},{p15=300,index=2}},uniformTech={{p1=3000,index=5}},aum={{p10=3000,index=6}}}},
            [43]={num=1,res=0,prop={airs={{p2=1200,index=1},{p3=600,index=2},{p4=240,index=3},{p5=120,index=4}},aum={{p8=2,index=5},{p9=1500,index=7}},uniformTech={{p2=6000,index=6}}}},
            [44]={num=1,res=0,prop={p={{p7301=50,index=3},{p6151=15,index=4}},airs={{f10=50,index=1},{f9=50,index=2}},aum={{p11=150,index=5}}}},
            [45]={num=1,res=0,prop={p={{p7302=800,index=3},{p6625=8,index=4}},airs={{p14=800,index=1},{p15=800,index=2}},uniformTech={{p1=8000,index=5}},aum={{p10=8000,index=6}}}},
            [46]={num=1,res=0,prop={airs={{p2=4000,index=1},{p3=2000,index=2},{p4=1600,index=3},{p5=800,index=4}},aum={{p8=15,index=5},{p9=10000,index=7}},uniformTech={{p2=40000,index=6}}}},
            [47]={num=1,res=0,prop={p={{p7302=50,index=3}},airs={{p14=50,index=1},{p15=50,index=2}},aum={{p8=2,index=4}},uniformTech={{p1=500,index=5}}}},
            [48]={num=1,res=0,prop={airs={{p2=200,index=1},{p3=100,index=2},{p4=40,index=3},{p5=20,index=4}},uniformTech={{p2=1000,index=5}},aum={{p9=250,index=6}}}},
        },
        --兑换商店商品
        -- id : 
        -- type : 消耗类型（1-历练币，2-金币）
        -- dj : 消耗道具
        -- db : 价格
        -- max : 限购次数
        -- rank : 限购条件（积分排行榜名次在rank以内含rank，若没有排名限制，则填0）
        -- warTech : 解锁兑换需要天梯科技对应科技id（不填表示初始就存在，与天梯科技无关）
        -- r : 奖励
        sp={
            {id=1,type=1,dj="p6663",db=999,max=3,rank=50,r={p={{p6618=1,index=1}}}},
            {id=2,type=1,dj="p6663",db=600,max=1,rank=100,r={p={{p6625=3,index=1}}}},
            {id=3,type=1,dj="p6663",db=600,max=1,rank=100,r={p={{p6621=1,index=1}}}},
            {id=4,type=1,dj="p6663",db=700,max=1,rank=100,r={p={{p6622=1,index=1}}}},
            {id=5,type=1,dj="p6663",db=280,max=5,rank=100,r={p={{p7301=5,index=1}}}},
            {id=6,type=1,dj="p6663",db=120,max=2,rank=100,r={uniformTech={{p1=500,index=1}}}},
            {id=7,type=1,dj="p6663",db=220,max=5,rank=100,r={airs={{sf8=5,index=1}}}},
            {id=8,type=1,dj="p6663",db=220,max=5,rank=200,r={airs={{sf9=5,index=1}}}},
            {id=9,type=1,dj="p6663",db=200,max=5,rank=200,r={airs={{sf6=5,index=1}}}},
            {id=10,type=1,dj="p6663",db=200,max=5,rank=200,r={airs={{sf7=5,index=1}}}},
            {id=11,type=1,dj="p6663",db=150,max=10,rank=200,warTech="t2002",r={p={{p8010=5,index=1}}}},
            {id=12,type=1,dj="p6663",db=60,max=20,rank=200,warTech="t2002",r={p={{p8011=10,index=1}}}},
            {id=13,type=1,dj="p6663",db=99,max=1,rank=200,r={p={{p7670=1,index=1}}}},
            {id=14,type=1,dj="p6663",db=99,max=1,rank=200,r={p={{p7673=1,index=1}}}},
            {id=15,type=1,dj="p6663",db=180,max=2,rank=0,r={p={{p7164=10,index=1}}}},
            {id=16,type=1,dj="p6663",db=180,max=2,rank=0,r={p={{p6151=1,index=1}}}},
            {id=17,type=1,dj="p6663",db=60,max=10,rank=0,r={aum={{p8=1,index=1}}}},
            {id=18,type=1,dj="p6663",db=40,max=5,rank=0,r={airs={{p14=20,index=1}}}},
            {id=19,type=1,dj="p6663",db=40,max=5,rank=0,r={airs={{p15=20,index=1}}}},
            {id=20,type=1,dj="p6663",db=40,max=10,rank=0,r={p={{p7302=20,index=1}}}},
            {id=21,type=1,dj="p6663",db=20,max=10,rank=0,r={uniformTech={{p2=1000,index=1}}}},
            {id=22,type=1,dj="p6663",db=10,max=999,rank=0,r={aum={{p9=120,index=1}}}},
            {id=23,type=1,dj="p6663",db=10,max=999,rank=0,r={p={{p6437=40,index=1}}}},
            {id=24,type=1,dj="p6663",db=10,max=999,rank=0,r={p={{p7213=8,index=1}}}},
        },
    },
    [10]={
        --备注
        --主题持续时间，活动开启时开始计算；主题任务持续时间、竞技场主题持续时间、竞技排行榜周期持续时间由该字段控制
        --主题持续时间到期后，活动主题刷新切换至一下主题，由生效系统切换时间字段控制切换至，最后一个主题持续至活动结束；主题刷新后，任务组及进度奖励更换，竞技场生效系统更换，竞技排行榜结算，挑战次数重置
        --积分找回持续时间，改字段只控制允许积分找回的时间段，不涉及奖励找回
        
        --活动类型
        _activeCfg=true,
        
        --活动排序id
        sortId=233,
        
        --活动类型
        type=1,
        
        --活动预告时间
        yg=86400,
        
        --活动开启天数
        kf=8,
        
        --是否可选择主题（1可选，0不可选）
        kx=1,
        
        --玩家参与等级限制
        lv=65,
        
        --积分排行榜积分限制（上榜门槛）
        Jk=1000,
        
        --竞技排行榜积分限制（上榜门槛）
        mk=1000,
        
        --兑换商店开启时间点（从活动开始时计算；商店开启时间点前，玩家仅可预览商店）
        skq=172800,
        
        --兑换商店兑换时间（秒，从兑换商店开启时计算；期间内玩家可自有兑换商品）
        dh=518400,
        
        --初始挑战次数
        tz=10,
        
        --每恢复一次挑战次数所需时间（秒）
        hf=7200,
        
        --购买挑战次数上限
        gm=-1,
        
        --单次购买挑战次数
        atz=5,
        
        --购买挑战次数价格
        mtz={100,300,500,800,1100,1500},
        
        --换一批CD时间（单位：秒）
        hyp=5,
        
        --带兵基数
        dbl=1000,
        
        --兑兵比例（1：x）填入值为x
        exchange=200,
        
        --可上阵最低等级战舰
        troopLevel=5.5,
        
        --单次匹配对手数量
        pp=5,
        
        --初始积分
        initScore=1000,
        
        --奖励预览
        -- zt : 主题
        -- r : 奖励
        yl={
            {zt={1},r={p={{p8422=0,index=1},{p8423=0,index=2},{p419=0,index=3},{p6620=0,index=4},{p5861=0,index=5},{p6663=0,index=6}},formation={{p3=0,index=7},{p2=0,index=8}}}},
            {zt={2},r={p={{p8425=0,index=1},{p8426=0,index=2},{p419=0,index=3},{p6620=0,index=4},{p5861=0,index=5},{p6663=0,index=6},{p8077=0,index=7}},dmt={{p22=0,index=8}}}},
            {zt={3},r={p={{p55=0,index=1},{p6620=0,index=2},{p5861=0,index=3},{p6663=0,index=4},{p6065=0,index=5}}}},
        },
        --本期生效系统（1=海兵方阵，2=异星科技，3=异星武器+宝石，4=异星战略,5=组件，6=战争指挥部,7=超级装备+装备科技，8=指挥官徽章，9=战机系统，10=补给舰系统，11=配件，12=内政官，13=ai部队，14=将领（含副官），15=军装，16=飞艇,17=阵型，18=军营疗养所）
        -- id : 生效系统
        -- r : 选择奖励
        ti={
            {id={17},r={formation={{p1=5000,index=1}}}},
            {id={18},r={dmt={{p1=400,index=1}}}},
            {id={17,18},r={p={{p20=20,index=1}}}},
        },
        --任务排序（仅前端数据统计使用）
        rwg={
            [1]={"lt1","lt2","lt3","lt4"},
            [2]={"lt1","lt2","lt3","lt4"},
            [3]={"lt1","lt2","lt3","lt4"},
        },
        
        --历练任务（lt1=在本主题下挑战x次；lt2=在本主题下累计胜利x次；lt3=在本主题下连续胜利x次；lt4=在本主题下购买x次任意特惠礼包）
        -- num : 参数1
        -- value2 : 参数2（特殊任务会包含2个参数)
        -- xj : 推荐星级
        -- zt : 主题图（icon1-竞技场任务主题图，icon2-坦克兵种任务主题图，icon3-通用任务主题图，icon4-付费任务主题图）
        -- point : 积分
        -- r : 奖励
        rw={
            [1]={
                lt1={
                    {num=1,xj=1,zt="icon1",point=5,r={p={{p6663=8,index=2}},lldj={{j1=5,index=1}},formation={{p1=500,index=3}}}},
                    {num=3,xj=1,zt="icon1",point=10,r={p={{p6663=8,index=2}},lldj={{j1=10,index=1}},formation={{p1=500,index=3}}}},
                    {num=5,xj=1,zt="icon1",point=15,r={p={{p6663=8,index=2}},lldj={{j1=15,index=1}},formation={{p1=500,index=3}}}},
                    {num=10,xj=2,zt="icon1",point=20,r={p={{p6663=10,index=2}},lldj={{j1=20,index=1}},formation={{p1=750,index=3}}}},
                    {num=15,xj=2,zt="icon1",point=25,r={p={{p6663=15,index=2}},lldj={{j1=25,index=1}},formation={{p1=750,index=3}}}},
                    {num=20,xj=2,zt="icon1",point=30,r={p={{p6663=18,index=2}},lldj={{j1=30,index=1}},formation={{p1=750,index=3}}}},
                    {num=25,xj=3,zt="icon1",point=35,r={p={{p6663=20,index=2}},lldj={{j1=35,index=1}},formation={{p1=1250,index=3}}}},
                    {num=30,xj=3,zt="icon1",point=40,r={p={{p6663=20,index=2}},lldj={{j1=40,index=1}},formation={{p1=1250,index=3}}}},
                    {num=40,xj=3,zt="icon1",point=45,r={p={{p6663=22,index=2}},lldj={{j1=45,index=1}},formation={{p1=1250,index=3}}}},
                    {num=50,xj=3,zt="icon1",point=50,r={p={{p6663=22,index=2}},lldj={{j1=50,index=1}},formation={{p1=1250,index=3}}}},
                },
                lt2={
                    {num=1,xj=2,zt="icon2",point=5,r={p={{p6663=8,index=2}},lldj={{j1=5,index=1}},formation={{p1=500,index=3}}}},
                    {num=2,xj=2,zt="icon2",point=10,r={p={{p6663=8,index=2}},lldj={{j1=10,index=1}},formation={{p1=500,index=3}}}},
                    {num=3,xj=2,zt="icon2",point=15,r={p={{p6663=8,index=2}},lldj={{j1=15,index=1}},formation={{p1=500,index=3}}}},
                    {num=5,xj=3,zt="icon2",point=20,r={p={{p6663=10,index=2}},lldj={{j1=20,index=1}},formation={{p1=750,index=3}}}},
                    {num=8,xj=3,zt="icon2",point=25,r={p={{p6663=15,index=2}},lldj={{j1=25,index=1}},formation={{p1=750,index=3}}}},
                    {num=10,xj=3,zt="icon2",point=30,r={p={{p6663=18,index=2}},lldj={{j1=30,index=1}},formation={{p1=750,index=3}}}},
                    {num=15,xj=4,zt="icon2",point=35,r={p={{p6663=20,index=2}},lldj={{j1=35,index=1}},formation={{p1=1250,index=3}}}},
                    {num=20,xj=4,zt="icon2",point=40,r={p={{p6663=20,index=2}},lldj={{j1=40,index=1}},formation={{p1=1250,index=3}}}},
                    {num=25,xj=4,zt="icon2",point=45,r={p={{p6663=22,index=2}},lldj={{j1=45,index=1}},formation={{p1=1250,index=3}}}},
                    {num=30,xj=4,zt="icon2",point=50,r={p={{p6663=22,index=2}},lldj={{j1=50,index=1}},formation={{p1=1250,index=3}}}},
                },
                lt3={
                    {num=1,xj=3,zt="icon3",point=20,r={p={{p6663=12,index=2}},lldj={{j1=20,index=1}},formation={{p1=1000,index=3}}}},
                    {num=2,xj=3,zt="icon3",point=20,r={p={{p6663=12,index=2}},lldj={{j1=20,index=1}},formation={{p1=1000,index=3}}}},
                    {num=3,xj=4,zt="icon3",point=20,r={p={{p6663=12,index=2}},lldj={{j1=20,index=1}},formation={{p1=1000,index=3}}}},
                    {num=5,xj=4,zt="icon3",point=40,r={p={{p6663=18,index=2}},lldj={{j1=40,index=1}},formation={{p1=1000,index=3}}}},
                    {num=8,xj=5,zt="icon3",point=60,r={p={{p6663=22,index=2}},lldj={{j1=60,index=1}},formation={{p1=1000,index=3}}}},
                    {num=10,xj=5,zt="icon3",point=40,r={p={{p6663=30,index=2}},lldj={{j1=40,index=1}},formation={{p1=1250,index=3}}}},
                },
                lt4={
                    {num=1,xj=5,zt="icon4",point=100,r={p={{p6663=15,index=2}},lldj={{j1=100,index=1}},formation={{p1=3125,index=3}}}},
                    {num=2,xj=5,zt="icon4",point=100,r={p={{p6663=15,index=2}},lldj={{j1=100,index=1}},formation={{p1=3125,index=3}}}},
                    {num=3,xj=5,zt="icon4",point=100,r={p={{p6663=15,index=2}},lldj={{j1=100,index=1}},formation={{p1=3125,index=3}}}},
                    {num=4,xj=5,zt="icon4",point=100,r={p={{p6663=15,index=2}},lldj={{j1=100,index=1}},formation={{p1=3125,index=3}}}},
                    {num=6,xj=5,zt="icon4",point=100,r={p={{p6663=30,index=2}},lldj={{j1=100,index=1}},formation={{p2=45,index=3}}}},
                    {num=8,xj=5,zt="icon4",point=100,r={p={{p6663=30,index=2}},lldj={{j1=100,index=1}},formation={{p2=45,index=3}}}},
                    {num=10,xj=5,zt="icon4",point=100,r={p={{p6663=30,index=2}},lldj={{j1=100,index=1}},formation={{p2=45,index=3}}}},
                },
            },
            [2]={
                lt1={
                    {num=1,xj=1,zt="icon1",point=5,r={p={{p6663=8,index=2}},lldj={{j1=5,index=1}},dmt={{p1=80,index=3}}}},
                    {num=3,xj=1,zt="icon1",point=10,r={p={{p6663=8,index=2}},lldj={{j1=10,index=1}},dmt={{p1=80,index=3}}}},
                    {num=5,xj=1,zt="icon1",point=15,r={p={{p6663=8,index=2}},lldj={{j1=15,index=1}},dmt={{p1=80,index=3}}}},
                    {num=10,xj=2,zt="icon1",point=20,r={p={{p6663=10,index=2}},lldj={{j1=20,index=1}},dmt={{p1=120,index=3}}}},
                    {num=15,xj=2,zt="icon1",point=25,r={p={{p6663=15,index=2}},lldj={{j1=25,index=1}},dmt={{p1=120,index=3}}}},
                    {num=20,xj=2,zt="icon1",point=30,r={p={{p6663=18,index=2}},lldj={{j1=30,index=1}},dmt={{p1=120,index=3}}}},
                    {num=25,xj=3,zt="icon1",point=35,r={p={{p6663=20,index=2}},lldj={{j1=35,index=1}},dmt={{p1=200,index=3}}}},
                    {num=30,xj=3,zt="icon1",point=40,r={p={{p6663=20,index=2}},lldj={{j1=40,index=1}},dmt={{p1=200,index=3}}}},
                    {num=40,xj=3,zt="icon1",point=45,r={p={{p6663=22,index=2}},lldj={{j1=45,index=1}},dmt={{p1=200,index=3}}}},
                    {num=50,xj=3,zt="icon1",point=50,r={p={{p6663=22,index=2}},lldj={{j1=50,index=1}},dmt={{p1=200,index=3}}}},
                },
                lt2={
                    {num=1,xj=2,zt="icon2",point=5,r={p={{p6663=8,index=2}},lldj={{j1=5,index=1}},dmt={{p1=80,index=3}}}},
                    {num=2,xj=2,zt="icon2",point=10,r={p={{p6663=8,index=2}},lldj={{j1=10,index=1}},dmt={{p1=80,index=3}}}},
                    {num=3,xj=2,zt="icon2",point=15,r={p={{p6663=8,index=2}},lldj={{j1=15,index=1}},dmt={{p1=80,index=3}}}},
                    {num=5,xj=3,zt="icon2",point=20,r={p={{p6663=10,index=2}},lldj={{j1=20,index=1}},dmt={{p1=120,index=3}}}},
                    {num=8,xj=3,zt="icon2",point=25,r={p={{p6663=15,index=2}},lldj={{j1=25,index=1}},dmt={{p1=120,index=3}}}},
                    {num=10,xj=3,zt="icon2",point=30,r={p={{p6663=18,index=2}},lldj={{j1=30,index=1}},dmt={{p1=120,index=3}}}},
                    {num=15,xj=4,zt="icon2",point=35,r={p={{p6663=20,index=2}},lldj={{j1=35,index=1}},dmt={{p1=200,index=3}}}},
                    {num=20,xj=4,zt="icon2",point=40,r={p={{p6663=20,index=2}},lldj={{j1=40,index=1}},dmt={{p1=200,index=3}}}},
                    {num=25,xj=4,zt="icon2",point=45,r={p={{p6663=22,index=2}},lldj={{j1=45,index=1}},dmt={{p1=200,index=3}}}},
                    {num=30,xj=4,zt="icon2",point=50,r={p={{p6663=22,index=2}},lldj={{j1=50,index=1}},dmt={{p1=200,index=3}}}},
                },
                lt3={
                    {num=1,xj=3,zt="icon3",point=20,r={p={{p6663=12,index=2}},lldj={{j1=20,index=1}},dmt={{p22=80,index=3}}}},
                    {num=2,xj=3,zt="icon3",point=20,r={p={{p6663=12,index=2}},lldj={{j1=20,index=1}},dmt={{p22=80,index=3}}}},
                    {num=3,xj=4,zt="icon3",point=20,r={p={{p6663=12,index=2}},lldj={{j1=20,index=1}},dmt={{p22=80,index=3}}}},
                    {num=5,xj=4,zt="icon3",point=40,r={p={{p6663=18,index=2}},lldj={{j1=40,index=1}},dmt={{p22=80,index=3}}}},
                    {num=8,xj=5,zt="icon3",point=60,r={p={{p6663=22,index=2}},lldj={{j1=60,index=1}},dmt={{p22=100,index=3}}}},
                    {num=10,xj=5,zt="icon3",point=40,r={p={{p6663=30,index=2}},lldj={{j1=40,index=1}},dmt={{p22=100,index=3}}}},
                },
                lt4={
                    {num=1,xj=5,zt="icon4",point=100,r={p={{p6663=15,index=2}},lldj={{j1=100,index=1}},dmt={{p22=250,index=3}}}},
                    {num=2,xj=5,zt="icon4",point=100,r={p={{p6663=15,index=2}},lldj={{j1=100,index=1}},dmt={{p22=250,index=3}}}},
                    {num=3,xj=5,zt="icon4",point=100,r={p={{p6663=15,index=2}},lldj={{j1=100,index=1}},dmt={{p22=250,index=3}}}},
                    {num=4,xj=5,zt="icon4",point=100,r={p={{p6663=15,index=2}},lldj={{j1=100,index=1}},dmt={{p22=250,index=3}}}},
                    {num=6,xj=5,zt="icon4",point=100,r={p={{p6663=30,index=2}},lldj={{j1=100,index=1}},dmt={{p22=700,index=3}}}},
                    {num=8,xj=5,zt="icon4",point=100,r={p={{p6663=30,index=2}},lldj={{j1=100,index=1}},dmt={{p22=700,index=3}}}},
                    {num=10,xj=5,zt="icon4",point=100,r={p={{p6663=30,index=2}},lldj={{j1=100,index=1}},dmt={{p22=700,index=3}}}},
                },
            },
            [3]={
                lt1={
                    {num=1,xj=1,zt="icon1",point=5,r={p={{p6663=8,index=2},{p5935=1,index=3}},lldj={{j1=5,index=1}}}},
                    {num=3,xj=1,zt="icon1",point=10,r={p={{p6663=8,index=2},{p5935=1,index=3}},lldj={{j1=10,index=1}}}},
                    {num=5,xj=1,zt="icon1",point=15,r={p={{p6663=8,index=2},{p5935=1,index=3}},lldj={{j1=15,index=1}}}},
                    {num=10,xj=2,zt="icon1",point=20,r={p={{p6663=10,index=2},{p5935=1,index=3},{p6065=2,index=4}},lldj={{j1=20,index=1}}}},
                    {num=15,xj=2,zt="icon1",point=25,r={p={{p6663=15,index=2},{p5935=1,index=3},{p6065=2,index=4}},lldj={{j1=25,index=1}}}},
                    {num=20,xj=2,zt="icon1",point=30,r={p={{p6663=18,index=2},{p5935=1,index=3},{p6065=2,index=4}},lldj={{j1=30,index=1}}}},
                    {num=25,xj=3,zt="icon1",point=35,r={p={{p6663=20,index=2},{p5954=1,index=3},{p6065=3,index=4}},lldj={{j1=35,index=1}}}},
                    {num=30,xj=3,zt="icon1",point=40,r={p={{p6663=20,index=2},{p5954=1,index=3},{p6065=4,index=4}},lldj={{j1=40,index=1}}}},
                    {num=40,xj=3,zt="icon1",point=45,r={p={{p6663=22,index=2},{p5954=1,index=3},{p6065=5,index=4}},lldj={{j1=45,index=1}}}},
                    {num=50,xj=3,zt="icon1",point=50,r={p={{p6663=22,index=2},{p5954=1,index=3},{p6065=5,index=4}},lldj={{j1=50,index=1}}}},
                },
                lt2={
                    {num=1,xj=2,zt="icon2",point=5,r={p={{p6663=8,index=2},{p5935=1,index=3}},lldj={{j1=5,index=1}}}},
                    {num=2,xj=2,zt="icon2",point=10,r={p={{p6663=8,index=2},{p5935=1,index=3}},lldj={{j1=10,index=1}}}},
                    {num=3,xj=2,zt="icon2",point=15,r={p={{p6663=8,index=2},{p5935=1,index=3}},lldj={{j1=15,index=1}}}},
                    {num=5,xj=3,zt="icon2",point=20,r={p={{p6663=10,index=2},{p5935=1,index=3},{p6065=2,index=4}},lldj={{j1=20,index=1}}}},
                    {num=8,xj=3,zt="icon2",point=25,r={p={{p6663=15,index=2},{p5935=1,index=3},{p6065=2,index=4}},lldj={{j1=25,index=1}}}},
                    {num=10,xj=3,zt="icon2",point=30,r={p={{p6663=18,index=2},{p5935=1,index=3},{p6065=2,index=4}},lldj={{j1=30,index=1}}}},
                    {num=15,xj=4,zt="icon2",point=35,r={p={{p6663=20,index=2},{p5954=1,index=3},{p6065=3,index=4}},lldj={{j1=35,index=1}}}},
                    {num=20,xj=4,zt="icon2",point=40,r={p={{p6663=20,index=2},{p5954=1,index=3},{p6065=4,index=4}},lldj={{j1=40,index=1}}}},
                    {num=25,xj=4,zt="icon2",point=45,r={p={{p6663=22,index=2},{p5954=1,index=3},{p6065=5,index=4}},lldj={{j1=45,index=1}}}},
                    {num=30,xj=4,zt="icon2",point=50,r={p={{p6663=22,index=2},{p5954=1,index=3},{p6065=5,index=4}},lldj={{j1=50,index=1}}}},
                },
                lt3={
                    {num=1,xj=3,zt="icon3",point=20,r={p={{p6663=12,index=2},{p5935=1,index=3},{p6065=2,index=4}},lldj={{j1=20,index=1}}}},
                    {num=2,xj=3,zt="icon3",point=20,r={p={{p6663=12,index=2},{p5935=1,index=3},{p6065=3,index=4}},lldj={{j1=20,index=1}}}},
                    {num=3,xj=4,zt="icon3",point=20,r={p={{p6663=12,index=2},{p5935=1,index=3},{p6065=4,index=4}},lldj={{j1=20,index=1}}}},
                    {num=5,xj=4,zt="icon3",point=40,r={p={{p6663=18,index=2},{p5954=1,index=3},{p6065=5,index=4}},lldj={{j1=40,index=1}}}},
                    {num=8,xj=5,zt="icon3",point=60,r={p={{p6663=22,index=2},{p5954=1,index=3},{p6065=5,index=4}},lldj={{j1=60,index=1}}}},
                    {num=10,xj=5,zt="icon3",point=40,r={p={{p6663=30,index=2},{p5954=2,index=3},{p6065=5,index=4}},lldj={{j1=40,index=1}}}},
                },
                lt4={
                    {num=1,xj=5,zt="icon4",point=100,r={p={{p6663=15,index=2},{p5955=5,index=3}},lldj={{j1=100,index=1}}}},
                    {num=2,xj=5,zt="icon4",point=100,r={p={{p6663=15,index=2},{p5953=5,index=3}},lldj={{j1=100,index=1}}}},
                    {num=3,xj=5,zt="icon4",point=100,r={p={{p6663=15,index=2},{p5953=5,index=3}},lldj={{j1=100,index=1}}}},
                    {num=4,xj=5,zt="icon4",point=100,r={p={{p6663=15,index=2},{p5953=5,index=3}},lldj={{j1=100,index=1}}}},
                    {num=6,xj=5,zt="icon4",point=100,r={p={{p6663=30,index=2},{p5861=10,index=3}},lldj={{j1=100,index=1}}}},
                    {num=8,xj=5,zt="icon4",point=100,r={p={{p6663=30,index=2},{p5861=10,index=3}},lldj={{j1=100,index=1}}}},
                    {num=10,xj=5,zt="icon4",point=100,r={p={{p6663=30,index=2},{p5861=10,index=3}},lldj={{j1=100,index=1}}}},
                },
            },
        },
        --进度奖励
        -- mb : 目标积分
        -- id : buff
        -- value : 加成值（百分比）
        -- zs : 是否展示首个道具
        -- r : 奖励
        jd={
            [1]={
                {mb=100,id="dmg",value=0.05,zs=0,r={p={{p6663=30,index=1}},formation={{p2=40,index=2},{p1=2250,index=3}},lldj={{b1=1,index=4}}}},
                {mb=200,id="dmg",value=0.06,zs=0,r={p={{p6663=40,index=1},{p8011=5,index=2}},formation={{p2=40,index=3},{p1=2250,index=4}},lldj={{b2=1,index=5}}}},
                {mb=350,id="dmg",value=0.07,zs=1,r={p={{p6663=55,index=2},{p8011=5,index=3}},lldj={{p1=1,index=1},{b3=1,index=6}},formation={{p2=50,index=4},{p1=3000,index=5}}}},
                {mb=500,id="dmg",value=0.08,zs=1,r={p={{p6663=70,index=2},{p8011=10,index=3}},lldj={{p2=1,index=1},{b4=1,index=6}},formation={{p3=3,index=4},{p2=80,index=5}}}},
                {mb=750,id="dmg",value=0.09,zs=1,r={p={{p6663=100,index=2},{p8011=10,index=3}},lldj={{p3=1,index=1},{b5=1,index=6}},formation={{p3=6,index=4},{p2=120,index=5}}}},
                {mb=1000,id="dmg",value=0.1,zs=1,r={p={{p8423=1,index=1},{p6663=120,index=3},{p8011=20,index=4}},lldj={{p4=1,index=2},{b6=1,index=7}},formation={{p3=6,index=5},{p2=120,index=6}}}},
            },
            [2]={
                {mb=100,id="dmg_reduce",value=0.05,zs=0,r={p={{p6663=30,index=1},{p7001=2,index=2},{p7013=2,index=3}},lldj={{b7=1,index=4}}}},
                {mb=200,id="dmg_reduce",value=0.06,zs=0,r={p={{p6663=40,index=1},{p7001=2,index=2},{p7013=2,index=3},{p7025=2,index=4}},lldj={{b8=1,index=5}}}},
                {mb=350,id="dmg_reduce",value=0.07,zs=1,r={p={{p6663=55,index=2},{p7002=1,index=3},{p7014=1,index=4},{p7026=1,index=5}},lldj={{p1=1,index=1},{b9=1,index=6}}}},
                {mb=500,id="dmg_reduce",value=0.08,zs=1,r={p={{p6663=70,index=2},{p7002=1,index=3},{p7014=1,index=4},{p7026=1,index=5}},lldj={{p2=1,index=1},{b10=1,index=6}}}},
                {mb=750,id="dmg_reduce",value=0.09,zs=1,r={p={{p6663=100,index=2},{p7002=1,index=3},{p7014=1,index=4},{p7026=1,index=5}},lldj={{p3=1,index=1},{b11=1,index=6}}}},
                {mb=1000,id="dmg_reduce",value=0.1,zs=1,r={p={{p8426=1,index=1},{p6663=120,index=3},{p7002=2,index=4},{p7014=2,index=5},{p7026=2,index=6}},lldj={{p4=1,index=2},{b12=1,index=7}}}},
            },
            [3]={
                {mb=100,zs=0,r={p={{p6663=30,index=1},{p6066=50,index=2},{p6331=5,index=3}}}},
                {mb=200,zs=0,r={p={{p6663=40,index=1},{p5955=10,index=2},{p8011=10,index=3},{p6066=60,index=4},{p6331=5,index=5}}}},
                {mb=350,zs=1,r={p={{p6663=55,index=2},{p5953=10,index=3},{p8011=10,index=4},{p6066=70,index=5},{p6333=10,index=6}},lldj={{p1=1,index=1}}}},
                {mb=500,zs=1,r={p={{p6663=70,index=2},{p5861=15,index=3},{p8011=20,index=4},{p6066=80,index=5},{p6333=10,index=6}},lldj={{p2=1,index=1}}}},
                {mb=750,zs=1,r={p={{p6663=100,index=2},{p5861=20,index=3},{p8011=20,index=4},{p6066=90,index=5},{p6333=15,index=6}},lldj={{p3=1,index=1}}}},
                {mb=1000,zs=1,r={p={{p6663=120,index=2},{p5861=25,index=3},{p8011=40,index=4},{p6066=100,index=5},{p6333=20,index=6}},lldj={{p4=1,index=1}}}},
            },
        },
        --前端buff参数展示输出
        itemValueTb={
            b100={0,0},
            b200={0,0},
            b1={1,0.05},
            b2={2,0.06},
            b3={3,0.07},
            b4={4,0.08},
            b5={5,0.09},
            b6={6,0.1},
            b7={1,0.05},
            b8={2,0.06},
            b9={3,0.07},
            b10={4,0.08},
            b11={5,0.09},
            b12={6,0.1},
            p1={cn={8,7},gem={8,1},na={2,1}},
            p2={cn={11,10},gem={2,9},na={3,2}},
            p3={cn={14,13},gem={3,7},na={4,3}},
            p4={cn={17,16},gem={4,3},na={5,4}},
        },
        
        --竞技场排行榜奖励(51及51名后的玩家均为统一档奖励）
        -- mc : 名次
        -- r : 奖励
        pre={
            [1]={
                {mc={1,1},r={p={{p6663=1400,index=1},{p8422=1,index=2},{p419=5,index=3},{p6620=5,index=4}},formation={{p3=30,index=5},{p2=400,index=6}}}},
                {mc={2,3},r={p={{p6663=1200,index=1},{p8422=1,index=2},{p419=3,index=3},{p6620=3,index=4}},formation={{p3=20,index=5},{p2=350,index=6}}}},
                {mc={4,5},r={p={{p6663=1170,index=1},{p8422=1,index=2},{p419=2,index=3},{p6620=1,index=4}},formation={{p3=20,index=5},{p2=300,index=6}}}},
                {mc={6,10},r={p={{p6663=980,index=1},{p419=1,index=2}},formation={{p3=10,index=3},{p2=230,index=4}}}},
                {mc={11,20},r={p={{p6663=700,index=1},{p6480=1,index=2}},formation={{p2=200,index=3}}}},
                {mc={21,30},r={p={{p6663=560,index=1},{p418=3,index=2}},formation={{p2=150,index=3}}}},
                {mc={31,50},r={p={{p6663=420,index=1},{p418=1,index=2}},formation={{p2=90,index=3}}}},
                {mc={51,100},r={p={{p6663=336,index=1}},formation={{p2=60,index=2}}}},
                {mc={101,200},r={p={{p6663=280,index=1}},formation={{p2=50,index=2}}}},
                {mc={201,999999},r={p={{p6663=140,index=1}},formation={{p2=40,index=2}}}},
            },
            [2]={
                {mc={1,1},r={p={{p6663=1400,index=1},{p8425=1,index=2},{p419=5,index=3},{p6620=5,index=4},{p8077=3,index=5}},dmt={{p22=2000,index=6}}}},
                {mc={2,3},r={p={{p6663=1200,index=1},{p8425=1,index=2},{p419=3,index=3},{p6620=3,index=4},{p8077=2,index=5}},dmt={{p22=1600,index=6}}}},
                {mc={4,5},r={p={{p6663=1170,index=1},{p8425=1,index=2},{p419=2,index=3},{p6620=1,index=4},{p8077=2,index=5}},dmt={{p22=1400,index=6}}}},
                {mc={6,10},r={p={{p6663=980,index=1},{p419=1,index=2},{p8077=1,index=3}},dmt={{p22=1200,index=4}}}},
                {mc={11,20},r={p={{p6663=700,index=1},{p6480=1,index=2},{p8077=1,index=3}},dmt={{p22=1000,index=4}}}},
                {mc={21,30},r={p={{p6663=560,index=1},{p418=3,index=2},{p8077=1,index=3}},dmt={{p22=800,index=4}}}},
                {mc={31,50},r={p={{p6663=420,index=1},{p418=1,index=2},{p8077=1,index=3}},dmt={{p22=700,index=4}}}},
                {mc={51,100},r={p={{p6663=336,index=1}},dmt={{p22=600,index=2}}}},
                {mc={101,200},r={p={{p6663=280,index=1}},dmt={{p22=500,index=2}}}},
                {mc={201,999999},r={p={{p6663=140,index=1}},dmt={{p22=400,index=2}}}},
            },
            [3]={
                {mc={1,1},r={p={{p6663=1400,index=1},{p6620=5,index=2},{p8010=100,index=3},{p8077=4,index=4}},formation={{p3=30,index=5},{p2=300,index=6}}}},
                {mc={2,3},r={p={{p6663=1200,index=1},{p6620=3,index=2},{p8010=80,index=3},{p8077=3,index=4}},formation={{p3=25,index=5},{p2=250,index=6}}}},
                {mc={4,5},r={p={{p6663=1170,index=1},{p6620=1,index=2},{p8010=60,index=3},{p8077=2,index=4}},formation={{p3=20,index=5},{p2=200,index=6}}}},
                {mc={6,10},r={p={{p6663=980,index=1},{p8010=40,index=2},{p8077=1,index=3}},formation={{p3=10,index=4},{p2=200,index=5}}}},
                {mc={11,20},r={p={{p6663=700,index=1},{p8010=30,index=2},{p8077=1,index=3}},formation={{p3=8,index=4},{p2=150,index=5}}}},
                {mc={21,50},r={p={{p6663=560,index=1},{p8010=20,index=2},{p8077=1,index=3}},formation={{p3=5,index=4},{p2=100,index=5}}}},
                {mc={51,100},r={p={{p6663=420,index=1},{p8010=10,index=2},{p8077=1,index=3}},formation={{p2=100,index=4}}}},
                {mc={101,200},r={p={{p6663=336,index=1},{p8077=1,index=2}},formation={{p2=50,index=3}}}},
                {mc={201,500},r={p={{p6663=280,index=1},{p8077=1,index=2}},formation={{p2=30,index=3}}}},
                {mc={501,999999},r={p={{p6663=140,index=1},{p8077=1,index=2}},formation={{p2=20,index=3}}}},
            },
        },
        --礼包(jf-任务积分到达num分,前端显示折扣数为后RMB/折扣前RMB）
        -- index : 
        -- chargeTypeCN : 国内购买方式（1=直购，2=消耗钻石）
        -- chargeCN : 国内档位
        -- chargeTypeGEM : 德国购买方式（1=直购，2=消耗钻石）
        -- chargeGEM : 德国档位
        -- chargeTypeNA : 北美购买方式
        -- chargeNA : 北美档位
        -- max : 限购次数
        -- enum : 拥有折扣次数（0-不展示，1-展示；6号宝箱固定展示宝箱内首个道具）
        -- tj : 任务参数（折扣卷获取条件）
        -- value : 任务参数
        -- pool : 定制池
        -- poolG : 定制池（德国）
        -- poolN : 定制池（北美）
        th={
            [1]={
                {index=1,chargeTypeCN=1,chargeCN={8,7},chargeTypeGEM=1,chargeGEM={8,1},chargeTypeNA=1,chargeNA={2,1},max=3,enum=1,tj="jf",value=350,pool={1,2},poolG={15,16},poolN={15,16}},
                {index=2,chargeTypeCN=1,chargeCN={11,10},chargeTypeGEM=1,chargeGEM={2,9},chargeTypeNA=1,chargeNA={3,2},max=3,enum=1,tj="jf",value=500,pool={3,4,5},poolG={3,4,5},poolN={3,4,5}},
                {index=3,chargeTypeCN=1,chargeCN={14,13},chargeTypeGEM=1,chargeGEM={3,7},chargeTypeNA=1,chargeNA={4,3},max=3,enum=1,tj="jf",value=750,pool={6,7,8},poolG={6,7,8},poolN={6,7,8}},
                {index=4,chargeTypeCN=1,chargeCN={17,16},chargeTypeGEM=1,chargeGEM={4,3},chargeTypeNA=1,chargeNA={5,4},max=3,enum=1,tj="jf",value=1000,pool={9,10,11},poolG={9,10,11},poolN={9,10,11}},
                {index=5,chargeTypeCN=1,chargeCN={21},chargeTypeGEM=1,chargeGEM={6},chargeTypeNA=1,chargeNA={7},max=2,enum=0,pool={12,13,14},poolG={12,13,14},poolN={12,13,14}},
            },
            [2]={
                {index=1,chargeTypeCN=1,chargeCN={8,7},chargeTypeGEM=1,chargeGEM={8,1},chargeTypeNA=1,chargeNA={2,1},max=3,enum=1,tj="jf",value=350,pool={17,18},poolG={31,32},poolN={31,32}},
                {index=2,chargeTypeCN=1,chargeCN={11,10},chargeTypeGEM=1,chargeGEM={2,9},chargeTypeNA=1,chargeNA={3,2},max=3,enum=1,tj="jf",value=500,pool={19,20,21},poolG={19,20,21},poolN={19,20,21}},
                {index=3,chargeTypeCN=1,chargeCN={14,13},chargeTypeGEM=1,chargeGEM={3,7},chargeTypeNA=1,chargeNA={4,3},max=3,enum=1,tj="jf",value=750,pool={22,23,24},poolG={22,23,24},poolN={22,23,24}},
                {index=4,chargeTypeCN=1,chargeCN={17,16},chargeTypeGEM=1,chargeGEM={4,3},chargeTypeNA=1,chargeNA={5,4},max=3,enum=1,tj="jf",value=1000,pool={25,26,27},poolG={25,26,27},poolN={25,26,27}},
                {index=5,chargeTypeCN=1,chargeCN={21},chargeTypeGEM=1,chargeGEM={6},chargeTypeNA=1,chargeNA={7},max=2,enum=0,pool={28,29,30},poolG={28,29,30},poolN={28,29,30}},
            },
            [3]={
                {index=1,chargeTypeCN=1,chargeCN={8,7},chargeTypeGEM=1,chargeGEM={8,1},chargeTypeNA=1,chargeNA={2,1},max=3,enum=1,tj="jf",value=350,pool={33,34},poolG={47,48},poolN={47,48}},
                {index=2,chargeTypeCN=1,chargeCN={11,10},chargeTypeGEM=1,chargeGEM={2,9},chargeTypeNA=1,chargeNA={3,2},max=3,enum=1,tj="jf",value=500,pool={35,36,37},poolG={35,36,37},poolN={35,36,37}},
                {index=3,chargeTypeCN=1,chargeCN={14,13},chargeTypeGEM=1,chargeGEM={3,7},chargeTypeNA=1,chargeNA={4,3},max=3,enum=1,tj="jf",value=750,pool={38,39,40},poolG={38,39,40},poolN={38,39,40}},
                {index=4,chargeTypeCN=1,chargeCN={17,16},chargeTypeGEM=1,chargeGEM={4,3},chargeTypeNA=1,chargeNA={5,4},max=3,enum=1,tj="jf",value=1000,pool={41,42,43},poolG={41,42,43},poolN={41,42,43}},
                {index=5,chargeTypeCN=1,chargeCN={21},chargeTypeGEM=1,chargeGEM={6},chargeTypeNA=1,chargeNA={7},max=2,enum=0,pool={44,45,46},poolG={44,45,46},poolN={44,45,46}},
            },
        },
        --礼包定制池
        -- num : 可选道具数量
        -- res : 是否可重复选择(0-否，1-是)
        -- prop : 选择内容
        pool1={
            [1]={num=1,res=0,prop={p={{p5955=10,index=1}},formation={{p3=5,index=2}}}},
            [2]={num=1,res=0,prop={formation={{p2=6,index=1},{p1=1200,index=2}}}},
            [3]={num=1,res=0,prop={p={{p5955=25,index=1}},formation={{p3=12,index=2}}}},
            [4]={num=1,res=0,prop={p={{p3403=2,index=1},{p3408=2,index=2},{p3413=2,index=3},{p6362=2,index=4}}}},
            [5]={num=1,res=0,prop={formation={{p2=12,index=1},{p1=2500,index=2}}}},
            [6]={num=1,res=0,prop={p={{p5955=55,index=1}},formation={{p3=30,index=2}}}},
            [7]={num=1,res=0,prop={p={{p3403=10,index=1},{p3408=10,index=2},{p3413=10,index=3},{p6362=10,index=4}}}},
            [8]={num=1,res=0,prop={formation={{p2=50,index=1},{p1=10000,index=2}}}},
            [9]={num=1,res=0,prop={p={{p5953=100,index=1}},formation={{p3=75,index=2}}}},
            [10]={num=1,res=0,prop={p={{p3404=5,index=1},{p3409=5,index=2},{p3414=5,index=3},{p6363=5,index=4}}}},
            [11]={num=1,res=0,prop={formation={{p2=95,index=1},{p1=18800,index=2}}}},
            [12]={num=1,res=0,prop={p={{p5861=180,index=1}},formation={{p3=200,index=2}}}},
            [13]={num=1,res=0,prop={p={{p3405=5,index=1},{p3410=5,index=2},{p3415=5,index=3},{p6364=5,index=4}}}},
            [14]={num=1,res=0,prop={formation={{p2=470,index=1},{p1=95000,index=2}}}},
            [15]={num=1,res=0,prop={p={{p5955=25,index=1}},formation={{p3=12,index=2}}}},
            [16]={num=1,res=0,prop={formation={{p2=12,index=1},{p1=2500,index=2}}}},
            [17]={num=1,res=0,prop={p={{p7001=1,index=1},{p7013=1,index=2},{p7025=1,index=3}}}},
            [18]={num=1,res=0,prop={dmt={{p22=180,index=1},{p1=360,index=2}}}},
            [19]={num=1,res=0,prop={p={{p7002=2,index=1},{p7014=2,index=2},{p7026=2,index=3}}}},
            [20]={num=1,res=0,prop={p={{p7001=2,index=1},{p7013=2,index=2},{p7025=2,index=3}}}},
            [21]={num=1,res=0,prop={dmt={{p22=400,index=1},{p1=800,index=2}}}},
            [22]={num=1,res=0,prop={p={{p7150=1,index=1},{p7155=1,index=2}}}},
            [23]={num=1,res=0,prop={p={{p7002=4,index=1},{p7014=4,index=2},{p7026=4,index=3}}}},
            [24]={num=1,res=0,prop={dmt={{p22=1000,index=1},{p1=2000,index=2}}}},
            [25]={num=1,res=0,prop={p={{p8078=1,index=1},{p8077=2,index=2},{p7151=2,index=3},{p7156=2,index=4}}}},
            [26]={num=1,res=0,prop={p={{p7003=1,index=1},{p7015=1,index=2},{p7027=1,index=3}}}},
            [27]={num=1,res=0,prop={p={{p7149=1,index=1},{p7154=1,index=2}},dmt={{p22=1500,index=3},{p1=3000,index=4}}}},
            [28]={num=1,res=0,prop={p={{p8078=4,index=1},{p8077=8,index=2},{p7152=6,index=3},{p7157=6,index=4}}}},
            [29]={num=1,res=0,prop={p={{p7003=3,index=1},{p7015=3,index=2},{p7027=3,index=3}}}},
            [30]={num=1,res=0,prop={p={{p7149=4,index=1},{p7154=4,index=2}},dmt={{p22=6000,index=3},{p1=12000,index=4}}}},
            [31]={num=1,res=0,prop={p={{p7148=1,index=1},{p7153=1,index=2}}}},
            [32]={num=1,res=0,prop={dmt={{p22=500,index=1},{p1=1000,index=2}}}},
            [33]={num=1,res=0,prop={p={{p5955=10,index=1},{p7001=1,index=3},{p7013=1,index=4},{p7025=1,index=5}},formation={{p3=5,index=2}}}},
            [34]={num=1,res=0,prop={formation={{p2=6,index=1},{p1=1200,index=2}},dmt={{p22=180,index=3},{p1=360,index=4}}}},
            [35]={num=1,res=0,prop={p={{p5955=25,index=1},{p7002=2,index=3},{p7014=2,index=4},{p7026=2,index=5}},formation={{p3=12,index=2}}}},
            [36]={num=1,res=0,prop={p={{p3403=2,index=1},{p3408=2,index=2},{p3413=2,index=3},{p6362=2,index=4},{p7001=2,index=5},{p7013=2,index=6},{p7025=2,index=7}}}},
            [37]={num=1,res=0,prop={formation={{p2=12,index=1},{p1=2500,index=2}},dmt={{p22=400,index=3},{p1=800,index=4}}}},
            [38]={num=1,res=0,prop={p={{p7150=1,index=1},{p7155=1,index=2},{p5955=55,index=3}},formation={{p3=30,index=4}}}},
            [39]={num=1,res=0,prop={p={{p7002=4,index=1},{p7014=4,index=2},{p7026=4,index=3},{p3403=10,index=4},{p3408=10,index=5},{p3413=10,index=6},{p6362=10,index=7}}}},
            [40]={num=1,res=0,prop={dmt={{p22=1000,index=1},{p1=2000,index=2}},formation={{p2=50,index=3},{p1=10000,index=4}}}},
            [41]={num=1,res=0,prop={p={{p8078=1,index=1},{p8077=2,index=2},{p7151=2,index=3},{p7156=2,index=4},{p5953=100,index=5}},formation={{p3=75,index=6}}}},
            [42]={num=1,res=0,prop={p={{p7003=1,index=1},{p7015=1,index=2},{p7027=1,index=3},{p3404=5,index=4},{p3409=5,index=5},{p3414=5,index=6},{p6363=5,index=7}}}},
            [43]={num=1,res=0,prop={p={{p7149=1,index=1},{p7154=1,index=2}},dmt={{p22=1500,index=3},{p1=3000,index=4}},formation={{p2=95,index=5},{p1=18800,index=6}}}},
            [44]={num=1,res=0,prop={p={{p8078=4,index=1},{p8077=8,index=2},{p7152=6,index=3},{p7157=6,index=4},{p5861=180,index=5}},formation={{p3=200,index=6}}}},
            [45]={num=1,res=0,prop={p={{p7003=3,index=1},{p7015=3,index=2},{p7027=3,index=3},{p3405=5,index=4},{p3410=5,index=5},{p3415=5,index=6},{p6364=5,index=7}}}},
            [46]={num=1,res=0,prop={p={{p7149=4,index=1},{p7154=4,index=2}},dmt={{p22=6000,index=3},{p1=12000,index=4}},formation={{p2=300,index=5},{p1=50000,index=6}}}},
            [47]={num=1,res=0,prop={p={{p7148=1,index=1},{p7153=1,index=2},{p5955=25,index=3}},formation={{p3=10,index=4}}}},
            [48]={num=1,res=0,prop={dmt={{p22=400,index=1},{p1=800,index=2}},formation={{p2=12,index=3},{p1=2500,index=4}}}},
        },
        --兑换商店商品
        -- id : 
        -- type : 消耗类型（1-历练币，2-金币）
        -- dj : 消耗道具
        -- db : 价格
        -- max : 限购次数
        -- rank : 限购条件（积分排行榜名次在rank以内含rank，若没有排名限制，则填0）
        -- warTech : 解锁兑换需要天梯科技对应科技id（不填表示初始就存在，与天梯科技无关）
        -- r : 奖励
        -- 紫色椅子指定箱 : 紫色吊灯指定箱
        -- 0.6 : 0.6
        sp={
            {id=1,type=1,dj="p6663",db=999,max=3,rank=50,r={p={{p6618=1,index=1}}}},
            {id=2,type=1,dj="p6663",db=600,max=2,rank=100,r={p={{p8078=1,index=1}}}},
            {id=3,type=1,dj="p6663",db=600,max=2,rank=100,r={p={{p8077=2,index=1}}}},
            {id=4,type=1,dj="p6663",db=580,max=4,rank=100,r={p={{p7003=1,index=1}}}},
            {id=5,type=1,dj="p6663",db=580,max=4,rank=100,r={p={{p7015=1,index=1}}}},
            {id=6,type=1,dj="p6663",db=580,max=4,rank=100,r={p={{p7027=1,index=1}}}},
            {id=7,type=1,dj="p6663",db=380,max=5,rank=100,r={p={{p7157=1,index=1}}}},
            {id=8,type=1,dj="p6663",db=380,max=5,rank=200,r={p={{p7152=1,index=1}}}},
            {id=9,type=1,dj="p6663",db=200,max=5,rank=200,r={dmt={{p22=2000,index=1}}}},
            {id=10,type=1,dj="p6663",db=200,max=5,rank=200,r={formation={{p3=25,index=1}}}},
            {id=11,type=1,dj="p6663",db=150,max=10,rank=200,warTech="t2002",r={p={{p8010=5,index=1}}}},
            {id=12,type=1,dj="p6663",db=60,max=20,rank=200,warTech="t2002",r={p={{p8011=10,index=1}}}},
            {id=13,type=1,dj="p6663",db=99,max=1,rank=200,r={p={{p8424=1,index=1}}}},
            {id=14,type=1,dj="p6663",db=99,max=1,rank=200,r={p={{p8427=1,index=1}}}},
            {id=15,type=1,dj="p6663",db=55,max=5,rank=0,r={p={{p7002=1,index=1}}}},
            {id=16,type=1,dj="p6663",db=55,max=5,rank=0,r={p={{p7014=1,index=1}}}},
            {id=17,type=1,dj="p6663",db=55,max=5,rank=0,r={p={{p7026=1,index=1}}}},
            {id=18,type=1,dj="p6663",db=20,max=5,rank=0,r={p={{p7001=1,index=1}}}},
            {id=19,type=1,dj="p6663",db=20,max=5,rank=0,r={p={{p7013=1,index=1}}}},
            {id=20,type=1,dj="p6663",db=20,max=5,rank=0,r={p={{p7025=1,index=1}}}},
            {id=21,type=1,dj="p6663",db=20,max=10,rank=0,r={formation={{p2=12,index=1}}}},
            {id=22,type=1,dj="p6663",db=10,max=999,rank=0,r={formation={{p1=1200,index=1}}}},
            {id=23,type=1,dj="p6663",db=10,max=999,rank=0,r={dmt={{p1=200,index=1}}}},
        },
    },
    [11]={
        --备注
        --主题持续时间，活动开启时开始计算；主题任务持续时间、竞技场主题持续时间、竞技排行榜周期持续时间由该字段控制
        --主题持续时间到期后，活动主题刷新切换至一下主题，由生效系统切换时间字段控制切换至，最后一个主题持续至活动结束；主题刷新后，任务组及进度奖励更换，竞技场生效系统更换，竞技排行榜结算，挑战次数重置
        --积分找回持续时间，改字段只控制允许积分找回的时间段，不涉及奖励找回
        
        --活动类型
        _activeCfg=true,
        
        --活动排序id
        sortId=233,
        
        --活动类型
        type=1,
        
        --活动预告时间
        yg=86400,
        
        --活动开启天数
        kf=8,
        
        --是否可选择主题（1可选，0不可选）
        kx=1,
        
        --玩家参与等级限制
        lv=65,
        
        --积分排行榜积分限制（上榜门槛）
        Jk=1000,
        
        --竞技排行榜积分限制（上榜门槛）
        mk=1000,
        
        --兑换商店开启时间点（从活动开始时计算；商店开启时间点前，玩家仅可预览商店）
        skq=172800,
        
        --兑换商店兑换时间（秒，从兑换商店开启时计算；期间内玩家可自有兑换商品）
        dh=518400,
        
        --初始挑战次数
        tz=10,
        
        --每恢复一次挑战次数所需时间（秒）
        hf=7200,
        
        --购买挑战次数上限
        gm=-1,
        
        --单次购买挑战次数
        atz=5,
        
        --购买挑战次数价格
        mtz={100,300,500,800,1100,1500},
        
        --换一批CD时间（单位：秒）
        hyp=5,
        
        --带兵基数
        dbl=1000,
        
        --兑兵比例（1：x）填入值为x
        exchange=200,
        
        --可上阵最低等级战舰
        troopLevel=5.5,
        
        --单次匹配对手数量
        pp=5,
        
        --初始积分
        initScore=1000,
        
        --奖励预览
        -- zt : 主题
        -- r : 奖励
        yl={
            {zt={1},r={p={{p8594=0,index=1},{p8595=0,index=2},{p419=0,index=3},{p6620=0,index=4},{p6663=0,index=5},{p6961=0,index=6}},me={{p1=0,index=7}}}},
            {zt={2},r={p={{p8597=0,index=1},{p8598=0,index=2},{p419=0,index=3},{p6620=0,index=4},{p6663=0,index=5},{p7411=0,index=6}},drt={{p1=0,index=7}}}},
            {zt={3},r={p={{p6620=0,index=1},{p5861=0,index=2},{p6663=0,index=3},{p6065=0,index=4},{p8010=0,index=5},{p8010=0,index=6}}}},
        },
        --本期生效系统（1=海兵方阵，2=异星科技，3=异星武器+宝石，4=异星战略,5=组件，6=战争指挥部,7=超级装备+装备科技，8=指挥官徽章，9=战机系统，10=补给舰系统，11=配件，12=内政官，13=ai部队，14=将领（含副官），15=军装，16=飞艇,17=阵型，18=军营疗养所,19=战争传记，20=船坞改造厂）
        -- id : 生效系统
        -- r : 选择奖励
        ti={
            {id={19},r={me={{p1=40,index=1}}}},
            {id={20},r={drt={{p1=300,index=1}}}},
            {id={19,20},r={p={{p20=20,index=1}}}},
        },
        --任务排序（仅前端数据统计使用）
        rwg={
            [1]={"lt1","lt2","lt3","lt4"},
            [2]={"lt1","lt2","lt3","lt4"},
            [3]={"lt1","lt2","lt3","lt4"},
        },
        
        --历练任务（lt1=在本主题下挑战x次；lt2=在本主题下累计胜利x次；lt3=在本主题下连续胜利x次；lt4=在本主题下购买x次任意特惠礼包）
        -- num : 参数1
        -- value2 : 参数2（特殊任务会包含2个参数)
        -- xj : 推荐星级
        -- zt : 主题图（icon1-竞技场任务主题图，icon2-坦克兵种任务主题图，icon3-通用任务主题图，icon4-付费任务主题图）
        -- point : 积分
        -- r : 奖励
        rw={
            [1]={
                lt1={
                    {num=1,xj=1,zt="icon1",point=5,r={p={{p6663=8,index=2}},lldj={{j1=5,index=1}},me={{p1=5,index=3}}}},
                    {num=3,xj=1,zt="icon1",point=10,r={p={{p6663=8,index=2}},lldj={{j1=10,index=1}},me={{p1=5,index=3}}}},
                    {num=5,xj=1,zt="icon1",point=15,r={p={{p6663=8,index=2}},lldj={{j1=15,index=1}},me={{p1=5,index=3}}}},
                    {num=10,xj=2,zt="icon1",point=20,r={p={{p6663=10,index=2}},lldj={{j1=20,index=1}},me={{p1=8,index=3}}}},
                    {num=15,xj=2,zt="icon1",point=25,r={p={{p6663=15,index=2}},lldj={{j1=25,index=1}},me={{p1=8,index=3}}}},
                    {num=20,xj=2,zt="icon1",point=30,r={p={{p6663=18,index=2}},lldj={{j1=30,index=1}},me={{p1=8,index=3}}}},
                    {num=25,xj=3,zt="icon1",point=35,r={p={{p6663=20,index=2}},lldj={{j1=35,index=1}},me={{p1=10,index=3}}}},
                    {num=30,xj=3,zt="icon1",point=40,r={p={{p6663=20,index=2}},lldj={{j1=40,index=1}},me={{p1=10,index=3}}}},
                    {num=40,xj=3,zt="icon1",point=45,r={p={{p6663=22,index=2}},lldj={{j1=45,index=1}},me={{p1=10,index=3}}}},
                    {num=50,xj=3,zt="icon1",point=50,r={p={{p6663=22,index=2}},lldj={{j1=50,index=1}},me={{p1=10,index=3}}}},
                },
                lt2={
                    {num=1,xj=2,zt="icon2",point=5,r={p={{p6663=8,index=2}},lldj={{j1=5,index=1}},me={{p1=5,index=3}}}},
                    {num=2,xj=2,zt="icon2",point=10,r={p={{p6663=8,index=2}},lldj={{j1=10,index=1}},me={{p1=5,index=3}}}},
                    {num=3,xj=2,zt="icon2",point=15,r={p={{p6663=8,index=2}},lldj={{j1=15,index=1}},me={{p1=5,index=3}}}},
                    {num=5,xj=3,zt="icon2",point=20,r={p={{p6663=10,index=2}},lldj={{j1=20,index=1}},me={{p1=8,index=3}}}},
                    {num=8,xj=3,zt="icon2",point=25,r={p={{p6663=15,index=2}},lldj={{j1=25,index=1}},me={{p1=8,index=3}}}},
                    {num=10,xj=3,zt="icon2",point=30,r={p={{p6663=18,index=2}},lldj={{j1=30,index=1}},me={{p1=8,index=3}}}},
                    {num=15,xj=4,zt="icon2",point=35,r={p={{p6663=20,index=2}},lldj={{j1=35,index=1}},me={{p1=10,index=3}}}},
                    {num=20,xj=4,zt="icon2",point=40,r={p={{p6663=20,index=2}},lldj={{j1=40,index=1}},me={{p1=10,index=3}}}},
                    {num=25,xj=4,zt="icon2",point=45,r={p={{p6663=22,index=2}},lldj={{j1=45,index=1}},me={{p1=10,index=3}}}},
                    {num=30,xj=4,zt="icon2",point=50,r={p={{p6663=22,index=2}},lldj={{j1=50,index=1}},me={{p1=10,index=3}}}},
                },
                lt3={
                    {num=1,xj=3,zt="icon3",point=20,r={p={{p6663=12,index=2}},lldj={{j1=20,index=1}},me={{p1=5,index=3}}}},
                    {num=2,xj=3,zt="icon3",point=20,r={p={{p6663=12,index=2}},lldj={{j1=20,index=1}},me={{p1=5,index=3}}}},
                    {num=3,xj=4,zt="icon3",point=20,r={p={{p6663=12,index=2}},lldj={{j1=20,index=1}},me={{p1=5,index=3}}}},
                    {num=5,xj=4,zt="icon3",point=40,r={p={{p6663=18,index=2}},lldj={{j1=40,index=1}},me={{p1=8,index=3}}}},
                    {num=8,xj=5,zt="icon3",point=60,r={p={{p6663=22,index=2}},lldj={{j1=60,index=1}},me={{p1=8,index=3}}}},
                    {num=10,xj=5,zt="icon3",point=40,r={p={{p6663=30,index=2}},lldj={{j1=40,index=1}},me={{p1=10,index=3}}}},
                },
                lt4={
                    {num=1,xj=5,zt="icon4",point=100,r={p={{p6663=15,index=2},{p6961=1,index=3}},lldj={{j1=100,index=1}}}},
                    {num=2,xj=5,zt="icon4",point=100,r={p={{p6663=15,index=2},{p6961=1,index=3}},lldj={{j1=100,index=1}}}},
                    {num=3,xj=5,zt="icon4",point=100,r={p={{p6663=15,index=2},{p6961=1,index=3}},lldj={{j1=100,index=1}}}},
                    {num=4,xj=5,zt="icon4",point=100,r={p={{p6663=15,index=2},{p6961=1,index=3}},lldj={{j1=100,index=1}}}},
                    {num=6,xj=5,zt="icon4",point=100,r={p={{p6663=30,index=2},{p6961=3,index=3}},lldj={{j1=100,index=1}}}},
                    {num=8,xj=5,zt="icon4",point=100,r={p={{p6663=30,index=2},{p6961=3,index=3}},lldj={{j1=100,index=1}}}},
                    {num=10,xj=5,zt="icon4",point=100,r={p={{p6663=30,index=2},{p6961=5,index=3}},lldj={{j1=100,index=1}}}},
                },
            },
            [2]={
                lt1={
                    {num=1,xj=1,zt="icon1",point=5,r={p={{p6663=8,index=2}},lldj={{j1=5,index=1}},drt={{p1=20,index=3}}}},
                    {num=3,xj=1,zt="icon1",point=10,r={p={{p6663=8,index=2}},lldj={{j1=10,index=1}},drt={{p1=20,index=3}}}},
                    {num=5,xj=1,zt="icon1",point=15,r={p={{p6663=8,index=2}},lldj={{j1=15,index=1}},drt={{p1=20,index=3}}}},
                    {num=10,xj=2,zt="icon1",point=20,r={p={{p6663=10,index=2}},lldj={{j1=20,index=1}},drt={{p1=30,index=3}}}},
                    {num=15,xj=2,zt="icon1",point=25,r={p={{p6663=15,index=2}},lldj={{j1=25,index=1}},drt={{p1=30,index=3}}}},
                    {num=20,xj=2,zt="icon1",point=30,r={p={{p6663=18,index=2}},lldj={{j1=30,index=1}},drt={{p1=30,index=3}}}},
                    {num=25,xj=3,zt="icon1",point=35,r={p={{p6663=20,index=2}},lldj={{j1=35,index=1}},drt={{p1=50,index=3}}}},
                    {num=30,xj=3,zt="icon1",point=40,r={p={{p6663=20,index=2}},lldj={{j1=40,index=1}},drt={{p1=50,index=3}}}},
                    {num=40,xj=3,zt="icon1",point=45,r={p={{p6663=22,index=2}},lldj={{j1=45,index=1}},drt={{p1=50,index=3}}}},
                    {num=50,xj=3,zt="icon1",point=50,r={p={{p6663=22,index=2}},lldj={{j1=50,index=1}},drt={{p1=50,index=3}}}},
                },
                lt2={
                    {num=1,xj=2,zt="icon2",point=5,r={p={{p6663=8,index=2}},lldj={{j1=5,index=1}},drt={{p1=20,index=3}}}},
                    {num=2,xj=2,zt="icon2",point=10,r={p={{p6663=8,index=2}},lldj={{j1=10,index=1}},drt={{p1=20,index=3}}}},
                    {num=3,xj=2,zt="icon2",point=15,r={p={{p6663=8,index=2}},lldj={{j1=15,index=1}},drt={{p1=20,index=3}}}},
                    {num=5,xj=3,zt="icon2",point=20,r={p={{p6663=10,index=2}},lldj={{j1=20,index=1}},drt={{p1=30,index=3}}}},
                    {num=8,xj=3,zt="icon2",point=25,r={p={{p6663=15,index=2}},lldj={{j1=25,index=1}},drt={{p1=30,index=3}}}},
                    {num=10,xj=3,zt="icon2",point=30,r={p={{p6663=18,index=2}},lldj={{j1=30,index=1}},drt={{p1=30,index=3}}}},
                    {num=15,xj=4,zt="icon2",point=35,r={p={{p6663=20,index=2}},lldj={{j1=35,index=1}},drt={{p1=50,index=3}}}},
                    {num=20,xj=4,zt="icon2",point=40,r={p={{p6663=20,index=2}},lldj={{j1=40,index=1}},drt={{p1=50,index=3}}}},
                    {num=25,xj=4,zt="icon2",point=45,r={p={{p6663=22,index=2}},lldj={{j1=45,index=1}},drt={{p1=50,index=3}}}},
                    {num=30,xj=4,zt="icon2",point=50,r={p={{p6663=22,index=2}},lldj={{j1=50,index=1}},drt={{p1=50,index=3}}}},
                },
                lt3={
                    {num=1,xj=3,zt="icon3",point=20,r={p={{p6663=12,index=2}},lldj={{j1=20,index=1}},drt={{p1=40,index=3}}}},
                    {num=2,xj=3,zt="icon3",point=20,r={p={{p6663=12,index=2}},lldj={{j1=20,index=1}},drt={{p1=40,index=3}}}},
                    {num=3,xj=4,zt="icon3",point=20,r={p={{p6663=12,index=2}},lldj={{j1=20,index=1}},drt={{p1=40,index=3}}}},
                    {num=5,xj=4,zt="icon3",point=40,r={p={{p6663=18,index=2}},lldj={{j1=40,index=1}},drt={{p1=40,index=3}}}},
                    {num=8,xj=5,zt="icon3",point=60,r={p={{p6663=22,index=2}},lldj={{j1=60,index=1}},drt={{p1=50,index=3}}}},
                    {num=10,xj=5,zt="icon3",point=40,r={p={{p6663=30,index=2}},lldj={{j1=40,index=1}},drt={{p1=50,index=3}}}},
                },
                lt4={
                    {num=1,xj=5,zt="icon4",point=100,r={p={{p6663=15,index=2}},lldj={{j1=100,index=1}},drt={{p1=125,index=3}}}},
                    {num=2,xj=5,zt="icon4",point=100,r={p={{p6663=15,index=2}},lldj={{j1=100,index=1}},drt={{p1=125,index=3}}}},
                    {num=3,xj=5,zt="icon4",point=100,r={p={{p6663=15,index=2}},lldj={{j1=100,index=1}},drt={{p1=125,index=3}}}},
                    {num=4,xj=5,zt="icon4",point=100,r={p={{p6663=15,index=2}},lldj={{j1=100,index=1}},drt={{p1=125,index=3}}}},
                    {num=6,xj=5,zt="icon4",point=100,r={p={{p6663=30,index=2}},lldj={{j1=100,index=1}},drt={{p1=350,index=3}}}},
                    {num=8,xj=5,zt="icon4",point=100,r={p={{p6663=30,index=2}},lldj={{j1=100,index=1}},drt={{p1=350,index=3}}}},
                    {num=10,xj=5,zt="icon4",point=100,r={p={{p6663=30,index=2}},lldj={{j1=100,index=1}},drt={{p1=350,index=3}}}},
                },
            },
            [3]={
                lt1={
                    {num=1,xj=1,zt="icon1",point=5,r={p={{p6663=8,index=2},{p5935=1,index=3}},lldj={{j1=5,index=1}}}},
                    {num=3,xj=1,zt="icon1",point=10,r={p={{p6663=8,index=2},{p5935=1,index=3}},lldj={{j1=10,index=1}}}},
                    {num=5,xj=1,zt="icon1",point=15,r={p={{p6663=8,index=2},{p5935=1,index=3}},lldj={{j1=15,index=1}}}},
                    {num=10,xj=2,zt="icon1",point=20,r={p={{p6663=10,index=2},{p5935=1,index=3},{p6065=2,index=4}},lldj={{j1=20,index=1}}}},
                    {num=15,xj=2,zt="icon1",point=25,r={p={{p6663=15,index=2},{p5935=1,index=3},{p6065=2,index=4}},lldj={{j1=25,index=1}}}},
                    {num=20,xj=2,zt="icon1",point=30,r={p={{p6663=18,index=2},{p5935=1,index=3},{p6065=2,index=4}},lldj={{j1=30,index=1}}}},
                    {num=25,xj=3,zt="icon1",point=35,r={p={{p6663=20,index=2},{p5954=1,index=3},{p6065=3,index=4}},lldj={{j1=35,index=1}}}},
                    {num=30,xj=3,zt="icon1",point=40,r={p={{p6663=20,index=2},{p5954=1,index=3},{p6065=4,index=4}},lldj={{j1=40,index=1}}}},
                    {num=40,xj=3,zt="icon1",point=45,r={p={{p6663=22,index=2},{p5954=1,index=3},{p6065=5,index=4}},lldj={{j1=45,index=1}}}},
                    {num=50,xj=3,zt="icon1",point=50,r={p={{p6663=22,index=2},{p5954=1,index=3},{p6065=5,index=4}},lldj={{j1=50,index=1}}}},
                },
                lt2={
                    {num=1,xj=2,zt="icon2",point=5,r={p={{p6663=8,index=2},{p5935=1,index=3}},lldj={{j1=5,index=1}}}},
                    {num=2,xj=2,zt="icon2",point=10,r={p={{p6663=8,index=2},{p5935=1,index=3}},lldj={{j1=10,index=1}}}},
                    {num=3,xj=2,zt="icon2",point=15,r={p={{p6663=8,index=2},{p5935=1,index=3}},lldj={{j1=15,index=1}}}},
                    {num=5,xj=3,zt="icon2",point=20,r={p={{p6663=10,index=2},{p5935=1,index=3},{p6065=2,index=4}},lldj={{j1=20,index=1}}}},
                    {num=8,xj=3,zt="icon2",point=25,r={p={{p6663=15,index=2},{p5935=1,index=3},{p6065=2,index=4}},lldj={{j1=25,index=1}}}},
                    {num=10,xj=3,zt="icon2",point=30,r={p={{p6663=18,index=2},{p5935=1,index=3},{p6065=2,index=4}},lldj={{j1=30,index=1}}}},
                    {num=15,xj=4,zt="icon2",point=35,r={p={{p6663=20,index=2},{p5954=1,index=3},{p6065=3,index=4}},lldj={{j1=35,index=1}}}},
                    {num=20,xj=4,zt="icon2",point=40,r={p={{p6663=20,index=2},{p5954=1,index=3},{p6065=4,index=4}},lldj={{j1=40,index=1}}}},
                    {num=25,xj=4,zt="icon2",point=45,r={p={{p6663=22,index=2},{p5954=1,index=3},{p6065=5,index=4}},lldj={{j1=45,index=1}}}},
                    {num=30,xj=4,zt="icon2",point=50,r={p={{p6663=22,index=2},{p5954=1,index=3},{p6065=5,index=4}},lldj={{j1=50,index=1}}}},
                },
                lt3={
                    {num=1,xj=3,zt="icon3",point=20,r={p={{p6663=12,index=2},{p5935=1,index=3},{p6065=2,index=4}},lldj={{j1=20,index=1}}}},
                    {num=2,xj=3,zt="icon3",point=20,r={p={{p6663=12,index=2},{p5935=1,index=3},{p6065=3,index=4}},lldj={{j1=20,index=1}}}},
                    {num=3,xj=4,zt="icon3",point=20,r={p={{p6663=12,index=2},{p5935=1,index=3},{p6065=4,index=4}},lldj={{j1=20,index=1}}}},
                    {num=5,xj=4,zt="icon3",point=40,r={p={{p6663=18,index=2},{p5954=1,index=3},{p6065=5,index=4}},lldj={{j1=40,index=1}}}},
                    {num=8,xj=5,zt="icon3",point=60,r={p={{p6663=22,index=2},{p5954=1,index=3},{p6065=5,index=4}},lldj={{j1=60,index=1}}}},
                    {num=10,xj=5,zt="icon3",point=40,r={p={{p6663=30,index=2},{p5954=2,index=3},{p6065=5,index=4}},lldj={{j1=40,index=1}}}},
                },
                lt4={
                    {num=1,xj=5,zt="icon4",point=100,r={p={{p6663=15,index=2},{p5955=5,index=3}},lldj={{j1=100,index=1}}}},
                    {num=2,xj=5,zt="icon4",point=100,r={p={{p6663=15,index=2},{p5953=5,index=3}},lldj={{j1=100,index=1}}}},
                    {num=3,xj=5,zt="icon4",point=100,r={p={{p6663=15,index=2},{p5953=5,index=3}},lldj={{j1=100,index=1}}}},
                    {num=4,xj=5,zt="icon4",point=100,r={p={{p6663=15,index=2},{p5953=5,index=3}},lldj={{j1=100,index=1}}}},
                    {num=6,xj=5,zt="icon4",point=100,r={p={{p6663=30,index=2},{p5861=10,index=3}},lldj={{j1=100,index=1}}}},
                    {num=8,xj=5,zt="icon4",point=100,r={p={{p6663=30,index=2},{p5861=10,index=3}},lldj={{j1=100,index=1}}}},
                    {num=10,xj=5,zt="icon4",point=100,r={p={{p6663=30,index=2},{p5861=10,index=3}},lldj={{j1=100,index=1}}}},
                },
            },
        },
        --进度奖励
        -- mb : 目标积分
        -- id : buff
        -- value : 加成值（百分比）
        -- zs : 是否展示首个道具
        -- r : 奖励
        jd={
            [1]={
                {mb=100,id="dmg",value=0.05,zs=0,r={p={{p6663=30,index=1}},me={{pcost=20,index=2},{p1=40,index=3}},lldj={{b1=1,index=4}}}},
                {mb=200,id="dmg",value=0.06,zs=0,r={p={{p6663=40,index=1},{p8011=5,index=2}},me={{pcost=20,index=3},{p1=50,index=4}},lldj={{b2=1,index=5}}}},
                {mb=350,id="dmg",value=0.07,zs=1,r={p={{p6663=55,index=2},{p8011=5,index=3}},lldj={{p1=1,index=1},{b3=1,index=6}},me={{pcost=30,index=4},{p1=70,index=5}}}},
                {mb=500,id="dmg",value=0.08,zs=1,r={p={{p6663=70,index=2},{p8011=10,index=3}},lldj={{p2=1,index=1},{b4=1,index=6}},me={{pcost=40,index=4},{p1=85,index=5}}}},
                {mb=750,id="dmg",value=0.09,zs=1,r={p={{p6663=100,index=2},{p8011=10,index=3}},lldj={{p3=1,index=1},{b5=1,index=6}},me={{pcost=50,index=4},{p1=140,index=5}}}},
                {mb=1000,id="dmg",value=0.1,zs=1,r={p={{p8595=1,index=1},{p6663=120,index=3},{p8011=20,index=4}},lldj={{p4=1,index=2},{b6=1,index=7}},me={{pcost=60,index=5},{p1=150,index=6}}}},
            },
            [2]={
                {mb=100,id="dmg_reduce",value=0.05,zs=0,r={p={{p6663=30,index=1},{p7408=1,index=2}},drt={{p1=200,index=3}},lldj={{b7=1,index=4}}}},
                {mb=200,id="dmg_reduce",value=0.06,zs=0,r={p={{p6663=40,index=1},{p8011=5,index=2},{p7409=1,index=3}},drt={{p1=250,index=4}},lldj={{b8=1,index=5}}}},
                {mb=350,id="dmg_reduce",value=0.07,zs=1,r={p={{p6663=55,index=2},{p8011=5,index=3},{p7409=2,index=4}},lldj={{p1=1,index=1},{b9=1,index=6}},drt={{p1=300,index=5}}}},
                {mb=500,id="dmg_reduce",value=0.08,zs=1,r={p={{p6663=70,index=2},{p8011=10,index=3},{p7409=2,index=4}},lldj={{p2=1,index=1},{b10=1,index=6}},drt={{p1=350,index=5}}}},
                {mb=750,id="dmg_reduce",value=0.09,zs=1,r={p={{p6663=100,index=2},{p8011=10,index=3},{p7410=1,index=4}},lldj={{p3=1,index=1},{b11=1,index=6}},drt={{p1=400,index=5}}}},
                {mb=1000,id="dmg_reduce",value=0.1,zs=1,r={p={{p8598=1,index=1},{p6663=120,index=3},{p8011=20,index=4},{p7410=2,index=5}},lldj={{p4=1,index=2},{b12=1,index=7}},drt={{p1=500,index=6}}}},
            },
            [3]={
                {mb=100,zs=0,r={p={{p6663=30,index=1},{p6066=50,index=2},{p6331=5,index=3}}}},
                {mb=200,zs=0,r={p={{p6663=40,index=1},{p5955=10,index=2},{p8011=10,index=3},{p6066=60,index=4},{p6331=5,index=5}}}},
                {mb=350,zs=1,r={p={{p6663=55,index=2},{p5953=10,index=3},{p8011=10,index=4},{p6066=70,index=5},{p6333=10,index=6}},lldj={{p1=1,index=1}}}},
                {mb=500,zs=1,r={p={{p6663=70,index=2},{p5861=15,index=3},{p8011=20,index=4},{p6066=80,index=5},{p6333=10,index=6}},lldj={{p2=1,index=1}}}},
                {mb=750,zs=1,r={p={{p6663=100,index=2},{p5861=20,index=3},{p8011=20,index=4},{p6066=90,index=5},{p6333=15,index=6}},lldj={{p3=1,index=1}}}},
                {mb=1000,zs=1,r={p={{p6663=120,index=2},{p5861=25,index=3},{p8011=40,index=4},{p6066=100,index=5},{p6333=20,index=6}},lldj={{p4=1,index=1}}}},
            },
        },
        --前端buff参数展示输出
        itemValueTb={
            b100={0,0},
            b200={0,0},
            b1={1,0.05},
            b2={2,0.06},
            b3={3,0.07},
            b4={4,0.08},
            b5={5,0.09},
            b6={6,0.1},
            b7={1,0.05},
            b8={2,0.06},
            b9={3,0.07},
            b10={4,0.08},
            b11={5,0.09},
            b12={6,0.1},
            p1={cn={8,7},gem={8,1},na={2,1}},
            p2={cn={11,10},gem={2,9},na={3,2}},
            p3={cn={14,13},gem={3,7},na={4,3}},
            p4={cn={17,16},gem={4,3},na={5,4}},
        },
        
        --竞技场排行榜奖励(51及51名后的玩家均为统一档奖励）
        -- mc : 名次
        -- r : 奖励
        pre={
            [1]={
                {mc={1,1},r={p={{p6663=1400,index=1},{p8594=1,index=2},{p419=5,index=3},{p6620=5,index=4}},me={{c0000=5,index=5},{scost=100,index=6}}}},
                {mc={2,3},r={p={{p6663=1200,index=1},{p8594=1,index=2},{p419=3,index=3},{p6620=3,index=4}},me={{c0000=4,index=5},{scost=90,index=6}}}},
                {mc={4,5},r={p={{p6663=1170,index=1},{p8594=1,index=2},{p419=2,index=3},{p6620=1,index=4}},me={{c0000=2,index=5},{scost=80,index=6}}}},
                {mc={6,10},r={p={{p6663=980,index=1},{p419=1,index=2}},me={{c0000=1,index=3},{scost=70,index=4}}}},
                {mc={11,20},r={p={{p6663=700,index=1},{p6480=1,index=2}},me={{scost=60,index=3}}}},
                {mc={21,30},r={p={{p6663=560,index=1},{p418=3,index=2}},me={{scost=50,index=3}}}},
                {mc={31,50},r={p={{p6663=420,index=1},{p418=1,index=2}},me={{scost=40,index=3}}}},
                {mc={51,100},r={p={{p6663=336,index=1}},me={{scost=30,index=2}}}},
                {mc={101,200},r={p={{p6663=280,index=1}},me={{scost=20,index=2}}}},
                {mc={201,999999},r={p={{p6663=140,index=1}},me={{scost=10,index=2}}}},
            },
            [2]={
                {mc={1,1},r={p={{p6663=1400,index=1},{p8597=1,index=2},{p419=5,index=3},{p6620=5,index=4},{p7411=3,index=5}},drt={{p1=2000,index=6}}}},
                {mc={2,3},r={p={{p6663=1200,index=1},{p8597=1,index=2},{p419=3,index=3},{p6620=3,index=4},{p7411=2,index=5}},drt={{p1=1600,index=6}}}},
                {mc={4,5},r={p={{p6663=1170,index=1},{p8597=1,index=2},{p419=2,index=3},{p6620=1,index=4},{p7411=2,index=5}},drt={{p1=1400,index=6}}}},
                {mc={6,10},r={p={{p6663=980,index=1},{p419=1,index=2},{p7411=1,index=3}},drt={{p1=1200,index=4}}}},
                {mc={11,20},r={p={{p6663=700,index=1},{p6480=1,index=2},{p7411=1,index=3}},drt={{p1=1000,index=4}}}},
                {mc={21,30},r={p={{p6663=560,index=1},{p418=3,index=2},{p7411=1,index=3}},drt={{p1=800,index=4}}}},
                {mc={31,50},r={p={{p6663=420,index=1},{p418=1,index=2},{p7411=1,index=3}},drt={{p1=700,index=4}}}},
                {mc={51,100},r={p={{p6663=336,index=1}},drt={{p1=600,index=2}}}},
                {mc={101,200},r={p={{p6663=280,index=1}},drt={{p1=500,index=2}}}},
                {mc={201,999999},r={p={{p6663=140,index=1}},drt={{p1=400,index=2}}}},
            },
            [3]={
                {mc={1,1},r={p={{p6663=1400,index=1},{p6620=5,index=2},{p8010=100,index=3},{p7411=4,index=4}},me={{c0000=5,index=5},{scost=100,index=6}}}},
                {mc={2,3},r={p={{p6663=1200,index=1},{p6620=3,index=2},{p8010=80,index=3},{p7411=3,index=4}},me={{c0000=4,index=5},{scost=90,index=6}}}},
                {mc={4,5},r={p={{p6663=1170,index=1},{p6620=1,index=2},{p8010=60,index=3},{p7411=2,index=4}},me={{c0000=2,index=5},{scost=80,index=6}}}},
                {mc={6,10},r={p={{p6663=980,index=1},{p8010=40,index=2},{p7411=1,index=3}},me={{c0000=1,index=4},{scost=70,index=5}}}},
                {mc={11,20},r={p={{p6663=700,index=1},{p8010=30,index=2},{p7411=1,index=3}},me={{scost=60,index=4}}}},
                {mc={21,50},r={p={{p6663=560,index=1},{p8010=20,index=2},{p7411=1,index=3}},me={{scost=50,index=4}}}},
                {mc={51,100},r={p={{p6663=420,index=1},{p8010=10,index=2},{p7411=1,index=3}},me={{scost=40,index=4}}}},
                {mc={101,200},r={p={{p6663=336,index=1},{p7411=1,index=2}},me={{scost=30,index=3}}}},
                {mc={201,500},r={p={{p6663=280,index=1},{p7411=1,index=2}},me={{scost=20,index=3}}}},
                {mc={501,999999},r={p={{p6663=140,index=1},{p7411=1,index=2}},me={{scost=10,index=3}}}},
            },
        },
        --礼包(jf-任务积分到达num分,前端显示折扣数为后RMB/折扣前RMB）
        -- index : 
        -- chargeTypeCN : 国内购买方式（1=直购，2=消耗钻石）
        -- chargeCN : 国内档位
        -- chargeTypeGEM : 德国购买方式（1=直购，2=消耗钻石）
        -- chargeGEM : 德国档位
        -- chargeTypeNA : 北美购买方式
        -- chargeNA : 北美档位
        -- max : 限购次数
        -- enum : 拥有折扣次数（0-不展示，1-展示；6号宝箱固定展示宝箱内首个道具）
        -- tj : 任务参数（折扣卷获取条件）
        -- value : 任务参数
        -- pool : 定制池
        -- poolG : 定制池（德国）
        -- poolN : 定制池（北美）
        th={
            [1]={
                {index=1,chargeTypeCN=1,chargeCN={8,7},chargeTypeGEM=1,chargeGEM={8,1},chargeTypeNA=1,chargeNA={2,1},max=3,enum=1,tj="jf",value=350,pool={1,2},poolG={15,16},poolN={15,16}},
                {index=2,chargeTypeCN=1,chargeCN={11,10},chargeTypeGEM=1,chargeGEM={2,9},chargeTypeNA=1,chargeNA={3,2},max=3,enum=1,tj="jf",value=500,pool={3,4,5},poolG={3,4,5},poolN={3,4,5}},
                {index=3,chargeTypeCN=1,chargeCN={14,13},chargeTypeGEM=1,chargeGEM={3,7},chargeTypeNA=1,chargeNA={4,3},max=3,enum=1,tj="jf",value=750,pool={6,7,8},poolG={6,7,8},poolN={6,7,8}},
                {index=4,chargeTypeCN=1,chargeCN={17,16},chargeTypeGEM=1,chargeGEM={4,3},chargeTypeNA=1,chargeNA={5,4},max=3,enum=1,tj="jf",value=1000,pool={9,10,11},poolG={9,10,11},poolN={9,10,11}},
                {index=5,chargeTypeCN=1,chargeCN={21},chargeTypeGEM=1,chargeGEM={6},chargeTypeNA=1,chargeNA={7},max=2,enum=0,pool={12,13,14},poolG={12,13,14},poolN={12,13,14}},
            },
            [2]={
                {index=1,chargeTypeCN=1,chargeCN={8,7},chargeTypeGEM=1,chargeGEM={8,1},chargeTypeNA=1,chargeNA={2,1},max=3,enum=1,tj="jf",value=350,pool={17,18},poolG={31,32},poolN={31,32}},
                {index=2,chargeTypeCN=1,chargeCN={11,10},chargeTypeGEM=1,chargeGEM={2,9},chargeTypeNA=1,chargeNA={3,2},max=3,enum=1,tj="jf",value=500,pool={19,20,21},poolG={19,20,21},poolN={19,20,21}},
                {index=3,chargeTypeCN=1,chargeCN={14,13},chargeTypeGEM=1,chargeGEM={3,7},chargeTypeNA=1,chargeNA={4,3},max=3,enum=1,tj="jf",value=750,pool={22,23,24},poolG={22,23,24},poolN={22,23,24}},
                {index=4,chargeTypeCN=1,chargeCN={17,16},chargeTypeGEM=1,chargeGEM={4,3},chargeTypeNA=1,chargeNA={5,4},max=3,enum=1,tj="jf",value=1000,pool={25,26,27},poolG={25,26,27},poolN={25,26,27}},
                {index=5,chargeTypeCN=1,chargeCN={21},chargeTypeGEM=1,chargeGEM={6},chargeTypeNA=1,chargeNA={7},max=2,enum=0,pool={28,29,30},poolG={28,29,30},poolN={28,29,30}},
            },
            [3]={
                {index=1,chargeTypeCN=1,chargeCN={8,7},chargeTypeGEM=1,chargeGEM={8,1},chargeTypeNA=1,chargeNA={2,1},max=3,enum=1,tj="jf",value=350,pool={33,34},poolG={47,48},poolN={47,48}},
                {index=2,chargeTypeCN=1,chargeCN={11,10},chargeTypeGEM=1,chargeGEM={2,9},chargeTypeNA=1,chargeNA={3,2},max=3,enum=1,tj="jf",value=500,pool={35,36,37},poolG={35,36,37},poolN={35,36,37}},
                {index=3,chargeTypeCN=1,chargeCN={14,13},chargeTypeGEM=1,chargeGEM={3,7},chargeTypeNA=1,chargeNA={4,3},max=3,enum=1,tj="jf",value=750,pool={38,39,40},poolG={38,39,40},poolN={38,39,40}},
                {index=4,chargeTypeCN=1,chargeCN={17,16},chargeTypeGEM=1,chargeGEM={4,3},chargeTypeNA=1,chargeNA={5,4},max=3,enum=1,tj="jf",value=1000,pool={41,42,43},poolG={41,42,43},poolN={41,42,43}},
                {index=5,chargeTypeCN=1,chargeCN={21},chargeTypeGEM=1,chargeGEM={6},chargeTypeNA=1,chargeNA={7},max=2,enum=0,pool={44,45,46},poolG={44,45,46},poolN={44,45,46}},
            },
        },
        --礼包定制池
        -- num : 可选道具数量
        -- res : 是否可重复选择(0-否，1-是)
        -- prop : 选择内容
        pool1={
            [1]={num=1,res=0,prop={p={{p5955=10,index=1},{p6961=2,index=2}}}},
            [2]={num=1,res=0,prop={me={{scost=3,index=1},{pcost=15,index=2}}}},
            [3]={num=1,res=0,prop={p={{p5955=25,index=1},{p6961=5,index=2}}}},
            [4]={num=1,res=0,prop={p={{p3403=2,index=1},{p3408=2,index=2},{p3413=2,index=3},{p6362=2,index=4}}}},
            [5]={num=1,res=0,prop={me={{scost=7,index=1},{pcost=33,index=2}}}},
            [6]={num=1,res=0,prop={p={{p5955=55,index=1},{p6961=12,index=2}}}},
            [7]={num=1,res=0,prop={p={{p3403=10,index=1},{p3408=10,index=2},{p3413=10,index=3},{p6362=10,index=4}}}},
            [8]={num=1,res=0,prop={me={{scost=27,index=1},{pcost=135,index=2}}}},
            [9]={num=1,res=0,prop={p={{p5953=100,index=1},{p6961=30,index=2}}}},
            [10]={num=1,res=0,prop={p={{p3404=5,index=1},{p3409=5,index=2},{p3414=5,index=3},{p6363=5,index=4}}}},
            [11]={num=1,res=0,prop={me={{scost=50,index=1},{pcost=250,index=2}}}},
            [12]={num=1,res=0,prop={p={{p5861=180,index=1}},me={{c0000=10,index=2}}}},
            [13]={num=1,res=0,prop={p={{p3405=5,index=1},{p3410=5,index=2},{p3415=5,index=3},{p6364=5,index=4}}}},
            [14]={num=1,res=0,prop={me={{scost=250,index=1},{pcost=1250,index=2}}}},
            [15]={num=1,res=0,prop={p={{p5955=25,index=1},{p6961=5,index=2}}}},
            [16]={num=1,res=0,prop={me={{scost=6,index=1},{pcost=33,index=2}}}},
            [17]={num=1,res=0,prop={p={{p8081=1,index=1},{p8080=2,index=2}}}},
            [18]={num=1,res=0,prop={drt={{p4=1,index=1},{p1=90,index=2}}}},
            [19]={num=1,res=0,prop={p={{p5955=25,index=1},{p8082=1,index=2}}}},
            [20]={num=1,res=0,prop={p={{p3403=2,index=1},{p3408=2,index=2},{p3413=2,index=3},{p6362=2,index=4}}}},
            [21]={num=1,res=0,prop={drt={{p4=2,index=1},{p1=200,index=2}}}},
            [22]={num=1,res=0,prop={p={{p5955=55,index=1},{p8082=3,index=2}}}},
            [23]={num=1,res=0,prop={p={{p3403=10,index=1},{p3408=10,index=2},{p3413=10,index=3},{p6362=10,index=4}}}},
            [24]={num=1,res=0,prop={drt={{p4=5,index=1},{p1=500,index=2}}}},
            [25]={num=1,res=0,prop={p={{p5953=100,index=1},{p8083=4,index=2}}}},
            [26]={num=1,res=0,prop={p={{p3404=5,index=1},{p3409=5,index=2},{p3414=5,index=3},{p6363=5,index=4}}}},
            [27]={num=1,res=0,prop={drt={{p4=7,index=1},{p1=840,index=2}}}},
            [28]={num=1,res=0,prop={p={{p5861=180,index=1},{p8083=10,index=2}}}},
            [29]={num=1,res=0,prop={p={{p3405=5,index=1},{p3410=5,index=2},{p3415=5,index=3},{p6364=5,index=4}}}},
            [30]={num=1,res=0,prop={drt={{p4=25,index=1},{p1=3000,index=2}}}},
            [31]={num=1,res=0,prop={p={{p5955=18,index=1},{p8082=1,index=2}}}},
            [32]={num=1,res=0,prop={drt={{p4=2,index=1},{p1=250,index=2}}}},
            [33]={num=1,res=0,prop={p={{p5955=10,index=1},{p6961=2,index=2},{p8081=1,index=3},{p8080=2,index=4}}}},
            [34]={num=1,res=0,prop={me={{scost=3,index=1},{pcost=15,index=2}},drt={{p4=1,index=3},{p1=90,index=4}}}},
            [35]={num=1,res=0,prop={p={{p5955=25,index=1},{p6961=5,index=2},{p5955=25,index=3},{p8082=1,index=4}}}},
            [36]={num=1,res=0,prop={p={{p3403=2,index=1},{p3408=2,index=2},{p3413=2,index=3},{p6362=2,index=4}}}},
            [37]={num=1,res=0,prop={me={{scost=7,index=1},{pcost=33,index=2}},drt={{p4=2,index=3},{p1=200,index=4}}}},
            [38]={num=1,res=0,prop={p={{p5955=55,index=1},{p6961=12,index=2},{p5955=55,index=3},{p8082=3,index=4}}}},
            [39]={num=1,res=0,prop={p={{p3403=10,index=1},{p3408=10,index=2},{p3413=10,index=3},{p6362=10,index=4}}}},
            [40]={num=1,res=0,prop={me={{scost=27,index=1},{pcost=135,index=2}},drt={{p4=5,index=3},{p1=500,index=4}}}},
            [41]={num=1,res=0,prop={p={{p5953=100,index=1},{p6961=30,index=2},{p5953=100,index=3},{p8083=4,index=4}}}},
            [42]={num=1,res=0,prop={p={{p3404=5,index=1},{p3409=5,index=2},{p3414=5,index=3},{p6363=5,index=4}}}},
            [43]={num=1,res=0,prop={me={{scost=50,index=1},{pcost=250,index=2}},drt={{p4=7,index=3},{p1=840,index=4}}}},
            [44]={num=1,res=0,prop={p={{p5861=180,index=1},{p5861=180,index=3},{p8083=10,index=4}},me={{c0000=10,index=2}}}},
            [45]={num=1,res=0,prop={p={{p3405=5,index=1},{p3410=5,index=2},{p3415=5,index=3},{p6364=5,index=4}}}},
            [46]={num=1,res=0,prop={me={{scost=250,index=1},{pcost=1250,index=2}},drt={{p4=25,index=3},{p1=3000,index=4}}}},
            [47]={num=1,res=0,prop={p={{p5955=25,index=1},{p6961=5,index=2},{p5955=18,index=3},{p8082=1,index=4}}}},
            [48]={num=1,res=0,prop={me={{scost=6,index=1},{pcost=33,index=2}},drt={{p4=2,index=3},{p1=250,index=4}}}},
        },
        --兑换商店商品
        -- id : 
        -- type : 消耗类型（1-历练币，2-金币）
        -- dj : 消耗道具
        -- db : 价格
        -- max : 限购次数
        -- rank : 限购条件（积分排行榜名次在rank以内含rank，若没有排名限制，则填0）
        -- warTech : 解锁兑换需要天梯科技对应科技id（不填表示初始就存在，与天梯科技无关）
        -- r : 奖励
        -- 初级船坞武器碎片随机箱 : 尖端船坞武器碎片随机箱
        -- 0.55 : 1
        sp={
            {id=1,type=1,dj="p6663",db=999,max=3,rank=50,r={p={{p6618=1,index=1}}}},
            {id=2,type=1,dj="p6663",db=600,max=2,rank=100,r={p={{p8078=1,index=1}}}},
            {id=3,type=1,dj="p6663",db=600,max=2,rank=100,r={p={{p8077=2,index=1}}}},
            {id=4,type=1,dj="p6663",db=320,max=5,rank=100,r={me={{c0000=2,index=1}}}},
            {id=5,type=1,dj="p6663",db=200,max=10,rank=100,r={p={{p6961=10,index=1}}}},
            {id=6,type=1,dj="p6663",db=200,max=10,rank=100,r={p={{p8083=1,index=1}}}},
            {id=7,type=1,dj="p6663",db=380,max=5,rank=100,r={p={{p7157=1,index=1}}}},
            {id=8,type=1,dj="p6663",db=380,max=5,rank=200,r={p={{p7152=1,index=1}}}},
            {id=9,type=1,dj="p6663",db=200,max=5,rank=200,r={dmt={{p22=2000,index=1}}}},
            {id=10,type=1,dj="p6663",db=200,max=5,rank=200,r={formation={{p3=25,index=1}}}},
            {id=11,type=1,dj="p6663",db=150,max=10,rank=200,warTech="t2002",r={p={{p8010=5,index=1}}}},
            {id=12,type=1,dj="p6663",db=60,max=20,rank=200,warTech="t2002",r={p={{p8011=10,index=1}}}},
            {id=13,type=1,dj="p6663",db=99,max=1,rank=200,r={p={{p8596=1,index=1}}}},
            {id=14,type=1,dj="p6663",db=99,max=1,rank=200,r={p={{p8599=1,index=1}}}},
            {id=15,type=1,dj="p6663",db=100,max=10,rank=0,r={p={{p8082=1,index=1}}}},
            {id=16,type=1,dj="p6663",db=50,max=10,rank=0,r={p={{p8081=1,index=1}}}},
            {id=17,type=1,dj="p6663",db=20,max=10,rank=0,r={p={{p8080=1,index=1}}}},
            {id=18,type=1,dj="p6663",db=20,max=5,rank=0,r={p={{p7001=1,index=1}}}},
            {id=19,type=1,dj="p6663",db=20,max=5,rank=0,r={p={{p7013=1,index=1}}}},
            {id=20,type=1,dj="p6663",db=20,max=5,rank=0,r={p={{p7025=1,index=1}}}},
            {id=21,type=1,dj="p6663",db=20,max=100,rank=0,r={drt={{p1=100,index=1}}}},
            {id=22,type=1,dj="p6663",db=10,max=999,rank=0,r={formation={{p1=1200,index=1}}}},
            {id=23,type=1,dj="p6663",db=10,max=999,rank=0,r={dmt={{p1=200,index=1}}}},
        },
    },
    [12]={
        --备注
        --主题持续时间，活动开启时开始计算；主题任务持续时间、竞技场主题持续时间、竞技排行榜周期持续时间由该字段控制
        --主题持续时间到期后，活动主题刷新切换至一下主题，由生效系统切换时间字段控制切换至，最后一个主题持续至活动结束；主题刷新后，任务组及进度奖励更换，竞技场生效系统更换，竞技排行榜结算，挑战次数重置
        --积分找回持续时间，改字段只控制允许积分找回的时间段，不涉及奖励找回
        
        --活动类型
        _activeCfg=true,
        
        --活动排序id
        sortId=233,
        
        --活动类型
        type=1,
        
        --活动预告时间
        yg=86400,
        
        --活动开启天数
        kf=8,
        
        --是否可选择主题（1可选，0不可选）
        kx=1,
        
        --玩家参与等级限制
        lv=65,
        
        --积分排行榜积分限制（上榜门槛）
        Jk=1000,
        
        --竞技排行榜积分限制（上榜门槛）
        mk=1000,
        
        --兑换商店开启时间点（从活动开始时计算；商店开启时间点前，玩家仅可预览商店）
        skq=172800,
        
        --兑换商店兑换时间（秒，从兑换商店开启时计算；期间内玩家可自有兑换商品）
        dh=518400,
        
        --初始挑战次数
        tz=10,
        
        --每恢复一次挑战次数所需时间（秒）
        hf=7200,
        
        --购买挑战次数上限
        gm=-1,
        
        --单次购买挑战次数
        atz=5,
        
        --购买挑战次数价格
        mtz={100,300,500,800,1100,1500},
        
        --换一批CD时间（单位：秒）
        hyp=5,
        
        --带兵基数
        dbl=1000,
        
        --兑兵比例（1：x）填入值为x
        exchange=200,
        
        --可上阵最低等级战舰
        troopLevel=5.5,
        
        --单次匹配对手数量
        pp=5,
        
        --初始积分
        initScore=1000,
        
        --奖励预览
        -- zt : 主题
        -- r : 奖励
        yl={
            {zt={1},r={p={{p8735=0,index=1},{p8736=0,index=2},{p419=0,index=3},{p5652=0,index=4},{p6663=0,index=5},{p8010=0,index=6},{p8011=0,index=7}}}},
            {zt={2},r={p={{p8738=0,index=1},{p8739=0,index=2},{p419=0,index=3},{p5652=0,index=4},{p6663=0,index=5},{p7307=0,index=6},{p7310=0,index=7},{p7306=0,index=8}}}},
            {zt={3},r={p={{p5652=0,index=1},{p5861=0,index=2},{p6663=0,index=3},{p6065=0,index=4},{p8010=0,index=5},{p8011=0,index=6}}}},
        },
        --本期生效系统（1=海兵方阵，2=异星科技，3=异星武器+宝石，4=异星战略,5=组件，6=战争指挥部,7=超级装备+装备科技，8=指挥官徽章，9=战机系统，10=补给舰系统，11=配件，12=内政官，13=ai部队，14=将领（含副官），15=军装，16=飞艇,17=阵型，18=军营疗养所,19=战争传记，20=船坞改造厂，21星穹研究所，22战略中心）
        -- id : 生效系统
        -- r : 选择奖励
        ti={
            {id={21},r={p={{p8011=10,index=1}}}},
            {id={22},r={p={{p7311=5000,index=1}}}},
            {id={21,22},r={p={{p20=20,index=1}}}},
        },
        --任务排序（仅前端数据统计使用）
        rwg={
            [1]={"lt1","lt2","lt3","lt4"},
            [2]={"lt1","lt2","lt3","lt4"},
            [3]={"lt1","lt2","lt3","lt4"},
        },
        
        --历练任务（lt1=在本主题下挑战x次；lt2=在本主题下累计胜利x次；lt3=在本主题下连续胜利x次；lt4=在本主题下购买x次任意特惠礼包）
        -- num : 参数1
        -- value2 : 参数2（特殊任务会包含2个参数)
        -- xj : 推荐星级
        -- zt : 主题图（icon1-竞技场任务主题图，icon2-坦克兵种任务主题图，icon3-通用任务主题图，icon4-付费任务主题图）
        -- point : 积分
        -- r : 奖励
        rw={
            [1]={
                lt1={
                    {num=1,xj=1,zt="icon1",point=5,r={p={{p6663=8,index=2},{p8011=1,index=3}},lldj={{j1=5,index=1}}}},
                    {num=3,xj=1,zt="icon1",point=10,r={p={{p6663=8,index=2},{p8011=1,index=3}},lldj={{j1=10,index=1}}}},
                    {num=5,xj=1,zt="icon1",point=15,r={p={{p6663=8,index=2},{p8011=1,index=3}},lldj={{j1=15,index=1}}}},
                    {num=10,xj=2,zt="icon1",point=20,r={p={{p6663=10,index=2},{p8011=1,index=3}},lldj={{j1=20,index=1}}}},
                    {num=15,xj=2,zt="icon1",point=25,r={p={{p6663=15,index=2},{p8011=2,index=3}},lldj={{j1=25,index=1}}}},
                    {num=20,xj=2,zt="icon1",point=30,r={p={{p6663=18,index=2},{p8011=2,index=3}},lldj={{j1=30,index=1}}}},
                    {num=25,xj=3,zt="icon1",point=35,r={p={{p6663=20,index=2},{p8011=2,index=3}},lldj={{j1=35,index=1}}}},
                    {num=30,xj=3,zt="icon1",point=40,r={p={{p6663=20,index=2},{p8011=2,index=3}},lldj={{j1=40,index=1}}}},
                    {num=40,xj=3,zt="icon1",point=45,r={p={{p6663=22,index=2},{p8011=2,index=3}},lldj={{j1=45,index=1}}}},
                    {num=50,xj=3,zt="icon1",point=50,r={p={{p6663=22,index=2},{p8011=3,index=3}},lldj={{j1=50,index=1}}}},
                },
                lt2={
                    {num=1,xj=2,zt="icon2",point=5,r={p={{p6663=8,index=2},{p8011=1,index=3}},lldj={{j1=5,index=1}}}},
                    {num=2,xj=2,zt="icon2",point=10,r={p={{p6663=8,index=2},{p8011=1,index=3}},lldj={{j1=10,index=1}}}},
                    {num=3,xj=2,zt="icon2",point=15,r={p={{p6663=8,index=2},{p8011=1,index=3}},lldj={{j1=15,index=1}}}},
                    {num=5,xj=3,zt="icon2",point=20,r={p={{p6663=10,index=2},{p8011=1,index=3}},lldj={{j1=20,index=1}}}},
                    {num=8,xj=3,zt="icon2",point=25,r={p={{p6663=15,index=2},{p8011=2,index=3}},lldj={{j1=25,index=1}}}},
                    {num=10,xj=3,zt="icon2",point=30,r={p={{p6663=18,index=2},{p8011=2,index=3}},lldj={{j1=30,index=1}}}},
                    {num=15,xj=4,zt="icon2",point=35,r={p={{p6663=20,index=2},{p8011=2,index=3}},lldj={{j1=35,index=1}}}},
                    {num=20,xj=4,zt="icon2",point=40,r={p={{p6663=20,index=2},{p8011=2,index=3}},lldj={{j1=40,index=1}}}},
                    {num=25,xj=4,zt="icon2",point=45,r={p={{p6663=22,index=2},{p8011=2,index=3}},lldj={{j1=45,index=1}}}},
                    {num=30,xj=4,zt="icon2",point=50,r={p={{p6663=22,index=2},{p8011=3,index=3}},lldj={{j1=50,index=1}}}},
                },
                lt3={
                    {num=1,xj=3,zt="icon3",point=20,r={p={{p6663=12,index=2},{p8011=2,index=3}},lldj={{j1=20,index=1}}}},
                    {num=2,xj=3,zt="icon3",point=20,r={p={{p6663=12,index=2},{p8011=2,index=3}},lldj={{j1=20,index=1}}}},
                    {num=3,xj=4,zt="icon3",point=20,r={p={{p6663=12,index=2},{p8011=2,index=3}},lldj={{j1=20,index=1}}}},
                    {num=5,xj=4,zt="icon3",point=40,r={p={{p6663=18,index=2},{p8011=2,index=3}},lldj={{j1=40,index=1}}}},
                    {num=8,xj=5,zt="icon3",point=60,r={p={{p6663=22,index=2},{p8011=2,index=3}},lldj={{j1=60,index=1}}}},
                    {num=10,xj=5,zt="icon3",point=40,r={p={{p6663=30,index=2},{p8011=3,index=3}},lldj={{j1=40,index=1}}}},
                },
                lt4={
                    {num=1,xj=5,zt="icon4",point=100,r={p={{p6663=15,index=2},{p8010=1,index=3}},lldj={{j1=100,index=1}}}},
                    {num=2,xj=5,zt="icon4",point=100,r={p={{p6663=15,index=2},{p8010=1,index=3}},lldj={{j1=100,index=1}}}},
                    {num=3,xj=5,zt="icon4",point=100,r={p={{p6663=15,index=2},{p8010=1,index=3}},lldj={{j1=100,index=1}}}},
                    {num=4,xj=5,zt="icon4",point=100,r={p={{p6663=15,index=2},{p8010=1,index=3}},lldj={{j1=100,index=1}}}},
                    {num=6,xj=5,zt="icon4",point=100,r={p={{p6663=30,index=2},{p8010=3,index=3}},lldj={{j1=100,index=1}}}},
                    {num=8,xj=5,zt="icon4",point=100,r={p={{p6663=30,index=2},{p8010=3,index=3}},lldj={{j1=100,index=1}}}},
                    {num=10,xj=5,zt="icon4",point=100,r={p={{p6663=30,index=2},{p8010=3,index=3}},lldj={{j1=100,index=1}}}},
                },
            },
            [2]={
                lt1={
                    {num=1,xj=1,zt="icon1",point=5,r={p={{p6663=8,index=2},{p7311=400,index=3}},lldj={{j1=5,index=1}}}},
                    {num=3,xj=1,zt="icon1",point=10,r={p={{p6663=8,index=2},{p7311=400,index=3}},lldj={{j1=10,index=1}}}},
                    {num=5,xj=1,zt="icon1",point=15,r={p={{p6663=8,index=2},{p7311=400,index=3}},lldj={{j1=15,index=1}}}},
                    {num=10,xj=2,zt="icon1",point=20,r={p={{p6663=10,index=2},{p7311=500,index=3}},lldj={{j1=20,index=1}}}},
                    {num=15,xj=2,zt="icon1",point=25,r={p={{p6663=15,index=2},{p7311=500,index=3}},lldj={{j1=25,index=1}}}},
                    {num=20,xj=2,zt="icon1",point=30,r={p={{p6663=18,index=2},{p7311=500,index=3}},lldj={{j1=30,index=1}}}},
                    {num=25,xj=3,zt="icon1",point=35,r={p={{p6663=20,index=2},{p7311=800,index=3}},lldj={{j1=35,index=1}}}},
                    {num=30,xj=3,zt="icon1",point=40,r={p={{p6663=20,index=2},{p7311=800,index=3}},lldj={{j1=40,index=1}}}},
                    {num=40,xj=3,zt="icon1",point=45,r={p={{p6663=22,index=2},{p7311=800,index=3}},lldj={{j1=45,index=1}}}},
                    {num=50,xj=3,zt="icon1",point=50,r={p={{p6663=22,index=2},{p7311=800,index=3}},lldj={{j1=50,index=1}}}},
                },
                lt2={
                    {num=1,xj=2,zt="icon2",point=5,r={p={{p6663=8,index=2},{p7312=400,index=3}},lldj={{j1=5,index=1}}}},
                    {num=2,xj=2,zt="icon2",point=10,r={p={{p6663=8,index=2},{p7312=400,index=3}},lldj={{j1=10,index=1}}}},
                    {num=3,xj=2,zt="icon2",point=15,r={p={{p6663=8,index=2},{p7312=400,index=3}},lldj={{j1=15,index=1}}}},
                    {num=5,xj=3,zt="icon2",point=20,r={p={{p6663=10,index=2},{p7312=500,index=3}},lldj={{j1=20,index=1}}}},
                    {num=8,xj=3,zt="icon2",point=25,r={p={{p6663=15,index=2},{p7312=500,index=3}},lldj={{j1=25,index=1}}}},
                    {num=10,xj=3,zt="icon2",point=30,r={p={{p6663=18,index=2},{p7312=500,index=3}},lldj={{j1=30,index=1}}}},
                    {num=15,xj=4,zt="icon2",point=35,r={p={{p6663=20,index=2},{p7312=800,index=3}},lldj={{j1=35,index=1}}}},
                    {num=20,xj=4,zt="icon2",point=40,r={p={{p6663=20,index=2},{p7312=800,index=3}},lldj={{j1=40,index=1}}}},
                    {num=25,xj=4,zt="icon2",point=45,r={p={{p6663=22,index=2},{p7312=800,index=3}},lldj={{j1=45,index=1}}}},
                    {num=30,xj=4,zt="icon2",point=50,r={p={{p6663=22,index=2},{p7312=800,index=3}},lldj={{j1=50,index=1}}}},
                },
                lt3={
                    {num=1,xj=3,zt="icon3",point=20,r={p={{p6663=12,index=2},{p7312=700,index=3}},lldj={{j1=20,index=1}}}},
                    {num=2,xj=3,zt="icon3",point=20,r={p={{p6663=12,index=2},{p7312=700,index=3}},lldj={{j1=20,index=1}}}},
                    {num=3,xj=4,zt="icon3",point=20,r={p={{p6663=12,index=2},{p7312=700,index=3}},lldj={{j1=20,index=1}}}},
                    {num=5,xj=4,zt="icon3",point=40,r={p={{p6663=18,index=2},{p7312=700,index=3}},lldj={{j1=40,index=1}}}},
                    {num=8,xj=5,zt="icon3",point=60,r={p={{p6663=22,index=2},{p7312=800,index=3}},lldj={{j1=60,index=1}}}},
                    {num=10,xj=5,zt="icon3",point=40,r={p={{p6663=30,index=2},{p7312=900,index=3}},lldj={{j1=40,index=1}}}},
                },
                lt4={
                    {num=1,xj=5,zt="icon4",point=100,r={p={{p6663=15,index=2},{p7306=1,index=3}},lldj={{j1=100,index=1}}}},
                    {num=2,xj=5,zt="icon4",point=100,r={p={{p6663=15,index=2},{p7306=2,index=3}},lldj={{j1=100,index=1}}}},
                    {num=3,xj=5,zt="icon4",point=100,r={p={{p6663=15,index=2},{p7306=3,index=3}},lldj={{j1=100,index=1}}}},
                    {num=4,xj=5,zt="icon4",point=100,r={p={{p6663=15,index=2},{p7306=4,index=3}},lldj={{j1=100,index=1}}}},
                    {num=6,xj=5,zt="icon4",point=100,r={p={{p6663=30,index=2},{p7310=3,index=3}},lldj={{j1=100,index=1}}}},
                    {num=8,xj=5,zt="icon4",point=100,r={p={{p6663=30,index=2},{p7310=4,index=3}},lldj={{j1=100,index=1}}}},
                    {num=10,xj=5,zt="icon4",point=100,r={p={{p6663=30,index=2},{p7310=5,index=3}},lldj={{j1=100,index=1}}}},
                },
            },
            [3]={
                lt1={
                    {num=1,xj=1,zt="icon1",point=5,r={p={{p6663=8,index=2},{p5935=1,index=3}},lldj={{j1=5,index=1}}}},
                    {num=3,xj=1,zt="icon1",point=10,r={p={{p6663=8,index=2},{p5935=1,index=3}},lldj={{j1=10,index=1}}}},
                    {num=5,xj=1,zt="icon1",point=15,r={p={{p6663=8,index=2},{p5935=1,index=3}},lldj={{j1=15,index=1}}}},
                    {num=10,xj=2,zt="icon1",point=20,r={p={{p6663=10,index=2},{p5935=1,index=3},{p6065=2,index=4}},lldj={{j1=20,index=1}}}},
                    {num=15,xj=2,zt="icon1",point=25,r={p={{p6663=15,index=2},{p5935=1,index=3},{p6065=2,index=4}},lldj={{j1=25,index=1}}}},
                    {num=20,xj=2,zt="icon1",point=30,r={p={{p6663=18,index=2},{p5935=1,index=3},{p6065=2,index=4}},lldj={{j1=30,index=1}}}},
                    {num=25,xj=3,zt="icon1",point=35,r={p={{p6663=20,index=2},{p5954=1,index=3},{p6065=3,index=4}},lldj={{j1=35,index=1}}}},
                    {num=30,xj=3,zt="icon1",point=40,r={p={{p6663=20,index=2},{p5954=1,index=3},{p6065=4,index=4}},lldj={{j1=40,index=1}}}},
                    {num=40,xj=3,zt="icon1",point=45,r={p={{p6663=22,index=2},{p5954=1,index=3},{p6065=5,index=4}},lldj={{j1=45,index=1}}}},
                    {num=50,xj=3,zt="icon1",point=50,r={p={{p6663=22,index=2},{p5954=1,index=3},{p6065=5,index=4}},lldj={{j1=50,index=1}}}},
                },
                lt2={
                    {num=1,xj=2,zt="icon2",point=5,r={p={{p6663=8,index=2},{p5935=1,index=3}},lldj={{j1=5,index=1}}}},
                    {num=2,xj=2,zt="icon2",point=10,r={p={{p6663=8,index=2},{p5935=1,index=3}},lldj={{j1=10,index=1}}}},
                    {num=3,xj=2,zt="icon2",point=15,r={p={{p6663=8,index=2},{p5935=1,index=3}},lldj={{j1=15,index=1}}}},
                    {num=5,xj=3,zt="icon2",point=20,r={p={{p6663=10,index=2},{p5935=1,index=3},{p6065=2,index=4}},lldj={{j1=20,index=1}}}},
                    {num=8,xj=3,zt="icon2",point=25,r={p={{p6663=15,index=2},{p5935=1,index=3},{p6065=2,index=4}},lldj={{j1=25,index=1}}}},
                    {num=10,xj=3,zt="icon2",point=30,r={p={{p6663=18,index=2},{p5935=1,index=3},{p6065=2,index=4}},lldj={{j1=30,index=1}}}},
                    {num=15,xj=4,zt="icon2",point=35,r={p={{p6663=20,index=2},{p5954=1,index=3},{p6065=3,index=4}},lldj={{j1=35,index=1}}}},
                    {num=20,xj=4,zt="icon2",point=40,r={p={{p6663=20,index=2},{p5954=1,index=3},{p6065=4,index=4}},lldj={{j1=40,index=1}}}},
                    {num=25,xj=4,zt="icon2",point=45,r={p={{p6663=22,index=2},{p5954=1,index=3},{p6065=5,index=4}},lldj={{j1=45,index=1}}}},
                    {num=30,xj=4,zt="icon2",point=50,r={p={{p6663=22,index=2},{p5954=1,index=3},{p6065=5,index=4}},lldj={{j1=50,index=1}}}},
                },
                lt3={
                    {num=1,xj=3,zt="icon3",point=20,r={p={{p6663=12,index=2},{p5935=1,index=3},{p6065=2,index=4}},lldj={{j1=20,index=1}}}},
                    {num=2,xj=3,zt="icon3",point=20,r={p={{p6663=12,index=2},{p5935=1,index=3},{p6065=3,index=4}},lldj={{j1=20,index=1}}}},
                    {num=3,xj=4,zt="icon3",point=20,r={p={{p6663=12,index=2},{p5935=1,index=3},{p6065=4,index=4}},lldj={{j1=20,index=1}}}},
                    {num=5,xj=4,zt="icon3",point=40,r={p={{p6663=18,index=2},{p5954=1,index=3},{p6065=5,index=4}},lldj={{j1=40,index=1}}}},
                    {num=8,xj=5,zt="icon3",point=60,r={p={{p6663=22,index=2},{p5954=1,index=3},{p6065=5,index=4}},lldj={{j1=60,index=1}}}},
                    {num=10,xj=5,zt="icon3",point=40,r={p={{p6663=30,index=2},{p5954=2,index=3},{p6065=5,index=4}},lldj={{j1=40,index=1}}}},
                },
                lt4={
                    {num=1,xj=5,zt="icon4",point=100,r={p={{p6663=15,index=2},{p5955=5,index=3}},lldj={{j1=100,index=1}}}},
                    {num=2,xj=5,zt="icon4",point=100,r={p={{p6663=15,index=2},{p5953=5,index=3}},lldj={{j1=100,index=1}}}},
                    {num=3,xj=5,zt="icon4",point=100,r={p={{p6663=15,index=2},{p5953=5,index=3}},lldj={{j1=100,index=1}}}},
                    {num=4,xj=5,zt="icon4",point=100,r={p={{p6663=15,index=2},{p5953=5,index=3}},lldj={{j1=100,index=1}}}},
                    {num=6,xj=5,zt="icon4",point=100,r={p={{p6663=30,index=2},{p5861=10,index=3}},lldj={{j1=100,index=1}}}},
                    {num=8,xj=5,zt="icon4",point=100,r={p={{p6663=30,index=2},{p5861=10,index=3}},lldj={{j1=100,index=1}}}},
                    {num=10,xj=5,zt="icon4",point=100,r={p={{p6663=30,index=2},{p5861=10,index=3}},lldj={{j1=100,index=1}}}},
                },
            },
        },
        --进度奖励
        -- mb : 目标积分
        -- id : buff
        -- value : 加成值（百分比）
        -- zs : 是否展示首个道具
        -- r : 奖励
        jd={
            [1]={
                {mb=100,id="dmg",value=0.05,zs=0,r={p={{p6663=30,index=1},{p8011=2,index=2},{p8060=10,index=3}},lldj={{b1=1,index=4}}}},
                {mb=200,id="dmg",value=0.06,zs=0,r={p={{p6663=40,index=1},{p8011=5,index=2},{p8010=1,index=3},{p8060=15,index=4}},lldj={{b2=1,index=5}}}},
                {mb=350,id="dmg",value=0.07,zs=1,r={p={{p6663=55,index=2},{p8011=5,index=3},{p8010=2,index=4},{p8060=20,index=5}},lldj={{p1=1,index=1},{b3=1,index=6}}}},
                {mb=500,id="dmg",value=0.08,zs=1,r={p={{p6663=70,index=2},{p8011=10,index=3},{p8010=3,index=4},{p8060=25,index=5}},lldj={{p2=1,index=1},{b4=1,index=6}}}},
                {mb=750,id="dmg",value=0.09,zs=1,r={p={{p6663=100,index=2},{p8011=10,index=3},{p8010=4,index=4},{p8060=35,index=5}},lldj={{p3=1,index=1},{b5=1,index=6}}}},
                {mb=1000,id="dmg",value=0.1,zs=1,r={p={{p8736=1,index=1},{p6663=120,index=3},{p8011=20,index=4},{p8010=5,index=5},{p8060=50,index=6}},lldj={{p4=1,index=2},{b6=1,index=7}}}},
            },
            [2]={
                {mb=100,id="dmg_reduce",value=0.05,zs=0,r={p={{p6663=30,index=1},{p7310=1,index=2},{p7306=4,index=3}},lldj={{b7=1,index=4}}}},
                {mb=200,id="dmg_reduce",value=0.06,zs=0,r={p={{p6663=40,index=1},{p8011=5,index=2},{p7310=2,index=3},{p7306=5,index=4}},lldj={{b8=1,index=5}}}},
                {mb=350,id="dmg_reduce",value=0.07,zs=1,r={p={{p6663=55,index=2},{p8011=5,index=3},{p7310=4,index=4},{p7306=6,index=5}},lldj={{p1=1,index=1},{b9=1,index=6}}}},
                {mb=500,id="dmg_reduce",value=0.08,zs=1,r={p={{p6663=70,index=2},{p8011=10,index=3},{p7310=6,index=4},{p7306=7,index=5}},lldj={{p2=1,index=1},{b10=1,index=6}}}},
                {mb=750,id="dmg_reduce",value=0.09,zs=1,r={p={{p6663=100,index=2},{p8011=10,index=3},{p7310=8,index=4},{p7306=8,index=5}},lldj={{p3=1,index=1},{b11=1,index=6}}}},
                {mb=1000,id="dmg_reduce",value=0.1,zs=1,r={p={{p8739=1,index=1},{p6663=120,index=3},{p8011=20,index=4},{p7307=2,index=5},{p7310=8,index=6}},lldj={{p4=1,index=2},{b12=1,index=7}}}},
            },
            [3]={
                {mb=100,zs=0,r={p={{p6663=30,index=1},{p6066=50,index=2},{p6331=5,index=3}}}},
                {mb=200,zs=0,r={p={{p6663=40,index=1},{p5955=10,index=2},{p8011=10,index=3},{p6066=60,index=4},{p6331=5,index=5}}}},
                {mb=350,zs=1,r={p={{p6663=55,index=2},{p5953=10,index=3},{p8011=10,index=4},{p6066=70,index=5},{p6333=10,index=6}},lldj={{p1=1,index=1}}}},
                {mb=500,zs=1,r={p={{p6663=70,index=2},{p5861=15,index=3},{p8011=20,index=4},{p6066=80,index=5},{p6333=10,index=6}},lldj={{p2=1,index=1}}}},
                {mb=750,zs=1,r={p={{p6663=100,index=2},{p5861=20,index=3},{p8011=20,index=4},{p6066=90,index=5},{p6333=15,index=6}},lldj={{p3=1,index=1}}}},
                {mb=1000,zs=1,r={p={{p6663=120,index=2},{p5861=25,index=3},{p8011=40,index=4},{p6066=100,index=5},{p6333=20,index=6}},lldj={{p4=1,index=1}}}},
            },
        },
        --前端buff参数展示输出
        itemValueTb={
            b100={0,0},
            b200={0,0},
            b1={1,0.05},
            b2={2,0.06},
            b3={3,0.07},
            b4={4,0.08},
            b5={5,0.09},
            b6={6,0.1},
            b7={1,0.05},
            b8={2,0.06},
            b9={3,0.07},
            b10={4,0.08},
            b11={5,0.09},
            b12={6,0.1},
            p1={cn={8,7},gem={8,1},na={2,1}},
            p2={cn={11,10},gem={2,9},na={3,2}},
            p3={cn={14,13},gem={3,7},na={4,3}},
            p4={cn={17,16},gem={4,3},na={5,4}},
        },
        
        --竞技场排行榜奖励(51及51名后的玩家均为统一档奖励）
        -- mc : 名次
        -- r : 奖励
        pre={
            [1]={
                {mc={1,1},r={p={{p6663=1400,index=1},{p8735=1,index=2},{p419=5,index=3},{p5652=10,index=4},{p8010=10,index=5},{p8011=100,index=6}}}},
                {mc={2,3},r={p={{p6663=1200,index=1},{p8735=1,index=2},{p419=3,index=3},{p5652=8,index=4},{p8010=8,index=5},{p8011=90,index=6}}}},
                {mc={4,5},r={p={{p6663=1170,index=1},{p8735=1,index=2},{p419=2,index=3},{p5652=5,index=4},{p8010=6,index=5},{p8011=80,index=6}}}},
                {mc={6,10},r={p={{p6663=980,index=1},{p419=1,index=2},{p8010=4,index=3},{p8011=70,index=4}}}},
                {mc={11,20},r={p={{p6663=700,index=1},{p6480=1,index=2},{p8010=3,index=3},{p8011=60,index=4}}}},
                {mc={21,30},r={p={{p6663=560,index=1},{p418=3,index=2},{p8010=2,index=3},{p8011=50,index=4}}}},
                {mc={31,50},r={p={{p6663=420,index=1},{p418=1,index=2},{p8010=1,index=3},{p8011=40,index=4}}}},
                {mc={51,100},r={p={{p6663=336,index=1},{p8011=30,index=2}}}},
                {mc={101,200},r={p={{p6663=280,index=1},{p8011=20,index=2}}}},
                {mc={201,999999},r={p={{p6663=140,index=1},{p8011=10,index=2}}}},
            },
            [2]={
                {mc={1,1},r={p={{p6663=1400,index=1},{p8738=1,index=2},{p419=5,index=3},{p5652=10,index=4},{p7307=10,index=5},{p7310=30,index=6}}}},
                {mc={2,3},r={p={{p6663=1200,index=1},{p8738=1,index=2},{p419=3,index=3},{p5652=8,index=4},{p7307=8,index=5},{p7310=25,index=6}}}},
                {mc={4,5},r={p={{p6663=1170,index=1},{p8738=1,index=2},{p419=2,index=3},{p5652=5,index=4},{p7307=6,index=5},{p7310=20,index=6}}}},
                {mc={6,10},r={p={{p6663=980,index=1},{p419=1,index=2},{p7307=4,index=3},{p7310=15,index=4}}}},
                {mc={11,20},r={p={{p6663=700,index=1},{p6480=1,index=2},{p7307=3,index=3},{p7310=12,index=4}}}},
                {mc={21,30},r={p={{p6663=560,index=1},{p418=3,index=2},{p7307=2,index=3},{p7310=10,index=4}}}},
                {mc={31,50},r={p={{p6663=420,index=1},{p418=1,index=2},{p7307=1,index=3},{p7310=8,index=4}}}},
                {mc={51,100},r={p={{p6663=336,index=1},{p7310=6,index=2}}}},
                {mc={101,200},r={p={{p6663=280,index=1},{p7310=4,index=2}}}},
                {mc={201,999999},r={p={{p6663=140,index=1},{p7310=2,index=2}}}},
            },
            [3]={
                {mc={1,1},r={p={{p6663=1400,index=1},{p5652=10,index=2},{p8010=100,index=3},{p7307=10,index=4},{p7310=30,index=5},{p8011=100,index=6}}}},
                {mc={2,3},r={p={{p6663=1200,index=1},{p5652=8,index=2},{p8010=80,index=3},{p7307=8,index=4},{p7310=25,index=5},{p8011=90,index=6}}}},
                {mc={4,5},r={p={{p6663=1170,index=1},{p5652=5,index=2},{p8010=60,index=3},{p7307=6,index=4},{p7310=20,index=5},{p8011=80,index=6}}}},
                {mc={6,10},r={p={{p6663=980,index=1},{p8010=40,index=2},{p7307=4,index=3},{p7310=15,index=4},{p8011=70,index=5}}}},
                {mc={11,20},r={p={{p6663=700,index=1},{p8010=30,index=2},{p7307=3,index=3},{p7310=12,index=4},{p8011=60,index=5}}}},
                {mc={21,50},r={p={{p6663=560,index=1},{p8010=20,index=2},{p7307=2,index=3},{p7310=10,index=4},{p8011=50,index=5}}}},
                {mc={51,100},r={p={{p6663=420,index=1},{p8010=10,index=2},{p7307=1,index=3},{p7310=8,index=4},{p8011=40,index=5}}}},
                {mc={101,200},r={p={{p6663=336,index=1},{p7310=6,index=2},{p8011=40,index=3}}}},
                {mc={201,500},r={p={{p6663=280,index=1},{p7310=4,index=2},{p8011=30,index=3}}}},
                {mc={501,999999},r={p={{p6663=140,index=1},{p7310=2,index=2},{p8011=20,index=3}}}},
            },
        },
        --礼包(jf-任务积分到达num分,前端显示折扣数为后RMB/折扣前RMB）
        -- index : 
        -- chargeTypeCN : 国内购买方式（1=直购，2=消耗钻石）
        -- chargeCN : 国内档位
        -- chargeTypeGEM : 德国购买方式（1=直购，2=消耗钻石）
        -- chargeGEM : 德国档位
        -- chargeTypeNA : 北美购买方式
        -- chargeNA : 北美档位
        -- max : 限购次数
        -- enum : 拥有折扣次数（0-不展示，1-展示；6号宝箱固定展示宝箱内首个道具）
        -- tj : 任务参数（折扣卷获取条件）
        -- value : 任务参数
        -- pool : 定制池
        -- poolG : 定制池（德国）
        -- poolN : 定制池（北美）
        th={
            [1]={
                {index=1,chargeTypeCN=1,chargeCN={8,7},chargeTypeGEM=1,chargeGEM={8,1},chargeTypeNA=1,chargeNA={2,1},max=3,enum=1,tj="jf",value=350,pool={1,2},poolG={15,16},poolN={15,16}},
                {index=2,chargeTypeCN=1,chargeCN={11,10},chargeTypeGEM=1,chargeGEM={2,9},chargeTypeNA=1,chargeNA={3,2},max=3,enum=1,tj="jf",value=500,pool={3,4,5},poolG={3,4,5},poolN={3,4,5}},
                {index=3,chargeTypeCN=1,chargeCN={14,13},chargeTypeGEM=1,chargeGEM={3,7},chargeTypeNA=1,chargeNA={4,3},max=3,enum=1,tj="jf",value=750,pool={6,7,8},poolG={6,7,8},poolN={6,7,8}},
                {index=4,chargeTypeCN=1,chargeCN={17,16},chargeTypeGEM=1,chargeGEM={4,3},chargeTypeNA=1,chargeNA={5,4},max=3,enum=1,tj="jf",value=1000,pool={9,10,11},poolG={9,10,11},poolN={9,10,11}},
                {index=5,chargeTypeCN=1,chargeCN={21},chargeTypeGEM=1,chargeGEM={6},chargeTypeNA=1,chargeNA={7},max=2,enum=0,pool={12,13,14},poolG={12,13,14},poolN={12,13,14}},
            },
            [2]={
                {index=1,chargeTypeCN=1,chargeCN={8,7},chargeTypeGEM=1,chargeGEM={8,1},chargeTypeNA=1,chargeNA={2,1},max=3,enum=1,tj="jf",value=350,pool={17,18},poolG={31,32},poolN={31,32}},
                {index=2,chargeTypeCN=1,chargeCN={11,10},chargeTypeGEM=1,chargeGEM={2,9},chargeTypeNA=1,chargeNA={3,2},max=3,enum=1,tj="jf",value=500,pool={19,20,21},poolG={19,20,21},poolN={19,20,21}},
                {index=3,chargeTypeCN=1,chargeCN={14,13},chargeTypeGEM=1,chargeGEM={3,7},chargeTypeNA=1,chargeNA={4,3},max=3,enum=1,tj="jf",value=750,pool={22,23,24},poolG={22,23,24},poolN={22,23,24}},
                {index=4,chargeTypeCN=1,chargeCN={17,16},chargeTypeGEM=1,chargeGEM={4,3},chargeTypeNA=1,chargeNA={5,4},max=3,enum=1,tj="jf",value=1000,pool={25,26,27},poolG={25,26,27},poolN={25,26,27}},
                {index=5,chargeTypeCN=1,chargeCN={21},chargeTypeGEM=1,chargeGEM={6},chargeTypeNA=1,chargeNA={7},max=2,enum=0,pool={28,29,30},poolG={28,29,30},poolN={28,29,30}},
            },
            [3]={
                {index=1,chargeTypeCN=1,chargeCN={8,7},chargeTypeGEM=1,chargeGEM={8,1},chargeTypeNA=1,chargeNA={2,1},max=3,enum=1,tj="jf",value=350,pool={33,34},poolG={47,48},poolN={47,48}},
                {index=2,chargeTypeCN=1,chargeCN={11,10},chargeTypeGEM=1,chargeGEM={2,9},chargeTypeNA=1,chargeNA={3,2},max=3,enum=1,tj="jf",value=500,pool={35,36,37},poolG={35,36,37},poolN={35,36,37}},
                {index=3,chargeTypeCN=1,chargeCN={14,13},chargeTypeGEM=1,chargeGEM={3,7},chargeTypeNA=1,chargeNA={4,3},max=3,enum=1,tj="jf",value=750,pool={38,39,40},poolG={38,39,40},poolN={38,39,40}},
                {index=4,chargeTypeCN=1,chargeCN={17,16},chargeTypeGEM=1,chargeGEM={4,3},chargeTypeNA=1,chargeNA={5,4},max=3,enum=1,tj="jf",value=1000,pool={41,42,43},poolG={41,42,43},poolN={41,42,43}},
                {index=5,chargeTypeCN=1,chargeCN={21},chargeTypeGEM=1,chargeGEM={6},chargeTypeNA=1,chargeNA={7},max=2,enum=0,pool={44,45,46},poolG={44,45,46},poolN={44,45,46}},
            },
        },
        --礼包定制池
        -- num : 可选道具数量
        -- res : 是否可重复选择(0-否，1-是)
        -- prop : 选择内容
        pool1={
            [1]={num=1,res=0,prop={p={{p5955=10,index=1},{p8010=2,index=2}}}},
            [2]={num=1,res=0,prop={p={{p8060=2,index=1},{p8011=2,index=2}}}},
            [3]={num=1,res=0,prop={p={{p5955=25,index=1},{p8010=5,index=2}}}},
            [4]={num=1,res=0,prop={p={{p3403=2,index=1},{p3408=2,index=2},{p3413=2,index=3},{p6362=2,index=4}}}},
            [5]={num=1,res=0,prop={p={{p8060=5,index=1},{p8011=5,index=2}}}},
            [6]={num=1,res=0,prop={p={{p5955=55,index=1},{p8010=12,index=2}}}},
            [7]={num=1,res=0,prop={p={{p3403=10,index=1},{p3408=10,index=2},{p3413=10,index=3},{p6362=10,index=4}}}},
            [8]={num=1,res=0,prop={p={{p8060=20,index=1},{p8011=20,index=2}}}},
            [9]={num=1,res=0,prop={p={{p5953=100,index=1},{p8010=30,index=2}}}},
            [10]={num=1,res=0,prop={p={{p3404=5,index=1},{p3409=5,index=2},{p3414=5,index=3},{p6363=5,index=4}}}},
            [11]={num=1,res=0,prop={p={{p8060=40,index=1},{p8011=40,index=2}}}},
            [12]={num=1,res=0,prop={p={{p5861=180,index=1},{p8010=85,index=2}}}},
            [13]={num=1,res=0,prop={p={{p3405=5,index=1},{p3410=5,index=2},{p3415=5,index=3},{p6364=5,index=4}}}},
            [14]={num=1,res=0,prop={p={{p8060=200,index=1},{p8011=200,index=2}}}},
            [15]={num=1,res=0,prop={p={{p5955=25,index=1},{p8010=5,index=2}}}},
            [16]={num=1,res=0,prop={p={{p8060=5,index=1},{p8011=5,index=2}}}},
            [17]={num=1,res=0,prop={p={{p7310=1,index=1},{p7306=2,index=2}}}},
            [18]={num=1,res=0,prop={p={{p7311=1500,index=1},{p7312=1500,index=2}}}},
            [19]={num=1,res=0,prop={p={{p5955=25,index=1},{p7307=2,index=2}}}},
            [20]={num=1,res=0,prop={p={{p7310=2,index=1},{p3408=2,index=2},{p3413=2,index=3},{p6362=2,index=4}}}},
            [21]={num=1,res=0,prop={p={{p7311=3500,index=1},{p7312=3500,index=2},{p7306=4,index=3}}}},
            [22]={num=1,res=0,prop={p={{p5955=55,index=1},{p7307=5,index=2}}}},
            [23]={num=1,res=0,prop={p={{p7310=10,index=1},{p3408=10,index=2},{p3413=10,index=3},{p6362=10,index=4}}}},
            [24]={num=1,res=0,prop={p={{p7311=8500,index=1},{p7312=8500,index=2},{p7306=10,index=3}}}},
            [25]={num=1,res=0,prop={p={{p5953=100,index=1},{p7307=15,index=2}}}},
            [26]={num=1,res=0,prop={p={{p7310=25,index=1},{p3409=5,index=2},{p3414=5,index=3},{p6363=5,index=4}}}},
            [27]={num=1,res=0,prop={p={{p7311=14000,index=1},{p7312=14000,index=2},{p7306=18,index=3}}}},
            [28]={num=1,res=0,prop={p={{p5861=180,index=1},{p7307=40,index=2}}}},
            [29]={num=1,res=0,prop={p={{p7310=80,index=1},{p3410=5,index=2},{p3415=5,index=3},{p6364=5,index=4}}}},
            [30]={num=1,res=0,prop={p={{p7306=60,index=1},{p7311=50000,index=2},{p7312=50000,index=3}}}},
            [31]={num=1,res=0,prop={p={{p5955=18,index=1},{p7307=1,index=2}}}},
            [32]={num=1,res=0,prop={p={{p7310=2,index=1},{p7306=4,index=2}}}},
            [33]={num=1,res=0,prop={p={{p5955=10,index=1},{p8010=2,index=2},{p7310=1,index=3},{p7306=2,index=4}}}},
            [34]={num=1,res=0,prop={p={{p8060=2,index=1},{p8011=2,index=2},{p7311=1500,index=3},{p7312=1500,index=4}}}},
            [35]={num=1,res=0,prop={p={{p5955=25,index=1},{p8010=5,index=2},{p7307=2,index=3}}}},
            [36]={num=1,res=0,prop={p={{p3403=2,index=1},{p3408=2,index=2},{p3413=2,index=3},{p6362=2,index=4},{p7310=2,index=5}}}},
            [37]={num=1,res=0,prop={p={{p8060=5,index=1},{p8011=5,index=2},{p7311=3500,index=3},{p7312=3500,index=4},{p7306=4,index=5}}}},
            [38]={num=1,res=0,prop={p={{p5955=55,index=1},{p8010=12,index=2},{p7307=5,index=3}}}},
            [39]={num=1,res=0,prop={p={{p3403=10,index=1},{p3408=10,index=2},{p3413=10,index=3},{p6362=10,index=4},{p7310=10,index=5}}}},
            [40]={num=1,res=0,prop={p={{p8060=20,index=1},{p8011=20,index=2},{p7311=8500,index=3},{p7312=8500,index=4},{p7306=10,index=5}}}},
            [41]={num=1,res=0,prop={p={{p5953=100,index=1},{p8010=30,index=2},{p7307=15,index=3}}}},
            [42]={num=1,res=0,prop={p={{p3404=5,index=1},{p3409=5,index=2},{p3414=5,index=3},{p6363=5,index=4},{p7310=25,index=5}}}},
            [43]={num=1,res=0,prop={p={{p8060=40,index=1},{p8011=40,index=2},{p7311=14000,index=3},{p7312=14000,index=4},{p7306=18,index=5}}}},
            [44]={num=1,res=0,prop={p={{p5861=180,index=1},{p8010=85,index=2},{p7307=40,index=3}}}},
            [45]={num=1,res=0,prop={p={{p3405=5,index=1},{p3410=5,index=2},{p3415=5,index=3},{p6364=5,index=4},{p7310=80,index=5}}}},
            [46]={num=1,res=0,prop={p={{p8060=200,index=1},{p8011=200,index=2},{p7306=60,index=3},{p7311=50000,index=4},{p7312=50000,index=5}}}},
            [47]={num=1,res=0,prop={p={{p5955=25,index=1},{p8010=5,index=2},{p7307=2,index=3},{p7310=5,index=4}}}},
            [48]={num=1,res=0,prop={p={{p8060=5,index=1},{p8011=5,index=2},{p7306=2,index=3},{p7311=1650,index=4},{p7312=1650,index=5}}}},
        },
        --兑换商店商品
        -- id : 
        -- type : 消耗类型（1-历练币，2-金币）
        -- dj : 消耗道具
        -- db : 价格
        -- max : 限购次数
        -- rank : 限购条件（积分排行榜名次在rank以内含rank，若没有排名限制，则填0）
        -- warTech : 解锁兑换需要天梯科技对应科技id（不填表示初始就存在，与天梯科技无关）
        -- r : 奖励
        -- 初级船坞武器碎片随机箱 : 尖端船坞武器碎片随机箱
        -- 0.55 : 1
        sp={
            {id=1,type=1,dj="p6663",db=999,max=3,rank=50,r={p={{p6618=1,index=1}}}},
            {id=2,type=1,dj="p6663",db=600,max=2,rank=100,r={p={{p8078=1,index=1}}}},
            {id=3,type=1,dj="p6663",db=600,max=2,rank=100,r={p={{p8077=2,index=1}}}},
            {id=4,type=1,dj="p6663",db=200,max=5,rank=100,r={p={{p8060=20,index=1}}}},
            {id=5,type=1,dj="p6663",db=200,max=10,rank=100,r={p={{p7307=5,index=1}}}},
            {id=6,type=1,dj="p6663",db=200,max=20,rank=100,r={p={{p7310=10,index=1}}}},
            {id=7,type=1,dj="p6663",db=200,max=50,rank=100,r={p={{p7306=20,index=1}}}},
            {id=8,type=1,dj="p6663",db=200,max=10,rank=100,r={p={{p8083=1,index=1}}}},
            {id=9,type=1,dj="p6663",db=380,max=5,rank=100,r={p={{p7157=1,index=1}}}},
            {id=10,type=1,dj="p6663",db=380,max=5,rank=200,r={p={{p7152=1,index=1}}}},
            {id=11,type=1,dj="p6663",db=200,max=5,rank=200,r={dmt={{p22=2000,index=1}}}},
            {id=12,type=1,dj="p6663",db=200,max=5,rank=200,r={formation={{p3=25,index=1}}}},
            {id=13,type=1,dj="p6663",db=150,max=10,rank=200,warTech="t2002",r={p={{p8010=5,index=1}}}},
            {id=14,type=1,dj="p6663",db=60,max=20,rank=200,warTech="t2002",r={p={{p8011=10,index=1}}}},
            {id=15,type=1,dj="p6663",db=99,max=1,rank=200,r={p={{p8737=1,index=1}}}},
            {id=16,type=1,dj="p6663",db=99,max=1,rank=200,r={p={{p8740=1,index=1}}}},
            {id=17,type=1,dj="p6663",db=100,max=10,rank=0,r={p={{p8082=1,index=1}}}},
            {id=18,type=1,dj="p6663",db=50,max=10,rank=0,r={p={{p8081=1,index=1}}}},
            {id=19,type=1,dj="p6663",db=20,max=10,rank=0,r={p={{p8080=1,index=1}}}},
            {id=20,type=1,dj="p6663",db=20,max=5,rank=0,r={p={{p7001=1,index=1}}}},
            {id=21,type=1,dj="p6663",db=20,max=5,rank=0,r={p={{p7013=1,index=1}}}},
            {id=22,type=1,dj="p6663",db=20,max=5,rank=0,r={p={{p7025=1,index=1}}}},
            {id=23,type=1,dj="p6663",db=20,max=100,rank=0,r={drt={{p1=100,index=1}}}},
            {id=24,type=1,dj="p6663",db=10,max=999,rank=0,r={formation={{p1=1200,index=1}}}},
            {id=25,type=1,dj="p6663",db=10,max=999,rank=0,r={dmt={{p1=200,index=1}}}},
            {id=26,type=1,dj="p6663",db=10,max=999,rank=0,r={p={{p7311=1000,index=1}}}},
            {id=27,type=1,dj="p6663",db=10,max=999,rank=0,r={p={{p7312=1000,index=1}}}},
        },
    },

}
return lldjCfg