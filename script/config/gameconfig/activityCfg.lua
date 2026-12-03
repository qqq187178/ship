activityCfg=
{
    discount = {},
    moscowGambling = {},
    firstRecharge ={},
    fbReward ={},

    -- 军备升级
    dayRechargeForEquip = {
        reward = {
            {p={{p88=1,index=1},{p47=1,index=2}}},
            {e={{p6=3,index=1}},p={{p41=1,index=2}}},
            {p={{p89=1,index=1},{p20=10,index=2}}},
            {e={{f0=1,index=1},{p1=5,index=2}}},
        },
        cost = {160,960,3420,8400},
    },

    fightRank1 ={
	rankList={
        {rank = {1},award={u={{gems=3888,index=1}}}},
{rank = {2},award={u={{gems=1888,index=1}}}},
{rank = {3},award={u={{gems=888,index=1}}}},
{rank = {4,5},award={u={{gems=588,index=1}}}},
{rank = {6,10},award={u={{gems=388,index=1}}}},
    {rank = {11,20},award={u={{gems=188,index=1}}}},
    {rank = {21,30},award={u={{gems=88,index=1}}}},
	},
    },
	
	fightRank2 ={
	rankList={
        {rank = {1},award={u={{gems=3888,index=1},{honors=600,index=2}}}},
{rank = {2},award={u={{gems=1888,index=1},{honors=500,index=2}}}},
{rank = {3},award={u={{gems=888,index=1},{honors=300,index=2}}}},
{rank = {4,5},award={u={{gems=588,index=1}}}},
{rank = {6,10},award={u={{gems=388,index=1}}}},
    {rank = {11,20},award={u={{gems=188,index=1}}}},
    {rank = {21,30},award={u={{gems=88,index=1}}}},
	},
	allCanGet={
		{fight=20000,award={u={{gems=10,index=1}}}},
		{fight=30000,award={u={{gems=20,index=1}}}},
		{fight=50000,award={u={{gems=50,index=1}}}},
    },
	},
	fightRank3 ={
	rankList={
        {rank = {1},award={u={{gems=4888,index=1},{honors=600,index=4}},p={{p416=15,index=2},{p3405=1,index=3}}}},
{rank = {2},award={u={{gems=2588,index=1},{honors=500,index=4}},p={{p416=10,index=2},{p3405=1,index=3}}}},
{rank = {3},award={u={{gems=1288,index=1},{honors=300,index=4}},p={{p416=8,index=2},{p3405=1,index=3}}}},
{rank = {4,5},award={u={{gems=888,index=1}},p={{p416=5,index=2},{p3403=5,index=3}}}},
{rank = {6,10},award={u={{gems=388,index=1}},p={{p416=3,index=2},{p3403=3,index=3}}}},
    {rank = {11,20},award={u={{gems=288,index=1}},p={{p416=2,index=2},{p3403=2,index=3}}}},
    {rank = {21,30},award={u={{gems=188,index=1}},p={{p416=1,index=2},{p3403=1,index=3}}}},
	},
	allCanGet={
		{fight=20000,award={u={{gems=30,index=1}}}},
		{fight=30000,award={u={{gems=50,index=1}}}},
		{fight=50000,award={u={{gems=100,index=1}}}},
    },
	},	
    baseLeveling ={
{lv = 3, award={p={{p19=1,index=1}}}},
        {lv = 5, award={u={{gems=5,index=1}},p={{p19=3,index=2}}}},
        {lv = 10, award={u={{gems=10,index=1}},p={{p19=5,index=2}}}},
        {lv = 15, award={u={{gems=15,index=1}},p={{p19=10,index=2}}}},
        {lv = 16, award={u={{gems=20,index=1}},p={{p20=1,index=2}}}},
        {lv = 17, award={u={{gems=25,index=1}},p={{p20=1,index=2}}}},
        {lv = 18, award={u={{gems=30,index=1}},p={{p20=2,index=2}}}},
        {lv = 19, award={u={{gems=40,index=1}},p={{p20=3,index=2}}}},
        {lv = 20, award={u={{gems=50,index=1}},p={{p20=5,index=2},{p5=1,index=3}}}}
    },
    -- -- 幸运转盘
    -- wheelFortune = {
    --     type = 1,
    --     sortId = 60,
    --     serverreward = {            
    --         -- 排行奖励（前10名）
    --         r = {
    --             {p={p20=20},u={gems=1000}},--1
    --             {p={p20=15},u={gems=600}},--2
    --             {p={p20=12},u={gems=400}},--3
    --             {p={p20=8},u={gems=300}},--4~5
    --             {p={p20=6},u={gems=200}},--6~10
    --         },
    --         -- 奖池
    --         pool={u={{r1=80000,index=1},{r2=60000,index=2},{r3=40000,index=3},{r4=20000,index=4},{gems=25,index=5},{energy=5,index=6},{honors=50,index=7},{exp=4000,index=8},},o={{a10004=1,index=9},{a10014=1,index=10},{a10024=1,index=11},{a10034=1,index=12},}},
    --         -- 资源对应的积分数
    --         res4point = {
    --             r1={{100},{1,1,1},{2,3,4}},
    --             r2={{100},{1,1,1},{2,3,4}},
    --             r3={{100},{1,1,1},{2,3,4}},
    --             r4={{100},{1,1,1},{2,3,4}},
    --             gems={{100},{1,1,1},{4,5,6}},
    --             energy={{100},{1,1,1},{3,4,5}},
    --             honors={{100},{1,1,1},{2,3,4}},
    --             exp={{100},{1,1,1},{3,4,5}},
    --             a10004={{100},{1,1,1},{5,6,7}},
    --             a10014={{100},{1,1,1},{7,8,9}},
    --             a10024={{100},{1,1,1},{9,10,11}},
    --             a10034={{100},{1,1,1},{13,14,15}},
    --         },
    --         -- 进行排行需要的最低积分(后台)
    --         rankPoint = 200,
    --         -- 抽奖需要的金币
    --         lotteryConsume = 99,
    --         -- 积分对应的奖励 1是需要的积分，2号位是实际奖励
    --         pointReward = {20,{p={p20=1,p13=1},}},
    --     }, 
    -- },

    -- 幸运转盘
    wheelFortune={
        type=1,
        sortId=60,
        serverreward={
            --排行奖励（前10名）
            r={
                {p={p90=1,p1=2}},--1
                {p={p90=1,p1=1}},--2
                {p={p267=3,p1=1}},--3
                {p={p267=2,p19=40}},--4~5
                {p={p267=1,p19=30}},--6~10
            },
            --奖池
            pool={e={{p1=1,index=1},{p2=1,index=2},{p3=1,index=3},{p4=100,index=4},{p5=1,index=5},{p6=1,index=6},},p={{p267=1,index=7},{p266=1,index=8},},o={{a10004=1,index=9},{a10014=1,index=10},{a10024=1,index=11},{a10034=1,index=12},}},
            --资源对应的积分数
            res4point={
                accessory_p1={{100},{1,1,1},{4,5,6}},
                accessory_p2={{100},{1,1,1},{2,3,4}},
                accessory_p3={{100},{1,1,1},{1,2,3}},
                accessory_p4={{100},{1,1,1},{1,2,3}},
                accessory_p5={{100},{1,1,1},{10,11,12}},
                accessory_p6={{100},{1,1,1},{2,3,4}},
                props_p267={{100},{1,1,1},{20,21,22}},
                props_p266={{100},{1,1,1},{8,9,10}},
                troops_a10004={{100},{1,1,1},{3,4,5}},
                troops_a10014={{100},{1,1,1},{4,5,6}},
                troops_a10024={{100},{1,1,1},{6,7,8}},
                troops_a10034={{100},{1,1,1},{8,9,10}},
            },
            --进行排行需要的最低积分(后台）
            rankPoint=200,
            --抽奖需要的金币
            lotteryConsume=199,
            -- 积分对应的奖励 1是需要的积分，2号位是实际奖励
            pointReward = {20,{p={p20=1,index=1},{p13=1,index=2}}}
        },
    },

    -- 军团冲级奖励
    allianceLevel ={
        {rank={1},
         award={
                {p={{p19=60,index=1}},u={{gems=500,index=2}}},
                {p={{p19=40,index=1},{p5=1,index=2}}}
            }
        },
        {rank={2},
        award={
               {p={{p19=40,index=1}},u={{gems=300,index=2}}},
               {p={{p19=30,index=1},{p43=1,index=2}}}
            }
        },
        {rank={3},
        award={
                {p={{p19=30,index=1}},u={{gems=200,index=2}}},
                {p={{p19=20,index=1},{p42=1,index=2}}}
            }
        },
        {rank={4,5},
        award={
                {p={{p19=20,index=1}},u={{gems=100,index=2}}},
                {p={{p19=10,index=1},{p11=1,index=2}}}
            }
        },
        {rank={6,10},
        award={
                {p={{p19=10,index=1}},u={{gems=50,index=2}}},
                {p={{p19=3,index=1},{p47=1,index=2}}}
            }
        },
    },


    -- 军团战斗力争霸奖励
    allianceFight ={
        {rank = 1, award={u={gems=6000}}},
        {rank = 2, award={u={gems=3000}}},
        {rank = 3, award={u={gems=2000}}},
    },
    
    personalHonor ={
        {rank={1},award={p={{p20=20,index=1}},o={{a10004=20,index=2}}}}, 
        {rank={2},award={p={{p20=15,index=1}},o={{a10004=15,index=2}}}}, 
        {rank={3},award={p={{p20=10,index=1}},o={{a10004=10,index=2}}}}, 
        {rank={4,5},award={p={{p20=5,index=1}},o={{a10004=5,index=2}}}}, 
        {rank={6,10},award={p={{p20=3,index=1}},o={{a10004=3,index=2}}}}, 
    },
    
    personalCheckPoint1 ={
	rankList={
        {rank={1},award={u={{gems=500,index=1},{honors=800,index=2}}}}, 
        {rank={2},award={u={{gems=300,index=1},{honors=500,index=2}}}}, 
        {rank={3},award={u={{gems=200,index=1},{honors=300,index=2}}}}, 
        {rank={4,5},award={u={{gems=100,index=1},{honors=200,index=2}}}}, 
	},
    },
	personalCheckPoint2 ={
	rankList={
        {rank={1},award={u={{gems=500,index=1},{honors=800,index=2}}}}, 
        {rank={2},award={u={{gems=300,index=1},{honors=500,index=2}}}}, 
        {rank={3},award={u={{gems=200,index=1},{honors=300,index=2}}}}, 
        {rank={4,5},award={u={{gems=100,index=1},{honors=200,index=2}}}}, 
	},
    allCanGet={
		{star=96,award={u={{gems=30,index=1},{honors=50,index=2}}}},
    },
	},
	personalCheckPoint3 ={
	rankList={
        {rank={1},award={u={{gems=800,index=1},{honors=1000,index=4}},p={{p3409=1,index=2},{p2=5,index=3}}}}, 
        {rank={2},award={u={{gems=500,index=1},{honors=700,index=4}},p={{p3409=1,index=2},{p2=3,index=3}}}}, 
        {rank={3},award={u={{gems=300,index=1},{honors=500,index=4}},p={{p3409=1,index=2},{p2=2,index=3}}}}, 
        {rank={4,5},award={u={{gems=200,index=1},{honors=400,index=3}},p={{p2=1,index=2}}}}, 
	},
    allCanGet={
		{star=96,award={u={{gems=80,index=1},{honors=80,index=2}}}},
    },
	},
    totalRecharge = {
        reward={
            {p={{p89=1,index=1},{p10=3,index=2}}}, 
            {e={{p6=5,index=1},{p2=10,index=2}}}, 
            {p={{p89=5,index=1}},e={{p3=15,index=2}}}, 
            {e={{f0=2,index=1}},p={{p1=1,index=2}}},
            {p={{p90=2,index=1},{p20=10,index=2}}}, 
        }, 
        cost = {1000,3000,9000,17000,26000},  
    },
	--绑定累计充值																			
--注 闪光都是p={ 特殊处理						
		bindTotalRecharge ={						
			reward={						
			{	o={	{a10014=5,index=1},	},p={{p19=2,index=2},	{p3401=5,index=3},	{p3=1,index=4},	}},
			{	o={	{a10024=10,index=1},	},p={{p19=15,index=2},	{p3402=5,index=3},	{p4=1,index=4},	}},
			{	p={	{p4603=1,index=1},	{p3403=5,index=3},	{p4=2,index=4},	},o={{a10004=15,index=2},	}},
			{	p={	{p4603=2,index=1},	{p3404=3,index=3},	{p4=2,index=4},	},o={{a10004=25,index=2},	}},
			{	p={	{p4603=2,index=1},	{p3404=6,index=3},	{p4=3,index=4},	},o={{a10034=25,index=2},	}},
			{	am={	{m23=1,index=1},	},o={{a10034=30,index=2},	},p={{p3404=8,index=3},	{p4=3,index=4},	}},
			},						
			cost={1000,5000,10000,20000,35000,60000},						
			flick={						
			{	p={{	a10014=3,			},	}},
			{	p={{	a10024=3,			},	}},
			{	p={{	p4603=3,	a10004=3,		},	}},
			{	p={{	p4603=3,	a10004=3,	p3404=3,	},	}},
			{	p={{	p4603=3,	a10034=3,	p3404=3,	},	}},
			{	p={{	m23=2,	a10034=3,	p3404=3,	},	}},
			},						
		},						
						
				
					


    totalRecharge2 = {
        reward={
            {p={{p89=5,index=1}},e={{p6=3,index=5}}}, 
            {p={{p89=5,index=1}},e={{p2=10,index=10}}}, 
            {p={{p89=5,index=1}},e={{p3=15,index=15}}}, 
            {p={{p269=5,index=1}},e={{p5=1,index=5}}},
            {p={{p565=5,index=1}},e={{p1=10,index=5}}}, 
        }, 
        cost = {1000,3000,5000,7000,9000},  
    },
	totalRecharge3 = {
		reward = {	
			{p={{p4003=3,index=1},{p19=5,index=2}}},--基础进阶图纸（初级进阶图纸）*3,荣誉勋章*5
			{p={{p4004=3,index=1},{p19=10,index=2}}},--普通进阶图纸（中级进阶图纸）*3,荣誉勋章*10
			{p={{p4005=1,index=1},{p20=10,index=2}}},--精良进阶图纸（高级进阶图纸）*1,统率书*10
			{p={{p4005=2,index=1},{p4001=500,index=2}}},--精良进阶图纸（高级进阶图纸）*2,军徽部件（装备原件）*500
			{p={{p4002=1,index=2}},se2={{e111=1,index=1}}},--急速军徽0*1,高级军徽部件（高级装备原件）*1
		},	
		cost = {10,460,960,1920,3420},	
    },
	totalRecharge4 = {
		reward = {								
		{p={	{p4603=1,index=1}	},	am={	{exp=500,index=2}	}},	--蓝色方阵宝箱*1,装甲经验*500		
		{p={	{p4605=1,index=1}	},	am={	{exp=1000,index=2}	}},	--蓝色指定方阵宝箱*1,装甲经验*1000		
		{p={	{p4605=1,index=1}	},	am={	{exp=2500,index=2}	}},	--蓝色指定方阵宝箱*1,装甲经验*2500		
		{p={	{p4604=1,index=1}	},	am={	{exp=2500,index=2}	}},	--紫色方阵宝箱*1,装甲经验*2500		
		{p={	{p4606=2,index=1}	},	am={	{exp=2500,index=2}	}},	--紫色指定方阵宝箱*2,装甲经验*2500		
		},								
		cost = {1000,3000,5000,7000,9000},								
	},								

	totalRecharge5 = {
			 reward = {	
				 {p={{p19=5,index=1},{p4001=20,index=2}}},--荣誉勋章*5，装备原件*20
				 {p={{p19=10,index=1},{p4001=180,index=2}}},--荣誉勋章*10，装备原件*180
				 {p={{p20=10,index=1},{p4001=300,index=2}}},--统率书*10，装备原件*300
				 {p={{p4005=2,index=1},{p4001=500,index=2}}},--高级进阶图纸*2,装备原件*500
				 {p={{p4002=1,index=2}},se2={{e73=1,index=1}}},--电磁轨道炮*1,高级装备原件*1,
				},	
				cost = {10,460,960,3420,8400},
    },			

	totalRecharge6 = {
			 reward = {	
				 {p={{p19=5,index=1},{p4001=50,index=2}}},--荣誉勋章*5，装备原件*50
				 {p={{p19=10,index=1},{p4001=200,index=2}}},--荣誉勋章*10，装备原件*200
				 {p={{p20=10,index=1},{p4001=350,index=2}}},--统率书*10，装备原件*350
				 {p={{p4005=2,index=1},{p4001=600,index=2}}},--高级进阶图纸*2,装备原件*600
				 {p={{p4002=1,index=2}},se2={{e53=1,index=1}}},--海神之戟*1,高级装备原件*1,
				},	
				cost = {50,960,3420,8400,16800},	
    },	

	totalRecharge7 = {
			reward = {	
				{p={{p4003=3,index=1},{p19=5,index=2}}},--基础进阶图纸（初级进阶图纸）*3,荣誉勋章*5
				{p={{p4004=3,index=1},{p19=10,index=2}}},--普通进阶图纸（中级进阶图纸）*3,荣誉勋章*10
				{p={{p4005=1,index=1},{p20=10,index=2}}},--精良进阶图纸（高级进阶图纸）*1,统率书*10
				{p={{p4005=2,index=1},{p4001=500,index=2}}},--精良进阶图纸（高级进阶图纸）*2,军徽部件（装备原件）*500
				{p={{p4002=1,index=2}},se2={{e132=1,index=1}}},--军用计算机*1,高级军徽部件（高级装备原件）*1
			},	
			cost = {10,460,960,1920,3420},	
    },
	
	totalRecharge8 = {
			 reward = {	
				 {p={{p601=10,index=1},{p20=2,index=2}}},--精锐勋章*10，统率书*2		
				 {p={{p601=20,index=1},{p19=20,index=2}}},--精锐勋章*20，荣誉勋章*20	
				 {p={{p613=10,index=1},{p621=10,index=2}}},--迂回打击学说*10，初级指挥心得*10
				 {p={{p611=15,index=1},{p627=15,index=2}}},--大国海权学说*15，初级决战心得*15	
				 {h={{h27=3,index=1}},p={{p601=50,index=2}}},--三星马瑞娜*1,精锐勋章*50	
				},	
				cost = {50,460,960,1920,3888},	
    },	
	totalRecharge9 = {
			 reward = {	
				 {p={{p601=10,index=1},{p20=2,index=2}}},--精锐勋章*10，统率书*2		
				 {p={{p601=20,index=1},{p19=20,index=2}}},--精锐勋章*20，荣誉勋章*20	
				 {p={{p613=10,index=1},{p621=10,index=2}}},--迂回打击学说*10，初级指挥心得*10
				 {p={{p611=15,index=1},{p627=15,index=2}}},--大国海权学说*15，初级决战心得*15	
				 {h={{h6=3,index=1}},p={{p601=50,index=2}}},--三星瑟德梅特*1,精锐勋章*50	
				},	
				cost = {50,460,960,1920,3888},	
    },	
	
	
	totalRecharge10 = {
			 reward = {	
				 {p={{p3403=1,index=1}}},--120分钟建造加速*1					
				 {p={{p3408=1,index=1},{p3413=1,index=2}}},--120分钟训练加速*1,120分钟研究加速*1							
				 {p={{p3403=1,index=1},{p3408=1,index=2}}},--120分钟建造加速*1,120分钟训练加速*1							
				 {p={{p3403=1,index=1},{p3413=1,index=2}}},--120分钟建造加速*1,120分钟研究加速*1							
				 {p={{p3408=1,index=1},{p3413=1,index=2}}},--120分钟训练加速*1,120分钟研究加速*1					
				},	
				cost = {1000,3000,5000,7000,9000},	
    },
	totalRecharge11={	
			reward={
				{r={{r6=20,index=1},}},
				{r={{r6=25,index=1},{r1=500,index=2}}},
				{r={{r6=30,index=1},{r2=300,index=2}}},
				{r={{r6=45,index=1},{r4=300,index=2}}},
				{r={{r6=70,index=1},{r5=400,index=2}}},
				},
			cost = {900,1800,2700,4500,7200},
	},
	totalRecharge12={	
			reward={
				{r={{r6=40,index=1},}},
				{r={{r6=45,index=1},{r1=1000,index=2}}},
				{r={{r6=50,index=1},{r2=600,index=2}}},
				{r={{r6=90,index=1},{r4=600,index=2}}},
				{r={{r6=135,index=1},{r5=800,index=2}}},
			},
			cost = {900,1800,2700,4500,7200},
	},
		
		
	totalRecharge13={						
			reward={				
				{p={{p601=10,index=1},{p20=2,index=2}}},			
				{p={{p601=20,index=1},{p19=20,index=2}}},			
				{p={{p616=10,index=1},{p621=10,index=2}}},			
				{p={{p611=15,index=1},{p627=15,index=2}}},			
				{h={{h9=3,index=1}},p={{p601=50,index=2}}},			
			},				
			cost = {50,460,960,1920,3888},				
	},					
						

	totalRecharge14={						
			reward={				
				{p={{p601=10,index=1},{p20=2,index=2}}},			
				{p={{p601=20,index=1},{p19=20,index=2}}},			
				{p={{p613=10,index=1},{p621=10,index=2}}},			
				{p={{p611=15,index=1},{p621=15,index=2}}},			
				{h={{h32=3,index=1}},p={{p601=50,index=2}}},			
			},				
			cost = {50,460,960,1920,3888},				
	},		
	
	totalRecharge15={						
			reward={				
			{e={{p1=2,index=1},{p4=100,index=2}}},			
			{e={{p1=8,index=1},{p3=10,index=2}}},			
			{p={{p269=1,index=1}},e={{p2=5,index=2}}},			
			{e={{p5=6,index=1},{p3=80,index=2}}},			
			{p={{p587=2,index=1}},e={{p4=1000,index=2}}},			
		},				
		cost = {50,460,960,1920,3888},				
},						
	
	totalRecharge16={							
			reward={					
				{p={{p19=5,index=1},{p4001=20,index=2}}},				
				{p={{p19=10,index=1},{p4001=180,index=2}}},				
				{p={{p20=10,index=1},{p4001=300,index=2}}},				
				{p={{p4005=2,index=1},{p4001=500,index=2}}},				
				{se2={{e63=1,index=1}},p={{p4002=1,index=2}}},				
			},					
			cost = {50,500,1500,3000,5000},					
	},							
	totalRecharge17={							
			reward={					
				{p={{p19=5,index=1},{p4001=20,index=2}}},				
				{p={{p19=10,index=1},{p4001=180,index=2}}},				
				{p={{p20=10,index=1},{p4001=300,index=2}}},				
				{p={{p4005=2,index=1},{p4001=500,index=2}}},				
				{se2={{e83=1,index=1}},p={{p4002=1,index=2}}},				
			},					
			cost = {50,500,1500,3000,5000},					
	},							
	totalRecharge18={									
			reward={							
				{p={{p933=5,index=1}},f={{e1=1000,index=2}}},						
				{p={{p933=15,index=1}},f={{e1=5000,index=2}}},						
				{p={{p933=40,index=1}},f={{e1=10000,index=2}}},						
				{p={{p4900=1,index=1}},f={{e1=20000,index=2}}},						
				{p={{p4900=1,index=1},{p481=2,index=2}}},						
			},							
			cost = {10,460,960,3420,8400},							
	},									
				
	totalRecharge19={						
			reward={				
				{am={{exp=5000,index=1}}},			
				{am={{exp=10000,index=1}}},			
				{am={{exp=20000,index=1}}},			
				{am={{exp=30000,index=1}}},			
				{am={{exp=50000,index=1}}},			
			},				
			cost = {50,500,1500,3000,5000},				
	},						
					
	totalRecharge20={								
			reward={						
				{p={{p601=10,index=1},{p20=2,index=2}}},					
				{p={{p601=20,index=1},{p19=20,index=2}}},					
				{p={{p611=10,index=1},{p617=10,index=2}}},					
				{p={{p657=20,index=1},{p651=20,index=2}}},					
				{h={{h15=4,index=1}},p={{p601=50,index=2}}},					
			},						
			cost = {1000,3000,5000,7000,9000},						
	},								
							
	totalRecharge21={							
			reward={					
				{p={{p19=5,index=1},{p4001=20,index=2}}},				
				{p={{p19=10,index=1},{p4001=180,index=2}}},				
				{p={{p20=10,index=1},{p4001=300,index=2}}},				
				{p={{p4005=2,index=1},{p4001=500,index=2}}},				
				{se2={{e101=1,index=1}},p={{p4002=1,index=2}}},				
			},					
			cost = {50,460,960,1920,3888},					
	},							
	totalRecharge22={					
			reward={			
				{am={{exp=8000,index=1}}},		
				{am={{exp=15000,index=1}}},		
				{am={{exp=30000,index=1}}},		
				{am={{exp=45000,index=1}}},		
				{am={{exp=75000,index=1}}},		
			},			
			cost = {260,800,1800,3400,6000},			
	},					
	totalRecharge23={									
			reward={							
				{p={{p3302=5,index=1},{p19=20,index=2}}},						
				{p={{p3302=10,index=1},{p19=50,index=2}}},						
				{p={{p3302=20,index=1},{p19=100,index=2}}},						
				{p={{p3303=2,index=1},{p3302=10,index=2}}},						
				{p={{p3303=8,index=1},{p3302=20,index=2}}},						
			},							
			cost = {260,900,1900,3400,8000},							
	},									
					

    -- 水晶周
    crystalHarvest = {
        type = 1,
        sortId = 100,

        -- 每天可以领取一次【角色等级】* 3000 的【水晶】
        baseGoldNum = 3000, 

        -- 水晶产量翻倍
        baseGoldGrow = {gold=2}, 

        -- 活动期间内，可以购买 5 次折扣礼包
        props={
            p96=0.299,
        },
        maxCount={
            p96=10,
        },

    },
    --装备探索（碎片版本）
    equipSearch={
        -- 排行奖励（前10名）
        r = {
            {p={p90=2},e={f0=3}},--1 先进配件箱 * 2  万能碎片 * 3
            {p={p90=1},e={f0=3}},--2 先进配件箱 * 1  万能碎片 * 3
            {p={p90=1},e={f0=1}},--3 先进配件箱 * 1  万能碎片 * 1
            {p={p89=2},e={f0=1}},--4~5 精良配件箱 * 2  万能碎片 * 1
            {p={p89=2},e={p6=5}},--6~10 精良配件箱 * 2 工具箱 * 5
        },
        -- 进行排行需要的最低积分
        rankPoint = 300,
        -- 奖池
        pool={
            {index=1,aid="f2",content={    p={ {p181=1,index=1,wz={6,10},},    {p193=1,index=2,wz={6,10},},    {p205=1,index=3,wz={6,10},},    {p217=1,index=4,wz={6,10},},    },},},  
            {index=2,aid="f6",content={ p={ {p184=1,index=1,wz={6,10},},    {p196=1,index=2,wz={6,10},},    {p208=1,index=3,wz={6,10},},    {p220=1,index=4,wz={6,10},},    },},},  
            {index=3,aid="f10",content={    p={ {p187=1,index=1,wz={6,10},},    {p199=1,index=2,wz={6,10},},    {p211=1,index=3,wz={6,10},},    {p223=1,index=4,wz={6,10},},    },},},  
            {index=4,aid="f14",content={    p={ {p190=1,index=1,wz={6,10},},    {p202=1,index=2,wz={6,10},},    {p214=1,index=3,wz={6,10},},    {p226=1,index=4,wz={6,10},},    },},},  
            {index=5,aid="p3",content={ e={ {p3=5,index=1,wz={3,5},},               },},},  
            {index=6,aid="f18",content={    p={ {p181=2,index=1,wz={12,20},},   {p193=2,index=2,wz={12,20},},   {p205=2,index=3,wz={12,20},},   {p217=2,index=4,wz={12,20},},   },},},  
            {index=7,aid="f22",content={    p={ {p184=2,index=1,wz={12,20},},   {p196=2,index=2,wz={12,20},},   {p208=2,index=3,wz={12,20},},   {p220=2,index=4,wz={12,20},},   },},},  
            {index=8,aid="f26",content={    p={ {p187=2,index=1,wz={12,20},},   {p199=2,index=2,wz={12,20},},   {p211=2,index=3,wz={12,20},},   {p223=2,index=4,wz={12,20},},   },},},  
            {index=9,aid="f30",content={    p={ {p190=2,index=1,wz={12,20},},   {p202=2,index=2,wz={12,20},},   {p214=2,index=3,wz={12,20},},   {p226=2,index=4,wz={12,20},},   },},},  
            {index=10,aid="p2",content={    e={ {p2=2,index=1,wz={6,10},},              },},},  
            {index=11,aid="f34",content={   p={ {p181=3,index=1,wz={18,30},},   {p193=3,index=2,wz={18,30},},   {p205=3,index=3,wz={18,30},},   {p217=3,index=4,wz={18,30},},   },},},  
            {index=12,aid="f38",content={   p={ {p184=3,index=1,wz={18,30},},   {p196=3,index=2,wz={18,30},},   {p208=3,index=3,wz={18,30},},   {p220=3,index=4,wz={18,30},},   },},},  
            {index=13,aid="f42",content={   p={ {p187=3,index=1,wz={18,30},},   {p199=3,index=2,wz={18,30},},   {p211=3,index=3,wz={18,30},},   {p223=3,index=4,wz={18,30},},   },},},  
            {index=14,aid="f46",content={   p={ {p190=3,index=1,wz={18,30},},   {p202=3,index=2,wz={18,30},},   {p214=3,index=3,wz={18,30},},   {p226=3,index=4,wz={18,30},},   },},},  
            {index=15,aid="p1",content={    e={ {p1=1,index=1,wz={6,10},},              },},},  
            {index=16,aid="f51",content={   p={ {p182=1,index=1,wz={24,40},},   {p194=1,index=2,wz={24,40},},   {p206=1,index=3,wz={24,40},},   {p218=1,index=4,wz={24,40},},   },},},  
            {index=17,aid="f55",content={   p={ {p185=1,index=1,wz={24,40},},   {p197=1,index=2,wz={24,40},},   {p209=1,index=3,wz={24,40},},   {p221=1,index=4,wz={24,40},},   },},},  
            {index=18,aid="f59",content={   p={ {p188=1,index=1,wz={24,40},},   {p200=1,index=2,wz={24,40},},   {p212=1,index=3,wz={24,40},},   {p224=1,index=4,wz={24,40},},   },},},  
            {index=19,aid="f63",content={   p={ {p191=1,index=1,wz={24,40},},   {p203=1,index=2,wz={24,40},},   {p215=1,index=3,wz={24,40},},   {p227=1,index=4,wz={24,40},},   },},},  
            {index=20,aid="f0",content={    p={ {p230=1,index=1,wz={48,80},},               },},},  
        },        
        --探索1次花费
        oneCost={1,58},
        --探索10次花费   91折
        tenCost={10,{580,528},},
        
    },

    --装备探索 材料版本
    equipSearchForQihoo={
        -- 排行奖励（前10名）
        r = {
            {p={p90=2},e={f0=3}},--1 先进配件箱 * 2  万能碎片 * 3
            {p={p90=1},e={f0=3}},--2 先进配件箱 * 1  万能碎片 * 3
            {p={p90=1},e={f0=1}},--3 先进配件箱 * 1  万能碎片 * 1
            {p={p89=2},e={f0=1}},--4~5 精良配件箱 * 2  万能碎片 * 1
            {p={p89=2},e={p6=5}},--6~10 精良配件箱 * 2 工具箱 * 5
        },
        -- 进行排行需要的最低积分
        rankPoint = 300,
        -- 奖池
        pool={
           {index=1,aid="p3",content={ e={ {p3=5,index=1,wz={3,5},},    },},}, 
           {index=2,aid="p6",content={ e={ {p6=1,index=1,wz={3,5},},    },},}, 
           {index=3,aid="p3",content={ e={ {p3=10,index=1,wz={6,10},},    },},}, 
           {index=4,aid="p6",content={ e={ {p6=3,index=1,wz={9,15},},    },},}, 
           {index=5,aid="p3",content={ e={ {p3=15,index=1,wz={9,15},},    },},}, 
           {index=6,aid="f18",content={ p={ {p181=1,index=1,wz={24,40},}, {p193=1,index=2,wz={24,40},}, {p205=1,index=3,wz={24,40},}, {p217=1,index=4,wz={24,40},}, },},}, 
           {index=7,aid="p2",content={ e={ {p2=2,index=1,wz={6,10},},    },},}, 
           {index=8,aid="f22",content={ p={ {p184=1,index=1,wz={24,40},}, {p196=1,index=2,wz={24,40},}, {p208=1,index=3,wz={24,40},}, {p220=1,index=4,wz={24,40},}, },},}, 
           {index=9,aid="p2",content={ e={ {p2=4,index=1,wz={12,20},},    },},}, 
           {index=10,aid="f26",content={ p={ {p187=1,index=1,wz={24,40},}, {p199=1,index=2,wz={24,40},}, {p211=1,index=3,wz={24,40},}, {p223=1,index=4,wz={24,40},}, },},}, 
           {index=11,aid="p2",content={ e={ {p2=6,index=1,wz={18,30},},    },},}, 
           {index=12,aid="f30",content={ p={ {p190=1,index=1,wz={24,40},}, {p202=1,index=2,wz={24,40},}, {p214=1,index=3,wz={24,40},}, {p226=1,index=4,wz={24,40},}, },},}, 
           {index=13,aid="f51",content={ p={ {p182=1,index=1,wz={24,40},}, {p194=1,index=2,wz={24,40},}, {p206=1,index=3,wz={24,40},}, {p218=1,index=4,wz={24,40},}, },},}, 
           {index=14,aid="p1",content={ e={ {p1=1,index=1,wz={6,10},},    },},}, 
           {index=15,aid="f55",content={ p={ {p185=1,index=1,wz={24,40},}, {p197=1,index=2,wz={24,40},}, {p209=1,index=3,wz={24,40},}, {p221=1,index=4,wz={24,40},}, },},}, 
           {index=16,aid="p1",content={ e={ {p1=2,index=1,wz={12,20},},    },},}, 
           {index=17,aid="f59",content={ p={ {p188=1,index=1,wz={24,40},}, {p200=1,index=2,wz={24,40},}, {p212=1,index=3,wz={24,40},}, {p224=1,index=4,wz={24,40},}, },},}, 
           {index=18,aid="p1",content={ e={ {p1=3,index=1,wz={18,30},},    },},}, 
           {index=19,aid="f63",content={ p={ {p191=1,index=1,wz={24,40},}, {p203=1,index=2,wz={24,40},}, {p215=1,index=3,wz={24,40},}, {p227=1,index=4,wz={24,40},}, },},}, 
           {index=20,aid="f0",content={ p={ {p230=1,index=1,wz={48,80},},    },},}, 
        },        
        --探索1次花费
        oneCost={1,58},
        --探索10次花费   91折
        tenCost={10,{580,528},},
        
    },

    --充值返利
    rechargeRebate={
        discount=0.2
    },
    rechargeRebate2={
        discount=0.3
    },
	rechargeRebate3={
        discount=0.4
    },
	rechargeRebate4={
        discount=0.5
    },
	rechargeRebate5={
        discount=0.7
    },
	rechargeRebate6={
        discount=1
    },
	rechargeRebate7={
        discount=0.8
    },
    --巨兽再现
    monsterComeback = {
        ["raycommon"]={
            type = 1, 
            sortId = 130, 
            serverreward={
                pool={{100},{16,16,21,21,8,8,8,8,},{{"part1",2},{"part1",4},{"part2",2},{"part2",4},{"props_p12",1},{"props_p42",1},{"props_p11",1},{"props_p43",1},}},
                upgradePartConsume=20,
                tank4point = {a10001=5,a10002=190,a10003=5200,a10004=61000,a10005=1000000,a10011=11,a10012=420,a10013=9000,a10014=93000,a10015=1000000,a10021=26,a10022=880,a10023=15000,a10024=100000,a10025=2000000,a10031=50,a10032=1000,a10033=20000,a10034=170000,a10035=2000000,a10043=4400000,a10053=5900000,a10073=5900000,a10063=4400000,a10082=9000000,a10093=1000000,a10044=10000000,a10054=11000000,a10064=12000000,a10074=13000000,a10083=15000000,},
                gemCost=38,
                pointCost=30000000,
            },
        },
        ["3"]={
            type = 1, 
            sortId = 130, 
            serverreward={ 
                pool={{100},{16,16,20,20,7,7,7,7,},{{"part1",1},{"part1",2},{"part2",1},{"part2",2},{"props_p12",1},{"props_p42",1},{"props_p11",1},{"props_p43",1},}}, 
                upgradePartConsume=20, 
                tank4point = {a10001=5,a10002=190,a10003=5200,a10004=61000,a10005=1000000,a10011=11,a10012=420,a10013=9000,a10014=93000,a10015=1000000,a10021=26,a10022=880,a10023=15000,a10024=100000,a10025=2000000,a10031=50,a10032=1000,a10033=20000,a10034=170000,a10035=2000000,a10043=4400000,a10053=5900000,a10073=5900000,a10063=4400000,a10082=9000000,},
                gemCost=38, 
                pointCost=30000000, 
            }, 
        },
        ["efunandroidtw"]={
            type = 1, 
            sortId = 130, 
            serverreward={ 
                pool={{100},{16,16,20,20,7,7,7,7,},{{"part1",1},{"part1",2},{"part2",1},{"part2",2},{"props_p12",1},{"props_p42",1},{"props_p11",1},{"props_p43",1},}}, 
                upgradePartConsume=20, 
                tank4point = {a10001=5,a10002=190,a10003=5200,a10004=61000,a10005=1000000,a10011=11,a10012=420,a10013=9000,a10014=93000,a10015=1000000,a10021=26,a10022=880,a10023=15000,a10024=100000,a10025=2000000,a10031=50,a10032=1000,a10033=20000,a10034=170000,a10035=2000000,a10043=4400000,a10053=5900000,a10073=5900000,a10063=4400000,a10082=9000000,},
                gemCost=38, 
                pointCost=30000000, 
            }, 
        },
    },
        --军备换代
        armamentsUpdate1 = {
            [1] = {
					10006,
					10016,
			},
            [2] = {
					10026,
					10036,
			},
            [3] = {
					10007,
					10017,
			},
            [4] = {
					10027,
					10037,
			},
			
        },
 --老玩家回归
oldUserReturn = {
serverreward={
    box1={
    l10={u={{r1=2419200,index=1},{r2=1814400,index=2},{r3=1209600,index=3},{r4=604800,index=4},{gold=604800,index=5},{exp=406210,index=6},{gems=100,index=7},},p={{p88=2,index=8},{p20=10,index=9},{p19=40,index=10},}},
    l11={u={{r1=2661120,index=1},{r2=1995840,index=2},{r3=1330560,index=3},{r4=665280,index=4},{gold=665280,index=5},{exp=497700,index=6},{gems=100,index=7},},p={{p88=2,index=8},{p20=10,index=9},{p19=40,index=10},}},
    l12={u={{r1=2914560,index=1},{r2=2185920,index=2},{r3=1457280,index=3},{r4=728640,index=4},{gold=728640,index=5},{exp=602000,index=6},{gems=100,index=7},},p={{p88=2,index=8},{p20=10,index=9},{p19=40,index=10},}},
    l13={u={{r1=3179520,index=1},{r2=2384640,index=2},{r3=1589760,index=3},{r4=794880,index=4},{gold=794880,index=5},{exp=719950,index=6},{gems=100,index=7},},p={{p88=2,index=8},{p20=10,index=9},{p19=40,index=10},}},
    l14={u={{r1=3456000,index=1},{r2=2592000,index=2},{r3=1728000,index=3},{r4=864000,index=4},{gold=864000,index=5},{exp=852390,index=6},{gems=100,index=7},},p={{p88=2,index=8},{p20=10,index=9},{p19=40,index=10},}},
    l15={u={{r1=3744000,index=1},{r2=2808000,index=2},{r3=1872000,index=3},{r4=936000,index=4},{gold=936000,index=5},{exp=1000160,index=6},{gems=100,index=7},},p={{p88=2,index=8},{p20=10,index=9},{p19=40,index=10},}},
    l16={u={{r1=4043520,index=1},{r2=3032640,index=2},{r3=2021760,index=3},{r4=1010880,index=4},{gold=1010880,index=5},{exp=1164100,index=6},{gems=100,index=7},},p={{p88=2,index=8},{p20=10,index=9},{p19=40,index=10},}},
    l17={u={{r1=4354560,index=1},{r2=3265920,index=2},{r3=2177280,index=3},{r4=1088640,index=4},{gold=1088640,index=5},{exp=1345050,index=6},{gems=100,index=7},},p={{p88=2,index=8},{p20=10,index=9},{p19=40,index=10},}},
    l18={u={{r1=4677120,index=1},{r2=3507840,index=2},{r3=2338560,index=3},{r4=1169280,index=4},{gold=1169280,index=5},{exp=1543850,index=6},{gems=100,index=7},},p={{p88=2,index=8},{p20=10,index=9},{p19=40,index=10},}},
    l19={u={{r1=5011200,index=1},{r2=3758400,index=2},{r3=2505600,index=3},{r4=1252800,index=4},{gold=1252800,index=5},{exp=1761340,index=6},{gems=100,index=7},},p={{p88=2,index=8},{p20=10,index=9},{p19=40,index=10},}},
    l20={u={{r1=5356800,index=1},{r2=4017600,index=2},{r3=2678400,index=3},{r4=1339200,index=4},{gold=1339200,index=5},{exp=1998360,index=6},{gems=160,index=7},},p={{p89=2,index=8},{p20=15,index=9},{p19=70,index=10},}},
    l21={u={{r1=5713920,index=1},{r2=4285440,index=2},{r3=2856960,index=3},{r4=1428480,index=4},{gold=1428480,index=5},{exp=2255750,index=6},{gems=160,index=7},},p={{p89=2,index=8},{p20=15,index=9},{p19=70,index=10},}},
    l22={u={{r1=6082560,index=1},{r2=4561920,index=2},{r3=3041280,index=3},{r4=1520640,index=4},{gold=1520640,index=5},{exp=2534350,index=6},{gems=160,index=7},},p={{p89=2,index=8},{p20=15,index=9},{p19=70,index=10},}},
    l23={u={{r1=6462720,index=1},{r2=4847040,index=2},{r3=3231360,index=3},{r4=1615680,index=4},{gold=1615680,index=5},{exp=2835000,index=6},{gems=160,index=7},},p={{p89=2,index=8},{p20=15,index=9},{p19=70,index=10},}},
    l24={u={{r1=6854400,index=1},{r2=5140800,index=2},{r3=3427200,index=3},{r4=1713600,index=4},{gold=1713600,index=5},{exp=3158540,index=6},{gems=160,index=7},},p={{p89=2,index=8},{p20=15,index=9},{p19=70,index=10},}},
    l25={u={{r1=7257600,index=1},{r2=5443200,index=2},{r3=3628800,index=3},{r4=1814400,index=4},{gold=1814400,index=5},{exp=3505810,index=6},{gems=160,index=7},},p={{p89=2,index=8},{p20=15,index=9},{p19=70,index=10},}},
    l26={u={{r1=7672320,index=1},{r2=5754240,index=2},{r3=3836160,index=3},{r4=1918080,index=4},{gold=1918080,index=5},{exp=3877650,index=6},{gems=160,index=7},},p={{p89=2,index=8},{p20=15,index=9},{p19=70,index=10},}},
    l27={u={{r1=8098560,index=1},{r2=6073920,index=2},{r3=4049280,index=3},{r4=2024640,index=4},{gold=2024640,index=5},{exp=4274900,index=6},{gems=160,index=7},},p={{p89=2,index=8},{p20=15,index=9},{p19=70,index=10},}},
    l28={u={{r1=8536320,index=1},{r2=6402240,index=2},{r3=4268160,index=3},{r4=2134080,index=4},{gold=2134080,index=5},{exp=4698400,index=6},{gems=160,index=7},},p={{p89=2,index=8},{p20=15,index=9},{p19=70,index=10},}},
    l29={u={{r1=8985600,index=1},{r2=6739200,index=2},{r3=4492800,index=3},{r4=2246400,index=4},{gold=2246400,index=5},{exp=5148990,index=6},{gems=160,index=7},},p={{p89=2,index=8},{p20=15,index=9},{p19=70,index=10},}},
    l30={u={{r1=9446400,index=1},{r2=7084800,index=2},{r3=4723200,index=3},{r4=2361600,index=4},{gold=2361600,index=5},{exp=5627510,index=6},{gems=220,index=7},},p={{p89=2,index=8},{p20=20,index=9},{p19=100,index=10},}},
    l31={u={{r1=9918720,index=1},{r2=7439040,index=2},{r3=4959360,index=3},{r4=2479680,index=4},{gold=2479680,index=5},{exp=6134800,index=6},{gems=220,index=7},},p={{p89=2,index=8},{p20=20,index=9},{p19=100,index=10},}},
    l32={u={{r1=10402560,index=1},{r2=7801920,index=2},{r3=5201280,index=3},{r4=2600640,index=4},{gold=2600640,index=5},{exp=6671700,index=6},{gems=220,index=7},},p={{p89=2,index=8},{p20=20,index=9},{p19=100,index=10},}},
    l33={u={{r1=10897920,index=1},{r2=8173440,index=2},{r3=5448960,index=3},{r4=2724480,index=4},{gold=2724480,index=5},{exp=7239050,index=6},{gems=220,index=7},},p={{p89=2,index=8},{p20=20,index=9},{p19=100,index=10},}},
    l34={u={{r1=11404800,index=1},{r2=8553600,index=2},{r3=5702400,index=3},{r4=2851200,index=4},{gold=2851200,index=5},{exp=7837690,index=6},{gems=220,index=7},},p={{p89=2,index=8},{p20=20,index=9},{p19=100,index=10},}},
    l35={u={{r1=11923200,index=1},{r2=8942400,index=2},{r3=5961600,index=3},{r4=2980800,index=4},{gold=2980800,index=5},{exp=8468460,index=6},{gems=220,index=7},},p={{p89=2,index=8},{p20=20,index=9},{p19=100,index=10},}},
    l36={u={{r1=12451200,index=1},{r2=9339840,index=2},{r3=6226560,index=3},{r4=3113280,index=4},{gold=3113280,index=5},{exp=9132200,index=6},{gems=220,index=7},},p={{p89=2,index=8},{p20=20,index=9},{p19=100,index=10},}},
    l37={u={{r1=12994560,index=1},{r2=9745920,index=2},{r3=6497280,index=3},{r4=3248640,index=4},{gold=3248640,index=5},{exp=9829750,index=6},{gems=220,index=7},},p={{p89=2,index=8},{p20=20,index=9},{p19=100,index=10},}},
    l38={u={{r1=13547520,index=1},{r2=10160640,index=2},{r3=6773760,index=3},{r4=3386880,index=4},{gold=3386880,index=5},{exp=10561950,index=6},{gems=220,index=7},},p={{p89=2,index=8},{p20=20,index=9},{p19=100,index=10},}},
    l39={u={{r1=14112000,index=1},{r2=10584000,index=2},{r3=7056000,index=3},{r4=3528000,index=4},{gold=3528000,index=5},{exp=11329640,index=6},{gems=220,index=7},},p={{p89=2,index=8},{p20=20,index=9},{p19=100,index=10},}},
    l40={u={{r1=14688000,index=1},{r2=11016000,index=2},{r3=7344000,index=3},{r4=3672000,index=4},{gold=3672000,index=5},{exp=12133660,index=6},{gems=280,index=7},},p={{p89=2,index=8},{p20=25,index=9},{p19=130,index=10},}},
    l41={u={{r1=15225600,index=1},{r2=11452800,index=2},{r3=7641600,index=3},{r4=3816000,index=4},{gold=3816000,index=5},{exp=12974850,index=6},{gems=280,index=7},},p={{p89=2,index=8},{p20=25,index=9},{p19=130,index=10},}},
    l42={u={{r1=15912000,index=1},{r2=11904000,index=2},{r3=7944000,index=3},{r4=3979200,index=4},{gold=3979200,index=5},{exp=13854050,index=6},{gems=280,index=7},},p={{p89=2,index=8},{p20=25,index=9},{p19=130,index=10},}},
    l43={u={{r1=16459200,index=1},{r2=12374400,index=2},{r3=8246400,index=3},{r4=4118400,index=4},{gold=4118400,index=5},{exp=14772100,index=6},{gems=280,index=7},},p={{p89=2,index=8},{p20=25,index=9},{p19=130,index=10},}},
    l44={u={{r1=17145600,index=1},{r2=12840000,index=2},{r3=8558400,index=3},{r4=4281600,index=4},{gold=4281600,index=5},{exp=15729840,index=6},{gems=280,index=7},},p={{p89=2,index=8},{p20=25,index=9},{p19=130,index=10},}},
    l45={u={{r1=17692800,index=1},{r2=13305600,index=2},{r3=8875200,index=3},{r4=4444800,index=4},{gold=4444800,index=5},{exp=16728110,index=6},{gems=280,index=7},},p={{p89=2,index=8},{p20=25,index=9},{p19=130,index=10},}},
    l46={u={{r1=18379200,index=1},{r2=13852800,index=2},{r3=9192000,index=3},{r4=4608000,index=4},{gold=4608000,index=5},{exp=17767750,index=6},{gems=280,index=7},},p={{p89=2,index=8},{p20=25,index=9},{p19=130,index=10},}},
    l47={u={{r1=19065600,index=1},{r2=14265600,index=2},{r3=9518400,index=3},{r4=4776000,index=4},{gold=4776000,index=5},{exp=18849600,index=6},{gems=280,index=7},},p={{p89=2,index=8},{p20=25,index=9},{p19=130,index=10},}},
    l48={u={{r1=19752000,index=1},{r2=14812800,index=2},{r3=9864000,index=3},{r4=4939200,index=4},{gold=4939200,index=5},{exp=19974500,index=6},{gems=280,index=7},},p={{p89=2,index=8},{p20=25,index=9},{p19=130,index=10},}},
    l49={u={{r1=20438400,index=1},{r2=15360000,index=2},{r3=10190400,index=3},{r4=5102400,index=4},{gold=5102400,index=5},{exp=21143290,index=6},{gems=280,index=7},},p={{p89=2,index=8},{p20=25,index=9},{p19=130,index=10},}},
    l50={u={{r1=21120000,index=1},{r2=15772800,index=2},{r3=10550400,index=3},{r4=5270400,index=4},{gold=5270400,index=5},{exp=22356810,index=6},{gems=340,index=7},},p={{p89=2,index=8},{p20=30,index=9},{p19=160,index=10},}},
    l51={u={{r1=21840000,index=1},{r2=16320000,index=2},{r3=10944000,index=3},{r4=5472000,index=4},{gold=5472000,index=5},{exp=23615900,index=6},{gems=340,index=7},},p={{p89=2,index=8},{p20=30,index=9},{p19=160,index=10},}},
    l52={u={{r1=22560000,index=1},{r2=16848000,index=2},{r3=11328000,index=3},{r4=5664000,index=4},{gold=5664000,index=5},{exp=24921400,index=6},{gems=340,index=7},},p={{p89=2,index=8},{p20=30,index=9},{p19=160,index=10},}},
    l53={u={{r1=23280000,index=1},{r2=17376000,index=2},{r3=11712000,index=3},{r4=5856000,index=4},{gold=5856000,index=5},{exp=26274150,index=6},{gems=340,index=7},},p={{p89=2,index=8},{p20=30,index=9},{p19=160,index=10},}},
    l54={u={{r1=23952000,index=1},{r2=17904000,index=2},{r3=12048000,index=3},{r4=6048000,index=4},{gold=6048000,index=5},{exp=27674990,index=6},{gems=340,index=7},},p={{p89=2,index=8},{p20=30,index=9},{p19=160,index=10},}},
    l55={u={{r1=24624000,index=1},{r2=18432000,index=2},{r3=12384000,index=3},{r4=6240000,index=4},{gold=6240000,index=5},{exp=29124760,index=6},{gems=340,index=7},},p={{p89=2,index=8},{p20=30,index=9},{p19=160,index=10},}},
    l56={u={{r1=25296000,index=1},{r2=18912000,index=2},{r3=12720000,index=3},{r4=6432000,index=4},{gold=6432000,index=5},{exp=36836100,index=6},{gems=340,index=7},},p={{p89=2,index=8},{p20=30,index=9},{p19=160,index=10},}},
    l57={u={{r1=25920000,index=1},{r2=19392000,index=2},{r3=13056000,index=3},{r4=6624000,index=4},{gold=6624000,index=5},{exp=70000000,index=6},{gems=340,index=7},},p={{p89=2,index=8},{p20=30,index=9},{p19=160,index=10},}},
    l58={u={{r1=26544000,index=1},{r2=19872000,index=2},{r3=13392000,index=3},{r4=6816000,index=4},{gold=6816000,index=5},{exp=105000000,index=6},{gems=340,index=7},},p={{p89=2,index=8},{p20=30,index=9},{p19=160,index=10},}},
    l59={u={{r1=27168000,index=1},{r2=20304000,index=2},{r3=13728000,index=3},{r4=7008000,index=4},{gold=7008000,index=5},{exp=140000000,index=6},{gems=340,index=7},},p={{p89=2,index=8},{p20=30,index=9},{p19=160,index=10},}},
    l60={u={{r1=27744000,index=1},{r2=20736000,index=2},{r3=14016000,index=3},{r4=7152000,index=4},{gold=7152000,index=5},{exp=175000000,index=6},{gems=400,index=7},},p={{p90=2,index=8},{p20=35,index=9},{p19=190,index=10},}},
    l61={u={{r1=28320000,index=1},{r2=21168000,index=2},{r3=14304000,index=3},{r4=7296000,index=4},{gold=7296000,index=5},{exp=210000000,index=6},{gems=400,index=7},},p={{p90=2,index=8},{p20=35,index=9},{p19=190,index=10},}},
    l62={u={{r1=28848000,index=1},{r2=21600000,index=2},{r3=14592000,index=3},{r4=7440000,index=4},{gold=7440000,index=5},{exp=245000000,index=6},{gems=400,index=7},},p={{p90=2,index=8},{p20=35,index=9},{p19=190,index=10},}},
    l63={u={{r1=29376000,index=1},{r2=21984000,index=2},{r3=14880000,index=3},{r4=7584000,index=4},{gold=7584000,index=5},{exp=280000000,index=6},{gems=400,index=7},},p={{p90=2,index=8},{p20=35,index=9},{p19=190,index=10},}},
    l64={u={{r1=29904000,index=1},{r2=22368000,index=2},{r3=15168000,index=3},{r4=7728000,index=4},{gold=7728000,index=5},{exp=315000000,index=6},{gems=400,index=7},},p={{p90=2,index=8},{p20=35,index=9},{p19=190,index=10},}},
    l65={u={{r1=30384000,index=1},{r2=22752000,index=2},{r3=15408000,index=3},{r4=7872000,index=4},{gold=7872000,index=5},{exp=350000000,index=6},{gems=400,index=7},},p={{p90=2,index=8},{p20=35,index=9},{p19=190,index=10},}},
    l66={u={{r1=30864000,index=1},{r2=23088000,index=2},{r3=15648000,index=3},{r4=8016000,index=4},{gold=8016000,index=5},{exp=350000000,index=6},{gems=400,index=7},},p={{p90=2,index=8},{p20=35,index=9},{p19=190,index=10},}},
    l67={u={{r1=31296000,index=1},{r2=23424000,index=2},{r3=15888000,index=3},{r4=8160000,index=4},{gold=8160000,index=5},{exp=350000000,index=6},{gems=400,index=7},},p={{p90=2,index=8},{p20=35,index=9},{p19=190,index=10},}},
    l68={u={{r1=31728000,index=1},{r2=23760000,index=2},{r3=16128000,index=3},{r4=8304000,index=4},{gold=8304000,index=5},{exp=350000000,index=6},{gems=400,index=7},},p={{p90=2,index=8},{p20=35,index=9},{p19=190,index=10},}},
    l69={u={{r1=32160000,index=1},{r2=24096000,index=2},{r3=16368000,index=3},{r4=8448000,index=4},{gold=8448000,index=5},{exp=350000000,index=6},{gems=400,index=7},},p={{p90=2,index=8},{p20=35,index=9},{p19=190,index=10},}},
    l70={u={{r1=32544000,index=1},{r2=24384000,index=2},{r3=16608000,index=3},{r4=8592000,index=4},{gold=8592000,index=5},{exp=350000000,index=6},{gems=460,index=7},},p={{p90=2,index=8},{p20=40,index=9},{p19=220,index=10},}},
    l71={u={{r1=32544000,index=1},{r2=24384000,index=2},{r3=16608000,index=3},{r4=8592000,index=4},{gold=8592000,index=5},{exp=350000000,index=6},{gems=460,index=7},},p={{p90=2,index=8},{p20=40,index=9},{p19=220,index=10},}},
    l72={u={{r1=32544000,index=1},{r2=24384000,index=2},{r3=16608000,index=3},{r4=8592000,index=4},{gold=8592000,index=5},{exp=350000000,index=6},{gems=460,index=7},},p={{p90=2,index=8},{p20=40,index=9},{p19=220,index=10},}},
    l73={u={{r1=32544000,index=1},{r2=24384000,index=2},{r3=16608000,index=3},{r4=8592000,index=4},{gold=8592000,index=5},{exp=350000000,index=6},{gems=460,index=7},},p={{p90=2,index=8},{p20=40,index=9},{p19=220,index=10},}},
    l74={u={{r1=32544000,index=1},{r2=24384000,index=2},{r3=16608000,index=3},{r4=8592000,index=4},{gold=8592000,index=5},{exp=350000000,index=6},{gems=460,index=7},},p={{p90=2,index=8},{p20=40,index=9},{p19=220,index=10},}},
    l75={u={{r1=32544000,index=1},{r2=24384000,index=2},{r3=16608000,index=3},{r4=8592000,index=4},{gold=8592000,index=5},{exp=350000000,index=6},{gems=460,index=7},},p={{p90=2,index=8},{p20=40,index=9},{p19=220,index=10},}},
    l76={u={{r1=32544000,index=1},{r2=24384000,index=2},{r3=16608000,index=3},{r4=8592000,index=4},{gold=8592000,index=5},{exp=350000000,index=6},{gems=460,index=7},},p={{p90=2,index=8},{p20=40,index=9},{p19=220,index=10},}},
    l77={u={{r1=32544000,index=1},{r2=24384000,index=2},{r3=16608000,index=3},{r4=8592000,index=4},{gold=8592000,index=5},{exp=350000000,index=6},{gems=460,index=7},},p={{p90=2,index=8},{p20=40,index=9},{p19=220,index=10},}},
    l78={u={{r1=32544000,index=1},{r2=24384000,index=2},{r3=16608000,index=3},{r4=8592000,index=4},{gold=8592000,index=5},{exp=350000000,index=6},{gems=460,index=7},},p={{p90=2,index=8},{p20=40,index=9},{p19=220,index=10},}},
    l79={u={{r1=32544000,index=1},{r2=24384000,index=2},{r3=16608000,index=3},{r4=8592000,index=4},{gold=8592000,index=5},{exp=350000000,index=6},{gems=460,index=7},},p={{p90=2,index=8},{p20=40,index=9},{p19=220,index=10},}},
    l80={u={{r1=32544000,index=1},{r2=24384000,index=2},{r3=16608000,index=3},{r4=8592000,index=4},{gold=8592000,index=5},{exp=350000000,index=6},{gems=520,index=7},},p={{p90=2,index=8},{p20=45,index=9},{p19=250,index=10},}},
    },
            box2={p={{p20=5,index=1},{p47=10,index=2}},e={{p6=10,index=3},{p3=20,index=4}}},
            rewardTank=10053,
            staybehindreward ={
                {userinfo_gems=20,props_p20=1},
            },
            totalreward = {
                {props_p19=1},
            },
            need = 10,
            minlevel = 10,
        },  
    },

    --配件进化，改造配件不降级的活动
    accessoryEvolution={
        serverreward={
            maxBuyTime=3,
            moneyDecrease=0.15,
            originPrice=12000,
            price=3588
        }
    },
    --攻击补给线伤害增加，重置补给线价格降低的活动
    accessoryFight={
        serverreward={
            reducePrice=0.5,
            powerAdd=0.3
        }
    },
    --军团金币捐献收益翻倍的活动
    allianceDonate={
        serverreward={
            percent=0.5
        }
    },
    equipSearchII={
        -- 排行奖励（前10名）
        r = {
            {p={p90=2},e={f0=3}},--1 先进配件箱 * 2  万能碎片 * 3
            {p={p90=1},e={f0=3}},--2 先进配件箱 * 1  万能碎片 * 3
            {p={p90=1},e={f0=1}},--3 先进配件箱 * 1  万能碎片 * 1
            {p={p89=2},e={f0=1}},--4~5 精良配件箱 * 2  万能碎片 * 1
            {p={p89=2},e={p6=5}},--6~10 精良配件箱 * 2 工具箱 * 5
        },
        -- 进行排行需要的最低积分
        rankPoint = 300,
        -- 奖池
        pool={
            {index=1,aid="f66",content={      p={ {p181=1,index=1,wz={6,10},},    {p193=1,index=2,wz={6,10},},    {p205=1,index=3,wz={6,10},},    {p217=1,index=4,wz={6,10}},   {p352=1,index=5,wz={6,10}},   {p356=1,index=6,wz={6,10}},    },},},  
            {index=2,aid="f74",content={      p={ {p184=1,index=1,wz={6,10},},    {p196=1,index=2,wz={6,10},},    {p208=1,index=3,wz={6,10},},    {p220=1,index=4,wz={6,10}},   {p360=1,index=5,wz={6,10}},   {p364=1,index=6,wz={6,10},    },},},},  
            {index=3,aid="f82",content={    p={ {p187=1,index=1,wz={6,10},},    {p199=1,index=2,wz={6,10},},    {p211=1,index=3,wz={6,10},},    {p223=1,index=4,wz={6,10}},   {p368=1,index=5,wz={6,10}},   {p372=1,index=6,wz={6,10}},     },},},  
            {index=4,aid="f90",content={    p={ {p190=1,index=1,wz={6,10},},    {p202=1,index=2,wz={6,10},},    {p214=1,index=3,wz={6,10},},    {p226=1,index=4,wz={6,10}},   {p376=1,index=5,wz={6,10}},   {p380=1,index=6,wz={6,10}},     },},},  
            {index=5,aid="p3",content={ e={ {p3=5,index=1,wz={3,5},},               },},},  
            {index=6,aid="f70",content={    p={ {p181=2,index=1,wz={12,20},},   {p193=2,index=2,wz={12,20},},   {p205=2,index=3,wz={12,20},},   {p217=2,index=4,wz={12,20}},   {p352=2,index=5,wz={12,20}},   {p356=2,index=6,wz={12,20}},   },},},  
            {index=7,aid="f78",content={    p={ {p184=2,index=1,wz={12,20},},   {p196=2,index=2,wz={12,20},},   {p208=2,index=3,wz={12,20},},   {p220=2,index=4,wz={12,20}},   {p360=2,index=5,wz={12,20}},   {p364=2,index=6,wz={12,20}},   },},},  
            {index=8,aid="f86",content={    p={ {p187=2,index=1,wz={12,20},},   {p199=2,index=2,wz={12,20},},   {p211=2,index=3,wz={12,20},},   {p223=2,index=4,wz={12,20}},   {p368=2,index=5,wz={12,20}},   {p372=2,index=6,wz={12,20}},   },},},  
            {index=9,aid="f94",content={    p={ {p190=2,index=1,wz={12,20},},   {p202=2,index=2,wz={12,20},},   {p214=2,index=3,wz={12,20},},   {p226=2,index=4,wz={12,20}},   {p376=2,index=5,wz={12,20}},   {p380=2,index=6,wz={12,20}},   },},},  
            {index=10,aid="p2",content={    e={ {p2=2,index=1,wz={6,10},},              },},},  
            {index=11,aid="f66",content={   p={ {p181=3,index=1,wz={18,30},},   {p193=3,index=2,wz={18,30},},   {p205=3,index=3,wz={18,30},},   {p217=3,index=4,wz={18,30}},   {p352=3,index=5,wz={18,30}},   {p356=3,index=6,wz={18,30}},   },},},  
            {index=12,aid="f74",content={   p={ {p184=3,index=1,wz={18,30},},   {p196=3,index=2,wz={18,30},},   {p208=3,index=3,wz={18,30},},   {p220=3,index=4,wz={18,30}},   {p360=3,index=5,wz={18,30}},   {p364=3,index=6,wz={18,30}},   },},},  
            {index=13,aid="f82",content={   p={ {p187=3,index=1,wz={18,30},},   {p199=3,index=2,wz={18,30},},   {p211=3,index=3,wz={18,30},},   {p223=3,index=4,wz={18,30}},   {p368=3,index=5,wz={18,30}},   {p372=3,index=6,wz={18,30}},   },},},  
            {index=14,aid="f90",content={   p={ {p190=3,index=1,wz={18,30},},   {p202=3,index=2,wz={18,30},},   {p214=3,index=3,wz={18,30},},   {p226=3,index=4,wz={18,30}},   {p376=3,index=5,wz={18,30}},   {p380=3,index=6,wz={18,30}},   },},},  
            {index=15,aid="p1",content={    e={ {p1=1,index=1,wz={6,10},},              },},},  
            {index=16,aid="f71",content={   p={ {p182=1,index=1,wz={24,40},},   {p194=1,index=2,wz={24,40},},   {p206=1,index=3,wz={24,40},},   {p218=1,index=4,wz={24,40}}, {p353=1,index=4,wz={24,40}}, {p357=1,index=4,wz={24,40},},   },},},  
            {index=17,aid="f79",content={   p={ {p185=1,index=1,wz={24,40},},   {p197=1,index=2,wz={24,40},},   {p209=1,index=3,wz={24,40},},   {p221=1,index=4,wz={24,40}}, {p361=1,index=4,wz={24,40}}, {p365=1,index=4,wz={24,40},},   },},},  
            {index=18,aid="f87",content={   p={ {p188=1,index=1,wz={24,40},},   {p200=1,index=2,wz={24,40},},   {p212=1,index=3,wz={24,40},},   {p224=1,index=4,wz={24,40}},     {p369=1,index=4,wz={24,40}}, {p373=1,index=4,wz={24,40},},   },},},  
            {index=19,aid="f95",content={   p={ {p191=1,index=1,wz={24,40},},   {p203=1,index=2,wz={24,40},},   {p215=1,index=3,wz={24,40},},   {p227=1,index=4,wz={24,40}},     {p377=1,index=4,wz={24,40}}, {p381=1,index=4,wz={24,40},},   },},},  
            {index=20,aid="f0",content={    p={ {p230=1,index=1,wz={48,80},},               },},},  
        },  
        showIconList={p={{p230=1,index=1},{p230=1,index=1},{p227=1,index=1},{p562=1,index=1},},},
        --探索1次花费
        oneCost={1,58},
        --探索10次花费   91折
        tenCost={10,{580,528},},
        
    },

    tendaysLogin=
    {
        award={
            {award={u={{gems=1000,index=1}},p={{p2=1,index=2},{p272=1,index=3}},o={{a10002=5,index=4}}}},
            {award={u={{gems=1000,index=1}},p={{p20=5,index=2},{p272=5,index=3}},o={{a10003=10,index=4}}}},
            {award={u={{gems=500,index=1}},p={{p15=1,index=2},{p47=5,index=3},{p102=1,index=4}}}},
            {award={u={{gems=500,index=1}},p={{p14=3,index=2},{p272=6,index=3}},o={{a10013=20,index=4}}}},
            {award={u={{gems=500,index=1}},p={{p3=1,index=2},{p47=5,index=3},{p118=1,index=4}}}},
            {award={u={{gems=600,index=1}},p={{p19=100,index=2},{p273=2,index=3}},o={{a10023=30,index=4}}}},
            {award={u={{gems=700,index=1}},p={{p20=10,index=2},{p47=10,index=3},{p106=1,index=4}}}},
            {award={u={{gems=800,index=1}},p={{p16=1,index=2},{p273=3,index=3}},o={{a10033=50,index=4}}}},
            {award={u={{gems=900,index=1}},p={{p45=1,index=2},{p47=10,index=3},{p154=1,index=4}}}},
            {award={u={{gems=1000,index=1}},p={{p5=1,index=2},{p274=1,index=3}},o={{a10004=50,index=4}}}},
        },

    },


     equipSearchIII={
        -- 排行奖励（前10名）
        r = {
            {p={p90=2},e={f0=3}},--1 先进配件箱 * 2  万能碎片 * 3
            {p={p90=1},e={f0=3}},--2 先进配件箱 * 1  万能碎片 * 3
            {p={p90=1},e={f0=1}},--3 先进配件箱 * 1  万能碎片 * 1
            {p={p89=2},e={f0=1}},--4~5 精良配件箱 * 2  万能碎片 * 1
            {p={p89=2},e={p6=5}},--6~10 精良配件箱 * 2 工具箱 * 5
        },
        -- 进行排行需要的最低积分
        rankPoint = 300,
-- 奖池
        pool={
        {index=1,aid="f98",content={p={{p181=1,index=1,wz={6,10},},{p193=1,index=2,wz={6,10},},{p205=1,index=3,wz={6,10},},{p217=1,index=4,wz={6,10}},{p352=1,index=5,wz={6,10}},{p356=1,index=6,wz={6,10}},{p533=1,index=7,wz={6,10}},{p537=1,index=8,wz={6,10}},},},},
        {index=2,aid="f106",content={p={{p184=1,index=1,wz={6,10},},{p196=1,index=2,wz={6,10},},{p208=1,index=3,wz={6,10},},{p220=1,index=4,wz={6,10}},{p360=1,index=5,wz={6,10}},{p364=1,index=6,wz={6,10}},{p541=1,index=7,wz={6,10}},{p545=1,index=8,wz={6,10}},},},},
        {index=3,aid="f114",content={p={{p187=1,index=1,wz={6,10},},{p199=1,index=2,wz={6,10},},{p211=1,index=3,wz={6,10},},{p223=1,index=4,wz={6,10}},{p368=1,index=5,wz={6,10}},{p372=1,index=6,wz={6,10}},{p549=1,index=7,wz={6,10}},{p553=1,index=8,wz={6,10}},},},},
        {index=4,aid="f122",content={p={{p190=1,index=1,wz={6,10},},{p202=1,index=2,wz={6,10},},{p214=1,index=3,wz={6,10},},{p226=1,index=4,wz={6,10}},{p376=1,index=5,wz={6,10}},{p380=1,index=6,wz={6,10}},{p557=1,index=7,wz={6,10}},{p561=1,index=8,wz={6,10}},},},},
        {index=5,aid="p3",content={e={{p3=5,index=1,wz={3,5},},},},},
        {index=6,aid="f98",content={p={{p181=2,index=1,wz={12,20},},{p193=2,index=2,wz={12,20},},{p205=2,index=3,wz={12,20},},{p217=2,index=4,wz={12,20}},{p352=2,index=5,wz={12,20}},{p356=2,index=6,wz={12,20}},{p533=2,index=7,wz={6,10}},{p537=2,index=8,wz={6,10}}},},},
        {index=7,aid="f106",content={p={{p184=2,index=1,wz={12,20},},{p196=2,index=2,wz={12,20},},{p208=2,index=3,wz={12,20},},{p220=2,index=4,wz={12,20}},{p360=2,index=5,wz={12,20}},{p364=2,index=6,wz={12,20}},{p541=2,index=7,wz={6,10}},{p545=2,index=8,wz={6,10}}},},},
        {index=8,aid="f114",content={p={{p187=2,index=1,wz={12,20},},{p199=2,index=2,wz={12,20},},{p211=2,index=3,wz={12,20},},{p223=2,index=4,wz={12,20}},{p368=2,index=5,wz={12,20}},{p372=2,index=6,wz={12,20}},{p549=2,index=7,wz={6,10}},{p553=2,index=8,wz={6,10}}},},},
        {index=9,aid="f122",content={p={{p190=2,index=1,wz={12,20},},{p202=2,index=2,wz={12,20},},{p214=2,index=3,wz={12,20},},{p226=2,index=4,wz={12,20}},{p376=2,index=5,wz={12,20}},{p380=2,index=6,wz={12,20}},{p557=2,index=7,wz={6,10}},{p561=2,index=8,wz={6,10}}},},},
        {index=10,aid="p2",content={e={{p2=2,index=1,wz={6,10},},},},},
        {index=11,aid="f98",content={p={{p181=3,index=1,wz={18,30},},{p193=3,index=2,wz={18,30},},{p205=3,index=3,wz={18,30},},{p217=3,index=4,wz={18,30}},{p352=3,index=5,wz={18,30}},{p356=3,index=6,wz={18,30}},{p533=3,index=7,wz={6,10}},{p537=3,index=8,wz={6,10}}},},},
        {index=12,aid="f106",content={p={{p184=3,index=1,wz={18,30},},{p196=3,index=2,wz={18,30},},{p208=3,index=3,wz={18,30},},{p220=3,index=4,wz={18,30}},{p360=3,index=5,wz={18,30}},{p364=3,index=6,wz={18,30}},{p541=3,index=7,wz={6,10}},{p545=3,index=8,wz={6,10}}},},},
        {index=13,aid="f114",content={p={{p187=3,index=1,wz={18,30},},{p199=3,index=2,wz={18,30},},{p211=3,index=3,wz={18,30},},{p223=3,index=4,wz={18,30}},{p368=3,index=5,wz={18,30}},{p372=3,index=6,wz={18,30}},{p549=3,index=7,wz={6,10}},{p553=3,index=8,wz={6,10}}},},},
        {index=14,aid="f122",content={p={{p190=3,index=1,wz={18,30},},{p202=3,index=2,wz={18,30},},{p214=3,index=3,wz={18,30},},{p226=3,index=4,wz={18,30}},{p376=3,index=5,wz={18,30}},{p380=3,index=6,wz={18,30}},{p557=3,index=7,wz={6,10}},{p561=3,index=8,wz={6,10}}},},},
        {index=15,aid="p1",content={e={{p1=1,index=1,wz={6,10},},},},},
        {index=16,aid="f99",content={p={{p182=1,index=1,wz={24,40},},{p194=1,index=2,wz={24,40},},{p206=1,index=3,wz={24,40},},{p218=1,index=4,wz={24,40}},{p353=1,index=4,wz={24,40}},{p357=1,index=4,wz={24,40}},{p534=1,index=7,wz={24,40}},{p538=1,index=8,wz={24,40}}},},},
        {index=17,aid="f107",content={p={{p185=1,index=1,wz={24,40},},{p197=1,index=2,wz={24,40},},{p209=1,index=3,wz={24,40},},{p221=1,index=4,wz={24,40}},{p361=1,index=4,wz={24,40}},{p365=1,index=4,wz={24,40}},{p542=1,index=7,wz={24,40}},{p546=1,index=8,wz={24,40}}},},},
        {index=18,aid="f115",content={p={{p188=1,index=1,wz={24,40},},{p200=1,index=2,wz={24,40},},{p212=1,index=3,wz={24,40},},{p224=1,index=4,wz={24,40}},{p369=1,index=4,wz={24,40}},{p373=1,index=4,wz={24,40}},{p550=1,index=7,wz={24,40}},{p554=1,index=8,wz={24,40}}},},},
        {index=19,aid="f123",content={p={{p191=1,index=1,wz={24,40},},{p203=1,index=2,wz={24,40},},{p215=1,index=3,wz={24,40},},{p227=1,index=4,wz={24,40}},{p377=1,index=4,wz={24,40}},{p381=1,index=4,wz={24,40}},{p558=1,index=7,wz={24,40}},{p562=1,index=8,wz={24,40}}},},},
        {index=20,aid="f0",content={p={{p230=1,index=1,wz={48,80},},},},},
        },   
        
        showIconList={p={{p230=1,index=1},{p534=1,index=11},{p538=1,index=12},{p542=1,index=13},{p546=1,index=14},{p550=1,index=15},{p554=1,index=16},{p558=1,index=17},{p562=1,index=18},{p353=1,index=19},{p357=1,index=20},{p361=1,index=21},{p365=1,index=22},{p369=1,index=23},{p373=1,index=24},{p377=1,index=25},{p381=1,index=26},{p182=1,index=27},{p194=1,index=28},{p206=1,index=29},{p218=1,index=30},{p185=1,index=31},{p197=1,index=32},{p209=1,index=33},{p221=1,index=34},{p188=1,index=35},{p200=1,index=36},{p212=1,index=37},{p224=1,index=38},{p191=1,index=39},{p203=1,index=40},{p215=1,index=41},{p227=1,index=42},{p533=1,index=51},{p537=1,index=52},{p541=1,index=53},{p545=1,index=54},{p549=1,index=55},{p553=1,index=56},{p557=1,index=57},{p561=1,index=58},{p352=1,index=59},{p356=1,index=60},{p360=1,index=61},{p364=1,index=62},{p368=1,index=63},{p372=1,index=64},{p376=1,index=65},{p380=1,index=66},{p181=1,index=67},{p193=1,index=68},{p205=1,index=69},{p217=1,index=70},{p184=1,index=71},{p196=1,index=72},{p208=1,index=73},{p220=1,index=74},{p187=1,index=75},{p199=1,index=76},{p211=1,index=77},{p223=1,index=78},{p190=1,index=79},{p202=1,index=80},{p214=1,index=81},{p226=1,index=82},},e={{p1=1,index=50},{p2=2,index=91},{p3=5,index=92},},},

--探索1次花费
        oneCost={1,58},
        --探索10次花费   91折
        tenCost={10,{580,528},},
        
    },

     equipSearchIV={
        -- 排行奖励（前10名）
        r = {
            {p={p90=2},e={f0=3}},--1 先进配件箱 * 2  万能碎片 * 3
            {p={p90=1},e={f0=3}},--2 先进配件箱 * 1  万能碎片 * 3
            {p={p90=1},e={f0=1}},--3 先进配件箱 * 1  万能碎片 * 1
            {p={p89=2},e={f0=1}},--4~5 精良配件箱 * 2  万能碎片 * 1
            {p={p89=2},e={p6=5}},--6~10 精良配件箱 * 2 工具箱 * 5
        },
        -- 进行排行需要的最低积分
        rankPoint = 300,
-- 奖池
        pool={
        {index=1,aid="f98",content={p={{p181=1,index=1,wz={6,10},},{p193=1,index=2,wz={6,10},},{p205=1,index=3,wz={6,10},},{p217=1,index=4,wz={6,10}},{p352=1,index=5,wz={6,10}},{p356=1,index=6,wz={6,10}},{p533=1,index=7,wz={6,10}},{p537=1,index=8,wz={6,10}},},},},
        {index=2,aid="f106",content={p={{p184=1,index=1,wz={6,10},},{p196=1,index=2,wz={6,10},},{p208=1,index=3,wz={6,10},},{p220=1,index=4,wz={6,10}},{p360=1,index=5,wz={6,10}},{p364=1,index=6,wz={6,10}},{p541=1,index=7,wz={6,10}},{p545=1,index=8,wz={6,10}},},},},
        {index=3,aid="f114",content={p={{p187=1,index=1,wz={6,10},},{p199=1,index=2,wz={6,10},},{p211=1,index=3,wz={6,10},},{p223=1,index=4,wz={6,10}},{p368=1,index=5,wz={6,10}},{p372=1,index=6,wz={6,10}},{p549=1,index=7,wz={6,10}},{p553=1,index=8,wz={6,10}},},},},
        {index=4,aid="f122",content={p={{p190=1,index=1,wz={6,10},},{p202=1,index=2,wz={6,10},},{p214=1,index=3,wz={6,10},},{p226=1,index=4,wz={6,10}},{p376=1,index=5,wz={6,10}},{p380=1,index=6,wz={6,10}},{p557=1,index=7,wz={6,10}},{p561=1,index=8,wz={6,10}},},},},
        {index=5,aid="p3",content={e={{p3=5,index=1,wz={3,5},},},},},
        {index=6,aid="f98",content={p={{p181=2,index=1,wz={12,20},},{p193=2,index=2,wz={12,20},},{p205=2,index=3,wz={12,20},},{p217=2,index=4,wz={12,20}},{p352=2,index=5,wz={12,20}},{p356=2,index=6,wz={12,20}},{p533=2,index=7,wz={6,10}},{p537=2,index=8,wz={6,10}}},},},
        {index=7,aid="f106",content={p={{p184=2,index=1,wz={12,20},},{p196=2,index=2,wz={12,20},},{p208=2,index=3,wz={12,20},},{p220=2,index=4,wz={12,20}},{p360=2,index=5,wz={12,20}},{p364=2,index=6,wz={12,20}},{p541=2,index=7,wz={6,10}},{p545=2,index=8,wz={6,10}}},},},
        {index=8,aid="f114",content={p={{p187=2,index=1,wz={12,20},},{p199=2,index=2,wz={12,20},},{p211=2,index=3,wz={12,20},},{p223=2,index=4,wz={12,20}},{p368=2,index=5,wz={12,20}},{p372=2,index=6,wz={12,20}},{p549=2,index=7,wz={6,10}},{p553=2,index=8,wz={6,10}}},},},
        {index=9,aid="f122",content={p={{p190=2,index=1,wz={12,20},},{p202=2,index=2,wz={12,20},},{p214=2,index=3,wz={12,20},},{p226=2,index=4,wz={12,20}},{p376=2,index=5,wz={12,20}},{p380=2,index=6,wz={12,20}},{p557=2,index=7,wz={6,10}},{p561=2,index=8,wz={6,10}}},},},
        {index=10,aid="p2",content={e={{p2=2,index=1,wz={6,10},},},},},
        {index=11,aid="f98",content={p={{p181=3,index=1,wz={18,30},},{p193=3,index=2,wz={18,30},},{p205=3,index=3,wz={18,30},},{p217=3,index=4,wz={18,30}},{p352=3,index=5,wz={18,30}},{p356=3,index=6,wz={18,30}},{p533=3,index=7,wz={6,10}},{p537=3,index=8,wz={6,10}}},},},
        {index=12,aid="f106",content={p={{p184=3,index=1,wz={18,30},},{p196=3,index=2,wz={18,30},},{p208=3,index=3,wz={18,30},},{p220=3,index=4,wz={18,30}},{p360=3,index=5,wz={18,30}},{p364=3,index=6,wz={18,30}},{p541=3,index=7,wz={6,10}},{p545=3,index=8,wz={6,10}}},},},
        {index=13,aid="f114",content={p={{p187=3,index=1,wz={18,30},},{p199=3,index=2,wz={18,30},},{p211=3,index=3,wz={18,30},},{p223=3,index=4,wz={18,30}},{p368=3,index=5,wz={18,30}},{p372=3,index=6,wz={18,30}},{p549=3,index=7,wz={6,10}},{p553=3,index=8,wz={6,10}}},},},
        {index=14,aid="f122",content={p={{p190=3,index=1,wz={18,30},},{p202=3,index=2,wz={18,30},},{p214=3,index=3,wz={18,30},},{p226=3,index=4,wz={18,30}},{p376=3,index=5,wz={18,30}},{p380=3,index=6,wz={18,30}},{p557=3,index=7,wz={6,10}},{p561=3,index=8,wz={6,10}}},},},
        {index=15,aid="p1",content={e={{p1=1,index=1,wz={6,10},},},},},
        {index=16,aid="f99",content={p={{p182=1,index=1,wz={24,40},},{p194=1,index=2,wz={24,40},},{p206=1,index=3,wz={24,40},},{p218=1,index=4,wz={24,40}},{p353=1,index=4,wz={24,40}},{p357=1,index=4,wz={24,40}},{p534=1,index=7,wz={24,40}},{p538=1,index=8,wz={24,40}}},},},
        {index=17,aid="f107",content={p={{p185=1,index=1,wz={24,40},},{p197=1,index=2,wz={24,40},},{p209=1,index=3,wz={24,40},},{p221=1,index=4,wz={24,40}},{p361=1,index=4,wz={24,40}},{p365=1,index=4,wz={24,40}},{p542=1,index=7,wz={24,40}},{p546=1,index=8,wz={24,40}}},},},
        {index=18,aid="f115",content={p={{p188=1,index=1,wz={24,40},},{p200=1,index=2,wz={24,40},},{p212=1,index=3,wz={24,40},},{p224=1,index=4,wz={24,40}},{p369=1,index=4,wz={24,40}},{p373=1,index=4,wz={24,40}},{p550=1,index=7,wz={24,40}},{p554=1,index=8,wz={24,40}}},},},
        {index=19,aid="f123",content={p={{p191=1,index=1,wz={24,40},},{p203=1,index=2,wz={24,40},},{p215=1,index=3,wz={24,40},},{p227=1,index=4,wz={24,40}},{p377=1,index=4,wz={24,40}},{p381=1,index=4,wz={24,40}},{p558=1,index=7,wz={24,40}},{p562=1,index=8,wz={24,40}}},},},
        {index=20,aid="f0",content={p={{p230=1,index=1,wz={48,80},},},},},
        },   
        
        showIconList={p={{p230=1,index=1},{p534=1,index=11},{p538=1,index=12},{p542=1,index=13},{p546=1,index=14},{p550=1,index=15},{p554=1,index=16},{p558=1,index=17},{p562=1,index=18},{p353=1,index=19},{p357=1,index=20},{p361=1,index=21},{p365=1,index=22},{p369=1,index=23},{p373=1,index=24},{p377=1,index=25},{p381=1,index=26},{p182=1,index=27},{p194=1,index=28},{p206=1,index=29},{p218=1,index=30},{p185=1,index=31},{p197=1,index=32},{p209=1,index=33},{p221=1,index=34},{p188=1,index=35},{p200=1,index=36},{p212=1,index=37},{p224=1,index=38},{p191=1,index=39},{p203=1,index=40},{p215=1,index=41},{p227=1,index=42},{p533=1,index=51},{p537=1,index=52},{p541=1,index=53},{p545=1,index=54},{p549=1,index=55},{p553=1,index=56},{p557=1,index=57},{p561=1,index=58},{p352=1,index=59},{p356=1,index=60},{p360=1,index=61},{p364=1,index=62},{p368=1,index=63},{p372=1,index=64},{p376=1,index=65},{p380=1,index=66},{p181=1,index=67},{p193=1,index=68},{p205=1,index=69},{p217=1,index=70},{p184=1,index=71},{p196=1,index=72},{p208=1,index=73},{p220=1,index=74},{p187=1,index=75},{p199=1,index=76},{p211=1,index=77},{p223=1,index=78},{p190=1,index=79},{p202=1,index=80},{p214=1,index=81},{p226=1,index=82},},e={{p1=1,index=50},{p2=2,index=91},{p3=5,index=92},},},

--探索1次花费
        oneCost={1,58},
        --探索10次花费   91折
        tenCost={10,{580,468},},
        
    },


    -- vipAction=
    -- { 
    --     totalRecharge={
    --         {cost = 12000, award= {p={{p273=1,index=1},{p267=5,index=2}}}},
    --         {cost = 12000, award= {p={{p273=1,index=1},{p267=5,index=2},{p267=5,index=2}}}}
    --     }, -- 累计充值金额(cost 代表消费金额，award 代表奖励配置)

    --     dayRecharge={
    --         {cost = 1, award= {p={{p273=1,index=1},{p267=5,index=2}}}},
    --         {cost = 1000, award= {p={{p273=1,index=1}}}}
    --     },-- 每日充值金额(cost 代表消费金额，award 代表奖励配置)     
    -- },
    
    --收获日
    harvestDay = {
        rewardRank=10,
        rewardNumTab={3,3,3,1},
    },
    --勤劳致富
    hardGetRich={
        personalGoal={4000000,20000000,60000000,120000000},
    },
	hardGetRich={
        personalGoal={8000000,40000000,120000000,240000000},
    },

    --钢铁之心
    heartOfIron = {
        --指挥中心升到10级
        blevel={name="activity_heartOfIron_name_1",pic="Icon_zhu_ji_di.png",desc="activity_heartOfIron_desc_1",method=1,addBg=false},
        --角色等级升到10级
        ulevel={name="activity_heartOfIron_name_2",pic="player_exp.png",desc="activity_heartOfIron_desc_2",method=2,addBg=false},
        --将任意配件强化到5级
        alevel={name="activity_heartOfIron_name_3",pic="mainBtnAccessory.png",desc="activity_heartOfIron_desc_3",method=3,addBg=true},
        --领取5个军团副本中击杀敌军获得的“军需宝箱”
        acrd={name="activity_heartOfIron_name_4",pic="tech_fight_exp_up.png",desc="activity_heartOfIron_desc_4",method=4,addBg=false},
        --关卡副本获得100个星数
        star={name="activity_heartOfIron_name_5",pic="mainBtnCheckpoint.png",desc="activity_heartOfIron_desc_5",method=5,addBg=true},
        --在“科研中心”将任意科技升到10级
        tech={name="activity_heartOfIron_name_6",pic="Icon_ke_yan_zhong_xin.png",desc="activity_heartOfIron_desc_6",method=6,addBg=false},
        --生产任意“重型”部队100辆
        troops={name="activity_heartOfIron_name_7",pic="Icon_tan_ke_gong_chang.png",desc="activity_heartOfIron_desc_7",method=7,addBg=false},

    },

    miBao={
        s1={name="piece_name_s1",des="piece_des_s",icon="a.png"},
        s2={name="piece_name_s2",des="piece_des_s",icon="b.png"},
        s3={name="piece_name_s3",des="piece_des_s",icon="c.png"},
        s4={name="piece_name_s4",des="piece_des_s",icon="d.png"},
    },

    --中秋狂欢
    autumnCarnival={
        b1={name="activity_AutumnCarnival_gift1",des="activity_AutumnCarnival_giftDesc1",icon="item_baoxiang_03.png"},
        b2={name="activity_AutumnCarnival_gift2",des="activity_AutumnCarnival_giftDesc2",icon="item_baoxiang_05.png"},
        b3={name="activity_AutumnCarnival_gift3",des="activity_AutumnCarnival_giftDesc3",icon="item_commandBox.png"},
        b4={name="activity_AutumnCarnival_gift4",des="activity_AutumnCarnival_giftDesc4",icon="item_baoxiang_04.png"},
        b5={name="activity_AutumnCarnival_gift5",des="activity_AutumnCarnival_giftDesc5",icon="item_developmentBox.png"},
        b6={name="activity_AutumnCarnival_gift6",des="activity_AutumnCarnival_giftDesc6",icon="item_baoxiang_07.png"},
    },

    --中秋狂欢通用版  补给拦截
    supplyIntercept={
        b1={name="activity_SupplyIntercept_gift1",des="activity_SupplyIntercept_giftDesc1",icon="item_baoxiang_03.png"},
        b2={name="activity_SupplyIntercept_gift2",des="activity_SupplyIntercept_giftDesc2",icon="item_baoxiang_05.png"},
        b3={name="activity_SupplyIntercept_gift3",des="activity_SupplyIntercept_giftDesc3",icon="item_commandBox.png"},
        b4={name="activity_SupplyIntercept_gift4",des="activity_SupplyIntercept_giftDesc4",icon="item_baoxiang_04.png"},
        b5={name="activity_SupplyIntercept_gift5",des="activity_SupplyIntercept_giftDesc5",icon="item_developmentBox.png"},
        b6={name="activity_SupplyIntercept_gift6",des="activity_SupplyIntercept_giftDesc6",icon="item_baoxiang_07.png"},
    },
   --共和国之辉
    republicHui={
        m1={name="activity_republicHui_partsName",des="activity_republicHui_partsDesc",icon="iconPiece_59Tank.png"},
    },

    --中秋狂欢通用版  补给拦截
    singles={
        mm_m1={name="activity_singles_token1",des="activity_singles_tokenDesc1",icon="guanggun.png"},
        mm_m2={name="activity_singles_token2",des="activity_singles_tokenDesc2",icon="jiyou.png"},
        mm_m3={name="activity_singles_token3",des="activity_singles_tokenDesc3",icon="nvshen.png"},
    },

    newPlatGift = {
        [1609]={reward={p={{p1118=1,index=1},},},serverReward={props_p1118=1},},
        [1797]={reward={p={{p1136=1,index=1},},},serverReward={props_p1136=1},},
        [1867]={reward={p={{p1147=1,index=1},},},serverReward={props_p1147=1},},
        

        [1802]={reward={p={{p1148=1,index=1},},},serverReward={props_p1148=1},},
        [1803]={reward={p={{p1149=1,index=1},},},serverReward={props_p1149=1},},

    }

}
