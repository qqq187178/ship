allianceWar2Cfg={ -- 军团战 2016年 超豪华萌萌加强版本
    minRegistrationFee=500, --军团报名花费
    cdTime=120, --战斗复活时间(s)
    winPointMax=500000, --胜利所需胜利点数
    maxBattleTime=1800, --战斗最大战斗时间
    prepareTime=600, --开战前的准备阶段时长
    mvpDonate=200, --MVP 贡献加成
    winDonate=150, --胜利 贡献结算
    failDonate=50, --失败 贡献结算
    winPointToDonate=0.005, --积分换成贡献
    maxTankDonate=1000, --最大击毁坦克贡献获得
    tankeTransRate=100, --坦克消耗兑换的比例
    tankeDonateFix=0.1, --坦克贡献的比例修正
    startWarTime={{20,0},{20,0},{19,30},{19,30}},
    winExp = {500,300,100,100},   -- 胜利获得的军团经验
    failExp = {500,300,100,100},   -- 失败获得的军团经验
    resourceAddition={200,100,50,50},    --  占领 优化版资源加成
    openDate=1,    --  开启的单双天
    signUpTime={     --  报名时间
        start={9,0},--报名的开始时间 {时,分}
        finish={14,0},--报名的结束时间 {时,分}
    },
    stronghold={ --战斗场景--城池相关配置
        h1={icon="serverWar_building_red.png",name="hold_name1",winPoint=40,x=187,y=601,lanform={1,1}},
        h2={icon="serverWar_building_red.png",name="hold_name2",winPoint=45,x=525,y=406,lanform={2,2}},
        h3={icon="serverWar_building_red.png",name="hold_name3",winPoint=50,x=238,y=240,lanform={1,1}},
        h4={icon="serverWar_building_red.png",name="hold_name4",winPoint=60,x=133,y=339,lanform={2,2}},
        h5={icon="serverWar_building_blue.png",name="hold_name5",winPoint=70,x=432,y=251,lanform={1,1}},
        h6={icon="serverWar_building_blue.png",name="hold_name6",winPoint=75,x=85,y=474,lanform={2,3}},
        h7={icon="serverWar_building_blue.png",name="hold_name7",winPoint=80,x=346,y=600,lanform={1,1}},
        h8={icon="serverWar_building_blue.png",name="hold_name8",winPoint=90,x=565,y=588,lanform={2,2}},
        h9={icon="serverWar_building_base.png",name="hold_name9",winPoint=100,x=319,y=422,lanform={3,3}},
    },
    city={ --报名场景--战场相关配置
        {id=1,icon="serverWar_building_base.png",name="allianceWar_cityName_1",type=1,area=1,pos1={151,370},pos2={180,265}},
        {id=2,icon="serverWar_building_center.png",name="allianceWar_cityName_7",type=2,area=1,pos1={388,324},pos2={393,410}},
        {id=3,icon="serverWar_building_red.png",name="allianceWar_cityName_4",type=3,area=1,pos1={207,298},pos2={131,412}},
        {id=4,icon="serverWar_building_blue.png",name="allianceWar_cityName_8",type=4,area=1,pos1={456,308},pos2={450,265}},
    },
    buffSkill={ --战场buff--科技配置
        b1={
            icon="newBuffIcon1.png",name="buff1Name",des="warbuffdes1",
            maxLv=10,cost=8,per=0.05,donate=5,probability={100,95,90,85,80,75,70,65,60,55}
        },
        b2={
            icon="newBuffIcon2.png",name="buff2Name",des="warbuffdes2",
            maxLv=10,cost=8,per=0.03,donate=5,probability={100,95,90,85,80,75,70,65,60,55}
        },
        b3={
            icon="newBuffIcon3.png",name="buff3Name",des="warbuffdes3",
            maxLv=5,cost=18,per=0.1,donate=10,probability={100,95,90,85,80}
        },
        b4={
            icon="newBuffIcon4.png",name="buff4Name",des="warbuffdes4",
            maxLv=5,cost=18,per=0.05,donate=10,probability={100,95,90,85,80}
        },
    },
    task={ -- 任务目标参数  和 前台描述
        t1={1,"taskDes1"},
        t2={5000,"taskDes2"},
        t3={1,"taskDes3"},
        t4={5,"taskDes3"},
        t5={1,"taskDes5"},
        t6={5,"taskDes5"},
        t7={3,"taskDes7"},
    },
    taskreward={ -- 任务奖励
        { -- NB 场的奖励
            t1={{shipFormation={{p3=150}},am={{exp=6000}}},{shipFormation_p3=150,armor_exp=6000}},
            t2={{shipFormation={{p4=3}},p={{p3360=3}}},{shipFormation_p4=3,props_p3360=3}},
            t3={{shipFormation={{p6=3}},p={{p5193=8}}},{shipFormation_p6=3,props_p5193=8}},
            t4={{shipFormation={{p3=320}},p={{p601=80}}},{shipFormation_p3=320,props_p601=80}},
            t5={{shipFormation={{p5=800}},e={{p3=100}}},{shipFormation_p5=800,accessory_p3=100}},
            t6={{shipFormation={{p6=2}},p={{p19=80}}},{shipFormation_p6=2,props_p19=80}},
            t7={{shipFormation={{p3=150}},p={{p279=15}}},{shipFormation_p3=150,props_p279=15}},
        },
        { -- SB 场的奖励
            t1={{shipFormation={{p3=90}},am={{exp=3600}}},{shipFormation_p3=90,armor_exp=3600}},
            t2={{shipFormation={{p4=3}},p={{p3350=3}}},{shipFormation_p4=3,props_p3350=3}},
            t3={{shipFormation={{p6=1}},p={{p819=8}}},{shipFormation_p6=1,props_p819=8}},
            t4={{shipFormation={{p3=200}},p={{p601=50}}},{shipFormation_p3=200,props_p601=50}},
            t5={{shipFormation={{p5=480}},e={{p3=60}}},{shipFormation_p5=480,accessory_p3=60}},
            t6={{shipFormation={{p6=1}},p={{p19=50}}},{shipFormation_p6=1,props_p19=50}},
            t7={{shipFormation={{p3=90}},p={{p279=9}}},{shipFormation_p3=90,props_p279=9}},
        },
        { -- MINI 场的奖励
            t1={{shipFormation={{p3=30}},am={{exp=1200}}},{shipFormation_p3=30,armor_exp=1200}},
            t2={{shipFormation={{p4=1}},p={{p3350=1}}},{shipFormation_p4=1,props_p3350=1}},
            t3={{shipFormation={{p5=150}},p={{p819=2}}},{shipFormation_p5=150,props_p819=2}},
            t4={{shipFormation={{p3=60}},p={{p601=15}}},{shipFormation_p3=60,props_p601=15}},
            t5={{shipFormation={{p5=160}},e={{p3=20}}},{shipFormation_p5=160,accessory_p3=20}},
            t6={{shipFormation={{p6=1}},p={{p19=15}}},{shipFormation_p6=1,props_p19=15}},
            t7={{shipFormation={{p3=30}},p={{p279=3}}},{shipFormation_p3=30,props_p279=3}},
        },
        { -- MINI 场的奖励
            t1={{shipFormation={{p3=30}},am={{exp=1200}}},{shipFormation_p3=30,armor_exp=1200}},
            t2={{shipFormation={{p4=1}},p={{p3350=1}}},{shipFormation_p4=1,props_p3350=1}},
            t3={{shipFormation={{p5=150}},p={{p819=2}}},{shipFormation_p5=150,props_p819=2}},
            t4={{shipFormation={{p3=60}},p={{p601=15}}},{shipFormation_p3=60,props_p601=15}},
            t5={{shipFormation={{p5=160}},e={{p3=20}}},{shipFormation_p5=160,accessory_p3=20}},
            t6={{shipFormation={{p6=1}},p={{p19=15}}},{shipFormation_p6=1,props_p19=15}},
            t7={{shipFormation={{p3=30}},p={{p279=3}}},{shipFormation_p3=30,props_p279=3}},
        },
    },
    reward1={reward={p={{p975=0,index=1},{p8345=1,index=5}},shiparc={{a1=1,index=2},{a2=4,index=3},{a3=100,index=4}}},serverReward={props_p975=0,shiparc_a1=1,shiparc_a2=4,shiparc_a3=100,props_p8345=1}},
    reward2={reward={p={{p976=0,index=1},{p8346=1,index=5}},shiparc={{a1=1,index=2},{a2=2,index=3},{a3=30,index=4}}},serverReward={props_p976=0,shiparc_a1=1,shiparc_a2=2,shiparc_a3=30,props_p8346=1}},
    reward3={reward={p={{p976=0,index=1},{p8174=4,index=2},{p8175=8,index=3},{p8347=1,index=5}},shiparc={{a3=10,index=4}}},serverReward={props_p976=0,props_p8174=4,props_p8175=8,shiparc_a3=10,props_p8347=1}},
    reward4={reward={p={{p976=0,index=1},{p8174=4,index=2},{p8175=8,index=3},{p8347=1,index=5}},shiparc={{a3=10,index=4}}},serverReward={props_p976=0,props_p8174=4,props_p8175=8,shiparc_a3=10,props_p8347=1}},
    activeReward1={reward={shipFormation={{p4=3,index=1},{p6=5,index=2},{p3=620,index=3},{p5=800,index=4}},p={{p5193=8,index=5},{p3360=3,index=6},{p601=80,index=8}},am={{exp=6000,index=7}}}},
    activeReward2={reward={shipFormation={{p4=3,index=1},{p6=2,index=2},{p3=380,index=3},{p5=480,index=4}},p={{p819=8,index=5},{p3350=3,index=6},{p601=50,index=8}},am={{exp=3600,index=7}}}},
    activeReward3={reward={shipFormation={{p4=1,index=1},{p6=1,index=2},{p3=120,index=3},{p5=310,index=4}},p={{p819=2,index=5},{p3350=1,index=6},{p601=15,index=8}},am={{exp=1200,index=7}}}},
    activeReward4={reward={shipFormation={{p4=1,index=1},{p6=1,index=2},{p3=120,index=3},{p5=310,index=4}},p={{p819=2,index=5},{p3350=1,index=6},{p601=15,index=8}},am={{exp=1200,index=7}}}},
}