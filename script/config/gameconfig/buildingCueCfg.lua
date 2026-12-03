buildingCueCfg={
    --建筑提示
    [11]={   --异星科技  id：1领取  2赠送    index：显示排序   isClick：可否点击 1可以 0不可
        {id=1,index=1,isClick=1,pic="alienTech_tip1.png"},
        {id=2,index=2,isClick=1,pic="alienTech_tip2.png"},
    },
    [15]={   --军团建筑  1:军团协助  2：军团福利  3：军团副本  4：军团申请  5：叛军详情  6：军团事件 7：军团礼包 8：军团集结
        {id=1,index=2,isClick=1,pic="alliance_tip1.png"},
        {id=2,index=4,isClick=1,pic="alliance_tip2.png"},
        {id=3,index=5,isClick=0,pic="alliance_tip3.png"},
        {id=4,index=6,isClick=0,pic="alliance_tip4.png"},
        {id=5,index=7,isClick=0,pic="alliance_tip5.png"},
        {id=6,index=8,isClick=0,pic="alliance_tip6.png"},
        {id=7,index=3,isClick=0,pic="alliance_tip7.png"},
        {id=8,index=9,isClick=0,pic="armyGather_power.png"},
    },
    [12]={   --军事学院  id：1免费抽奖 2装备研究所免费抽奖 index：显示排序   isClick：可否点击 1可以 0不可以
        {id=1,index=1,isClick=0,pic="hero_build_free_lottery.png"},
        {id=2,index=2,isClick=0,pic="hero_equip_free_lottery.png"},
    },
    [16]={   --作战中心  id：1每周一显示海底蓝洞 index：显示排序   isClick：可否点击 1可以 0不可以
        {id=1,index=1,isClick=0,pic="blueCave_buildTipIcon.png"},
        {id=2,index=0,isClick=0,pic="narrowBattle_icon.png"},
    },

    [18]={   --航空基地  id：有空闲的战机革新研究队列
        {id=1,index=1,isClick=0,pic="plane_zjgx_enterIcon.png"},
    },
    
    [101]={   --配件车间  id：1 有可以装配的配件 2仓库有可合成的配件
        {id=1,index=1,isClick=0,pic="accessory_tip1.png"},
        {id=2,index=2,isClick=0,pic="accessory_tip2.png"},
    },

    [105]={   --装甲矩阵  id：1免费低阶抽奖 2免费高阶抽奖 index：显示排序   isClick：显示的底框是方形还是圆形 1圆形 0方形 
        {id=1,index=1,isClick=0,pic="armor_lottery_low.png"},
        {id=2,index=2,isClick=0,pic="armor_lottery_high.png"},
    },
    [104]={   --异星武器  id：1异星护航队列
        {id=1,index=1,isClick=0,pic="alienWeaponTrade_ship.png"},
        {id=2,index=2,isClick=1,pic="tactical_pos1.png"},--是否有组件可升级
        {id=3,index=3,isClick=1,pic="tactical_pos2.png"},--是否有组件可升星
        {id=4,index=4,isClick=1,pic="tactical_pos3.png"},--是否有芯片可进化
        {id=5,index=5,isClick=1,pic="zjtz_small_icon.png"}--组件拓展是否开启
    },
	[107]={   -- 超时空补给舰
        {id=6,index=0,isClick=1,pic="tender_build_icon_3.png"},--有可解锁的补给品
		{id=1,index=1,isClick=1,pic="tender_build_icon_1.png"},--任务完成未领取
        {id=2,index=2,isClick=0,pic="tenderTech_enter_icon.png"},--补给舰科技
		{id=3,index=3,isClick=1,pic="tender_build_icon_2.png"},--生产完成未领取
		{id=4,index=4,isClick=1,pic="tender_build_icon_3.png"},--任务栏已满
		{id=5,index=5,isClick=0,pic="tender_build_icon_3.png"},--正在使用的补给品
	},
    [109]={
        {id=1,index=1,isClick=0,pic="boatRaceShopIcon.png"}, -- 下注期间提示
        {id=2,index=2,isClick=0,pic="boatRace_mainIcon.png"}, -- 比赛期间提示
    },
    [108]={
        {id=1,index=1,isClick=0,pic="warstatue_s9.png"}
    },
    -- 战争指挥部
    [110]={
        {id=1,index=1,isClick=0,pic="warDirect_buildTop4.png"}, -- 每周一星可领奖
        {id=2,index=2,isClick=0,pic="warDirect_buildTop3.png"}, -- 有技能耐久过低，提示修理
        {id=3,index=3,isClick=0,pic="warDirect_buildTop2.png"}, -- 有技能可升级
        {id=4,index=4,isClick=0,pic="warDirect_buildTop1.png"}, -- 建筑可升级
    },
    -- AI
    [111]={
        {id=1,index=1,isClick=0,pic="warDirect_buildTop4.png"}, -- 当有AI部队宝箱生产完成可领取时，建筑顶部有宝箱图标
        {id=2,index=2,isClick=0,pic="aitroops_exp.png"}, -- 当可的领取AI经验满时，建筑顶部有经验图标；
        {id=3,index=3,isClick=0,pic="warDirect_buildTop2.png"}, -- 当AI部队有可强化、升级、突破等操作时，建筑顶部有向上的箭头提示；
    },
    -- 塔防
    [113]={
        {id=1,index=1,isClick=0,pic="warDirect_buildTop4.png"}, -- 有可以收集的挂机奖励
    },
    -- 火线补给
    [115]={
        {id=1,index=1,isClick=0,pic="xsdh_buildTopPao.png"}, -- 开启限时兑换活动
        {id=2,index=2,isClick=0,pic="item_luckyCoins.png"}, -- 幸运币有抽奖次数
        {id=3,index=3,isClick=0,pic="supplyShop_freeRefreshIcon.png"}, -- 火线补给有免费刷新次数
    },

    [118]={
        {id=1,index=1,isClick=1,pic="infostation_buildIcon.png"}, -- 新的一批情报刷新
        {id=2,index=2,isClick=0,pic="infostation_buildIcon.png"}, -- 有未完成的情报
    },
    [120]={
        {id=1,index=1,isClick=1,pic="dormitoryDispatchDone.png"}, -- 派遣完成
    },
    [122]={
        {id=1,index=1,isClick=1,pic="mecha_buildIcon_1.png"}, -- 机甲待组装
        {id=2,index=2,isClick=1,pic="mecha_buildIcon_2.png"}, -- 控制室可升级
    },
    [125]={
        {id=1,index=1,isClick=0,pic="shipformation_buildIcon_1.png"}, -- 可以生产
        {id=2,index=2,isClick=0,pic="shipformation_buildIcon_2.png"}, -- 部署令生产完毕
        {id=3,index=3,isClick=0,pic="shipformation_buildIcon_3.png"}, -- 宝石卸下
        {id=4,index=4,isClick=0,pic="shipformation_buildIcon_4.png"}, -- 编制令生产完毕
    },
    [128]={   --地库（神秘码头）  id：1已解锁船坞改造 2船坞改造能合成武器 3商店抽奖 index：显示排序   isClick：可否点击 1可以 0不可以
        {id=1,index=1,isClick=0,pic="dockRefit_buildTipIcon.png"},
        {id=2,index=2,isClick=0,pic="dockRefit_buildTipIcon.png"},
        {id=3,index=3,isClick=0,pic="dockRefit_buildTipIcon.png"},
    },
}