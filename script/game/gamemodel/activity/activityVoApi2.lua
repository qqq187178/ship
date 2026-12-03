activityVoApi2={
}

function activityVoApi2:getAcData(type)
    if type == "wdyo" then--无独有偶
        return acLoversDayVo,acLoversDayVoApi,{"acLoversDayVo","acLoversDayVoApi","acLoversDayDialog"}
    elseif type == "bindbaseLeveling" then--绑定升级送礼
        return acBind_BaseLevelingVo,acBind_BaseLevelingVoApi,{"acBind_BaseLevelingVo","acBind_BaseLevelingVoApi","acBind_BaseLevelingDialog"}
    elseif type == "totalRecharge" then--累计充值
        return acTotalRechargeVo,acTotalRechargeVoApi,{"acTotalRechargeVo","acTotalRechargeVoApi","acTotalRechargeDialog"}
    elseif type == "bindTotalRecharge" then--绑定-累计充值
        return acBind_TotalRechargeVo,acBind_TotalRechargeVoApi,{"acBind_TotalRechargeVo","acBind_TotalRechargeVoApi","acBind_TotalRechargeDialog"}
    elseif type == "totalRecharge2" then--大战前夕
    	return acTotalRecharge2Vo,acTotalRecharge2VoApi,{"acTotalRecharge2Vo","acTotalRecharge2VoApi","acTotalRecharge2Dialog"}
    elseif type == "dayRecharge" then--每日充值领好礼
        return acDayRechargeVo,acDayRechargeVoApi,{"acDayRechargeVo","acDayRechargeVoApi","acDayRechargeDialog"}
    elseif type == "bindDayRecharge" then--每日充值领好礼 
        return acBind_DayRechargeVo,acBind_DayRechargeVoApi,{"acBind_DayRechargeVo","acBind_DayRechargeVoApi","acBind_DayRechargeDialog"}
    elseif type == "bindcontinueRecharge" then--连续充值送礼
        return acBind_ContinueRechargeVo,acBind_ContinueRechargeVoApi,{"acBind_ContinueRechargeVo","acBind_ContinueRechargeVoApi","acBind_ContinueRechargeDialog"}
    elseif type == "bindrestricted" then--限购商店
        return acBind_RestrictedVo,acBind_RestrictedVoApi,{"acBind_RestrictedVo","acBind_RestrictedVoApi","acBind_RestrictedDialog"}
    elseif type=="armorCollect" then--矩阵收集
        return acArmorCollectVo,acArmorCollectVoApi,{"acArmorCollectVo","acArmorCollectVoApi","acArmorCollectDialog"}
    elseif type=="armorUp" then--矩阵升级
        return acArmorUpVo,acArmorUpVoApi,{"acArmorUpVo","acArmorUpVoApi","acArmorUpDialog"}
    elseif type == "armorRestricted" then--矩阵限购
        return acArmorRestrictedVo,acArmorRestrictedVoApi,{"acArmorRestrictedVo","acArmorRestrictedVoApi","acArmorRestrictedDialog"}
    elseif type == "armorStreng" then--关卡强化
        return acArmorStrengVo,acArmorStrengVoApi,{"acArmorStrengVo","acArmorStrengVoApi","acArmorStrengDialog"}
    elseif type == "luckcard" then--无限火力
        return acLuckyPokerVo,acLuckyPokerVoApi,{"acLuckyPokerVo","acLuckyPokerVoApi","acLuckyPokerDialog","acLuckyPokerFrameDialog","acLuckyPokerNewDialog","acLuckyPokerTankReformDialog","acLuckyPokerGetRewardDialog","acLuckyPokerRecordDialog"}
    elseif type == "hothero" then--热点将领
        return acHotHeroVo,acHotHeroVoApi,{"acHotHeroVo","acHotHeroVoApi","acHotHeroDialog"}
    elseif type =="seikoStoneShop" then--限时精工商店
        return acSeikoStoneShopVo,acSeikoStoneShopVoApi,{"acSeikoStoneShopVo","acSeikoStoneShopVoApi","acSeikoStoneShopDialog"}
    elseif type =="silentHunter" then --猎杀潜航
        return acSilentHunterVo,acSilentHunterVoApi,{"acSilentHunterVo","acSilentHunterVoApi","acSilentHunterDialog","acSilentHunterTab1","acSilentHunterTab2"}
    elseif type =="userreturn" then --老玩家回归
        return acOldPlayerBackVo,acOldPlayerBackVoApi,{"acOldPlayerBackVo","acOldPlayerBackVoApi","acOldPlayerBackDialog"}
    elseif type =="zongzizuozhan" then --端午节活动
        return acDragonBFVo,acDragonBFVoApi,{"acDragonBFVo","acDragonBFVoApi","acDragonBFDialog"}
    elseif type =="xuanshangtask" then --悬赏任务
        return acRewardTaskVo,acRewardTaskVoApi,{"acRewardTaskVo","acRewardTaskVoApi","acRewardTaskDialog","acRewardTaskTab1","acRewardTaskTab2"}
    elseif type =="chaowuplan" then --娃娃机活动
        return acWaWaJiVo,acWaWaJiVoApi,{"acWaWaJiVo","acWaWaJiVoApi","acWaWaJiDialog","acWaWaJiTab1","acWaWaJiTab2","acWaWaJiSelectDialog"}
    elseif type =="catchmouse" then --捕鼠计划
        return acCatchMouseVo,acCatchMouseVoApi,{"acCatchMouseVo","acCatchMouseVoApi","acCatchMouseDialog","acCatchMouseTab1","acCatchMouseTab2","acCatchMouseMap","acCatchMouseSp"}
    elseif type =="lighttower" then --法国国庆
        return acLighttowerVo,acLighttowerVoApi,{"acLighttowerVo","acLighttowerVoApi","acLighttowerDialog"}
    elseif type =="collect" then --装备收集
        return acCollectVo,acCollectVoApi,{"acCollectVo","acCollectVoApi","acCollectDialog","acCollectTab1","acCollectTab2","acCollectBox"}
    elseif type =="pjyz" then --配件翻牌
        return acPjyzVo,acPjyzVoApi,{"acPjyzVo","acPjyzVoApi","acPjyzDialog","acPjyzTab1","acPjyzTab2"}
    elseif type == "heroelection" then--将领分解
        return acHeroelectionVo,acHeroelectionVoApi,{"acHeroelectionVo","acHeroelectionVoApi","acHeroelectionDialog","acHeroelectionTab1","acHeroelectionTab2"}
    elseif type == "alientask" then--异星任务
        return acAlientaskVo,acAlientaskVoApi,{"acAlientaskVo","acAlientaskVoApi","acAlientaskDialog"}
    elseif type =="aliencampsite" then --异星营地
        return acAliencampsiteVo,acAliencampsiteVoApi,{"acAliencampsiteVo","acAliencampsiteVoApi","acAliencampsiteDialog","acAliencampsiteTab1","acAliencampsiteTab2","acAliencampsiteTab1_v2"}
    elseif type =="epichero" then --史诗挑战
        return acEpicheroVo,acEpicheroVoApi,{"acEpicheroVo","acEpicheroVoApi","acEpicheroDialog_total","acEpicheroDialog","acHeroelectionTab2"}
    elseif type =="huoxianmingjiang" then --火线名将
        return acHuoxianmingjiangVo,acHuoxianmingjiangVoApi,{"acHuoxianmingjiangVo","acHuoxianmingjiangVoApi","acHuoxianmingjiangDialog_total","acHuoxianmingjiangDialog","acHeroelectionTab2"}
    elseif type == "docksupervisor" then--船坞监工
        return acDocksupervisorVo,acDocksupervisorVoApi,{"acDocksupervisorVo","acDocksupervisorVoApi","acDocksupervisorDialog","acDocksupervisorTab1","acDocksupervisorTab2"}
    elseif type == "orgiasticday" then--狂欢日
        return acOrgiasticdayVo,acOrgiasticdayVoApi,{"acOrgiasticdayVo","acOrgiasticdayVoApi","acOrgiasticdayDialog"}
    elseif type =="beerfestival" then --德国啤酒节
        return acBeerfestivalVo,acBeerfestivalVoApi,{"acBeerfestivalVo","acBeerfestivalVoApi","acBeerfestivalDialog","acBeerfestivalTab1","acBeerfestivalTab2"}
    elseif type == "allianceshare" then--军团分享
        return acAllianceshareVo,acAllianceshareVoApi,{"acAllianceshareVo","acAllianceshareVoApi","acAllianceshareDialog","acAllianceshareTab1","acAllianceshareTab2"}
    elseif type =="gqlh" then --国庆礼花
        return acGqlhVo,acGqlhVoApi,{"acGqlhVo","acGqlhVoApi","acGqlhDialog","acGqlhTab1","acGqlhTab2"}
    elseif type =="wqyf" then --武器研发
        return acWqyfVo,acWqyfVoApi,{"acWqyfVo","acWqyfVoApi","acWqyfDialog","acWqyfTab1","acWqyfTab2"}
    elseif type =="jjhd" then --狙击海盗
        return acJjhdVo,acJjhdVoApi,{"acJjhdVo","acJjhdVoApi","acJjhdDialog","acJjhdTab1","acJjhdTab2"}
    elseif type == "cpkz" then--橙配馈赠日
        return acCpkzVo,acCpkzVoApi,{"acCpkzVo","acCpkzVoApi","acCpkzDialog","acCpkzTab1","acCpkzTab2"}
    elseif type == "anniversary2" then --周年庆2
        return acAnniversary2Vo,acAnniversary2VoApi,{"acAnniversary2Vo","acAnniversary2VoApi","acAnniversary2Dialog","acAnniversary2Tab1","acAnniversary2Tab2","acAnniversary2Tab3"}
    elseif type == "jpbl" then --击破壁垒
        return acJpblVo,acJpblVoApi,{"acJpblVo","acJpblVoApi","acJpblDialog"}
    elseif type == "wsjkh" then --万圣节狂欢
        return acWsjkhVo,acWsjkhVoApi,{"acWsjkhVo","acWsjkhVoApi","acWsjkhDialog","acWsjkhTab1","acWsjkhTab2","acWsjkhTab3"}
    elseif type == "zjmgc" then --战舰梦工厂
        return acZjmgcVo,acZjmgcVoApi,{"acZjmgcVo","acZjmgcVoApi","acZjmgcDialog","acZjmgcTab1","acZjmgcTab2"}
    elseif type == "sgshop" then --闪购市场
        return acSgshopVo,acSgshopVoApi,{"acSgshopVo","acSgshopVoApi","acSgshopDialog","acSgshopTab1","acSgshopTab2","acSgshopTab3","acSgshopSellDialog","acSgshopDrawDialog","acSgshopChatDialog"}
    elseif type == "double112019" then --2019双11
        return acDouble112019Vo,acDouble112019VoApi,{"acDouble112019Vo","acDouble112019VoApi","acDouble112019Dialog","acDouble112021BoxSDialog"}
    elseif type == "thanksgiving" then--感恩节
        return acThanksgivingVo,acThanksgivingVoApi,{"acThanksgivingVo","acThanksgivingVoApi","acThanksgivingDialog"}
    elseif type == "demining" then --扫雷大作战
        return acDeminingVo,acDeminingVoApi,{"acDeminingVo","acDeminingVoApi","acDeminingDialog","acDeminingTab1","acDeminingTab2"}    
    elseif type == "ghost" then --鬼牌大作战
        return acGhostVo,acGhostVoApi,{"acGhostVo","acGhostVoApi","acGhostDialog","acGhostTab1","acGhostTab2"}    
    elseif type == "sevendays" then --开服七日狂欢
        return acSevendaysVo,acSevendaysVoApi,{"acSevendaysVo","acSevendaysVoApi","acSevendaysDialog"}
    elseif type == "dresstree" then --圣诞树
        return acDresstreeVo,acDresstreeVoApi,{"acDresstreeVo","acDresstreeVoApi","acDresstreeDialog","acDresstreeTab1","acDresstreeTab2"}    
    elseif type == "snowman" then --圣诞节雪人
        return acSnowmanVo,acSnowmanVoApi,{"acSnowmanVo","acSnowmanVoApi","acSnowmanDialog","acSnowmanTab1","acSnowmanTab2"} 
    elseif type =="feedback" then --vip馈赠
        return acFeedbackVo,acFeedbackVoApi,{"acFeedbackVo","acFeedbackVoApi","acFeedbackDialog","acFeedbackTab1","acFeedbackTab2"}   
    elseif type == "luckybag" then --新年福袋
        return acLuckybagVo,acLuckybagVoApi,{"acLuckybagVo","acLuckybagVoApi","acLuckybagDialog","acLuckybagTab1","acLuckybagTab2","acLuckybagTab2_v2"}  
    elseif type == "lxxf" then --连续消费
        return acLxxfVo,acLxxfVoApi,{"acLxxfVo","acLxxfVoApi","acLxxfDialog"}   
    elseif type == "armorshop" then --矩阵商店
        return acArmorshopVo,acArmorshopVoApi,{"acArmorshopVo","acArmorshopVoApi","acArmorshopDialog","acArmorshopTab1","acArmorshopTab2","acArmorshopSellDialog","acArmorshopSell2Dialog"}    
    elseif type == "redbagback" then--红包回馈
        return acRedbagbackVo,acRedbagbackVoApi,{"acRedbagbackVo","acRedbagbackVoApi","acRedbagbackDialog"}
    elseif type == "hfdz" then--和服大战
        return acHfdzVo,acHfdzVoApi,{"acHfdzVo","acHfdzVoApi","acHfdzDialog","acHfdzTab1","acHfdzTab2"}
    elseif type == "seadrill" then --海底勘探
        return acSeadrillVo,acSeadrillVoApi,{"acSeadrillVo","acSeadrillVoApi","acSeadrillDialog","acSeadrillTab1","acSeadrillTab2"}    
    elseif type == "happyday" then --春节活动
        return acHappydayVo,acHappydayVoApi,{"acHappydayVo","acHappydayVoApi","acHappydayDialog","acHappydayTab1","acHappydayTab2"}    
    elseif type == "heart" then --击破壁垒
        return acHeartVo,acHeartVoApi,{"acHeartVo","acHeartVoApi","acHeartDialog"}
    elseif type == "medal" then --勋章兑换
        return acMedalVo,acMedalVoApi,{"acMedalVo","acMedalVoApi","acMedalDialog"}    
    elseif type == "jzxl" then --集中训练
        return acJzxlVo,acJzxlVoApi,{"acJzxlVo","acJzxlVoApi","acJzxlDialog","acJzxlTab1","acJzxlTab2"}    
    elseif type == "bzdh" then --表彰大会
        return acBzdhVo,acBzdhVoApi,{"acBzdhVo","acBzdhVoApi","acBzdhDialog","acBzdhTab1","acHeroelectionTab2"}    
    elseif type == "germancard" then --月卡
        return acGermancardVo,acGermancardVoApi,{"acGermancardVo","acGermancardVoApi","acGermancardDialog"}    
    elseif type == "jewelfactory" then --宝石加工厂
        return acJewelfactoryVo,acJewelfactoryVoApi,{"acJewelfactoryVo","acJewelfactoryVoApi","acJewelfactoryDialog","acJewelfactoryTab1","acJewelfactoryTab2"}    
    elseif type == "dresshat" then --绿帽子节/春节大采集
        return acDresshatVo,acDresshatVoApi,{"acDresshatVo","acDresshatVoApi","acDresshatDialog","acDresshatTab1","acDresshatTab2","acDresshatTab3","acDresshatTab1_v2","acDresshatTab2_v2","acDresshatTab3_v2"}   
    elseif type == "levelopen" then --百级成就
        return acBaijiVo,acBaijiVoApi,{"acBaijiVo","acBaijiVoApi","acBaijiDialog","acBaijiTab1","acBaijiTab2","acBaijiTab3"}
    elseif type == "shoot" then -- 射击表演赛
        return acShootVo,acShootVoApi,{"acShootVo","acShootVoApi","acShootDialog","acShootTab1","acShootTab2"}  
    elseif type == "recallpay" then --召回付费
        return acZhffVo,acZhffVoApi,{"acZhffVo","acZhffVoApi","acZhffDialog"}  
    elseif type == "gemwheel" then --钻石轮盘
        return acGemwheelVo,acGemwheelVoApi,{"acGemwheelVo","acGemwheelVoApi","acGemwheelDialog"}     
    elseif type == "foolday2018" then --愚人节大作战
        return acyurenjieVo,acyurenjieVoApi,{"acyurenjieVo","acyurenjieVoApi","acyurenjieDialog","acyurenjieTab1","acyurenjieTab2","acyurenjieTab3"}
    elseif type == "safeend" then -- 平稳降落
        return acSafeendVo,acSafeendVoApi,{"acSafeendVo","acSafeendVoApi","acSafeendDialog","acSafeendTab1","acSafeendTab2"}  
    elseif type == "concharge" then --新充值活动
        return acConchargeVo,acConchargeVoApi,{"acConchargeVo","acConchargeVoApi","acConchargeDialog"}
    elseif type == "goodsproce" then -- 物资加工
        return acGoodsproceVo,acGoodsproceVoApi,{"acGoodsproceVo","acGoodsproceVoApi","acGoodsproceDialog","acGoodsproceTab1","acGoodsproceTab2"}
    elseif type == "laborday" then --劳动节
        return acLabordayVo,acLabordayVoApi,{"acLabordayVo","acLabordayVoApi","acLabordayDialog","acLabordayTab1","acLabordayTab2","acLabordayTab3"}
    elseif type == "xpzp" then -- 芯片装配
        return acXpzpVo,acXpzpVoApi,{"acXpzpVo","acXpzpVoApi","acXpzpDialog","acXpzpTab1","acXpzpTab2"}  
    elseif type == "aliencard" then -- 异星卡片
        return acAliencardVo,acAliencardVoApi,{"acAliencardVo","acAliencardVoApi","acAliencardDialog","acAliencardTab1","acAliencardTab2","acAliencardTab3"}
    elseif type == "czzj" then -- 超装组件
        return acCzzjVo,acCzzjVoApi,{"acCzzjVo","acCzzjVoApi","acCzzjDialog","acCzzjTab1","acCzzjTab2"}  
    elseif type == "zjdz" then -- 重金打造
        return acZjdzVo,acZjdzVoApi,{"acZjdzVo","acZjdzVoApi","acZjdzDialog","acZjdzTab1","acZjdzTab2"}
    elseif type == "flyskill" then -- 王牌飞行技能
        return acFlyskillVo,acFlyskillVoApi,{"acFlyskillVo","acFlyskillVoApi","acFlyskillDialog","acFlyskillTab1","acFlyskillTab2"}  
    elseif type == "oneshot" then--  一球成名
        return acOneshotVo,acOneshotVoApi,{"acOneshotVo","acOneshotVoApi","acOneshotDialog"}
    elseif type == "worldcupexchange" then--  世界杯兑换
        return acWCXVo,acWCXVoApi,{"acWCXVo","acWCXVoApi","acWCXDialog"}
    elseif type == "ljtscz" then --累计天数充值
        return acLjtsczVo,acLjtsczVoApi,{"acLjtsczVo","acLjtsczVoApi","acLjtsczDialog"} 
    elseif type == "ljczsjb" then --累计充值
        return acLjczsjbVo,acLjczsjbVoApi,{"acLjczsjbVo","acLjczsjbVoApi","acLjczsjbDialog"} 
    elseif type == "unitepower" then --团结之力
        return acUnitepowerVo,acUnitepowerVoApi,{"acUnitepowerVo","acUnitepowerVoApi","acUnitepowerDialog","acUnitepowerTab1","acUnitepowerTab2","acUnitepowerTab3","acUnitepowerSellDialog","acUnitepowerRedBagDialog","acUnitepowerRankDialog"}    
    elseif type == "dragonboat" then -- 端午节
        return acDragonboatVo,acDragonboatVoApi,{"acDragonboatVo","acDragonboatVoApi","acDragonboatDialog","acDragonboatTab1","acDragonboatTab2"}  
    elseif type == "sctjgift" then --首充条件礼包
        return acSctjgiftVo,acSctjgiftVoApi,{"acSctjgiftVo","acSctjgiftVoApi","acSctjgiftDialog"}     
    elseif type == "gerrecall" then --德国召回
        return acGerrecallVo,acGerrecallVoApi,{"acGerrecallVo","acGerrecallVoApi","acGerrecallDialog","acGerrecall2Dialog","acGerrecall2Tab1","acGerrecall2Tab2","acGerrecall2Tab3"}     
    elseif type == "abjb" then -- 按部就班
        return acAbjbVo,acAbjbVoApi,{"acAbjbVo","acAbjbVoApi","acAbjbDialog","acAbjbTab1","acAbjbTab2"}  
    elseif type == "bsmz" then --宝石迷阵
        return acBsmzVo,acBsmzVoApi,{"acBsmzVo","acBsmzVoApi","acBsmzDialog","acBsmzTab1","acBsmzTab2"}    
    elseif type == "pjdhk" then --配件大回馈
        return acPjdhkVo,acPjdhkVoApi,{"acPjdhkVo","acPjdhkVoApi","acPjdhkDialog"}
    elseif type == "wcguess" then --世界杯押注
        return acWcguessVo,acWcguessVoApi,{"acWcguessVo","acWcguessVoApi","acWcguessDialog","acWcguess2Dialog"}   
    elseif type == "cleanmirror" then --擦拭铜像
        return acCleanmirrorVo,acCleanmirrorVoApi,{"acCleanmirrorVo","acCleanmirrorVoApi","acCleanmirrorDialog","acCleanmirrorTab1","acCleanmirrorTab2"}     
    elseif type == "cpkznew" then --橙配馈赠
        return acCpkznewVo,acCpkznewVoApi,{"acCpkznewVo","acCpkznewVoApi","acCpkznewDialog","acCpkznewTab1","acCpkznewTab2"}  
    elseif type == "xscz" then --限时充值
        return acXsczVo,acXsczVoApi,{"acXsczVo","acXsczVoApi","acXsczDialog"} 
    elseif type == "jtzg" then --军团之光
        return acJtzgVo,acJtzgVoApi,{"acJtzgVo","acJtzgVoApi","acJtzgDialog","acJtzgTab1","acJtzgTab2","acJtzgTab3"} 
    elseif type == "jhxg" then --军火限购
        return acJhxgVo,acJhxgVoApi,{"acJhxgVo","acJhxgVoApi","acJhxgDialog","acJhxgTab1","acJhxgTab2"}   
    elseif type == "fjjnbhjh" then --飞机技能捕获计划
        return acFjjnbhjhVo,acFjjnbhjhVoApi,{"acFjjnbhjhVo","acFjjnbhjhVoApi","acFjjnbhjhDialog","acFjjnbhjhTab1","acFjjnbhjhTab2","acFjjnbhjhTab3","acFjjnbhjhSelectDialog"} 
    elseif type == "bsjy" then --宝石精研
        return acBsjyVo,acBsjyVoApi,{"acBsjyVo","acBsjyVoApi","acBsjyDialog","acBsjyTab1","acBsjyTab2"} 
    elseif type == "chdl" then --残骸打捞
        return acChdlVo,acChdlVoApi,{"acChdlVo","acChdlVoApi","acChdlDialog","acChdlTab1","acChdlTab2","acChdlTab3","acChdlSelectDialog","acChdlExchangeDialog"}    
    elseif type == "jxyds" then --军校优等生
        return acJxydsVo,acJxydsVoApi,{"acJxydsVo","acJxydsVoApi","acJxydsDialog","acJxydsTab1","acJxydsTab2"}
    elseif type == "fqdzz" then --番茄大作战
        return acFqdzzVo,acFqdzzVoApi,{"acFqdzzVo","acFqdzzVoApi","acFqdzzDialog","acFqdzzTab1","acFqdzzTab2","acFqdzzTab3"}    
    elseif type == "hyhx" then --海域航线
        return acHyhxVo,acHyhxVoApi,{"acHyhxVo","acHyhxVoApi","acHyhxDialog","acHyhxTab1","acHyhxTab2","acHyhxTab3"}    
    elseif type == "djjy" then --堆金积玉
        return acDjjyVo,acDjjyVoApi,{"acDjjyVo","acDjjyVoApi","acDjjyDialog"}  
    elseif type == "gsgc" then --果树工程
        return acGsgcVo,acGsgcVoApi,{"acGsgcVo","acGsgcVoApi","acGsgcDialog","acGsgcTab1","acGsgcTab2"}  
    elseif type == "tyczsd" then --通用充值商店
        return acTyczsdVo,acTyczsdVoApi,{"acTyczsdVo","acTyczsdVoApi","acTyczsdDialog","acTyczsdTab1","acTyczsdTab2"}
    elseif type == "jqqf" then --中秋节2018
        return acJqqfVo,acJqqfVoApi,{"acJqqfVo","acJqqfVoApi","acJqqfDialog","acJqqfTab1","acJqqfTab2","acJqqfTab3"}   
    elseif type == "cpem" then --三周年 冲破梦
        return acCpemVo,acCpemVoApi,{"acCpemVo","acCpemVoApi","acCpemDialog","acCpemRankDialog"}  
    elseif type == "wwyf" then --无畏远方
        return acWwyfVo,acWwyfVoApi,{"acWwyfVo","acWwyfVoApi","acWwyfDialog","acWwyfDialogFullSrc"}  
    elseif type == "jnbsd" then --纪念币商店
        return acJnbsdVo,acJnbsdVoApi,{"acJnbsdVo","acJnbsdVoApi","acJnbsdDialog"}  
    elseif type == "sznczfl" then --三周年 充值返利
        return acSznczflVo,acSznczflVoApi,{"acSznczflVo","acSznczflVoApi","acSznczflDialog","acSznczflDialogFullSrc"}
    elseif type == "qflx2018" then --群峰来袭改版
        return acQflx2018Vo,acQflx2018VoApi,{"acQflx2018Vo","acQflx2018VoApi","acQflx2018Dialog","acQflx2018Tab1","acQflx2018Tab2"} 
    elseif type == "yxclt" then --异星超乐透
        return acYxcltVo,acYxcltVoApi,{"acYxcltVo","acYxcltVoApi","acYxcltDialog","acYxcltTab1","acYxcltTab2"} 
    elseif type == "nationalday2018" then --国庆2018
        return acNationalday2018Vo,acNationalday2018VoApi,{"acNationalday2018Vo","acNationalday2018VoApi","acNationalday2018Dialog","acNationalday2018Tab1","acNationalday2018Tab2","acNationalday2018Tab3","acNationalday2018TaskDialog","acNationalday2018SmallDialog","acNationalday2018RankDialog"} 
    elseif type == "VIPlb" then --vip礼包
        return acVIPlbVo,acVIPlbVoApi,{"acVIPlbVo","acVIPlbVoApi","acVIPlbDialog"} 
    elseif type == "luckcard2018" then--无限火力2018
        return acLuckcard2018Vo,acLuckcard2018VoApi,{"acLuckcard2018Vo","acLuckcard2018VoApi","acLuckcard2018Dialog","acLuckcard2018FrameDialog","acLuckcard2018NewDialog","acLuckcard2018TankReformDialog","acLuckcard2018GetRewardDialog","acLuckcard2018RecordDialog"}
    elseif type == "pdd" then --拼多多
        return acPddVo,acPddVoApi,{"acPddVo","acPddVoApi","acPddDialog","acPddTab1","acPddTab2"} 
    elseif type == "double112018" then --团购市场
        return acDouble112018Vo,acDouble112018VoApi,{"acDouble112018Vo","acDouble112018VoApi","acDouble112018Dialog","acDouble112018Tab1","acDouble112018Tab2","acDouble112018Tab3","acDouble112018SellDialog","acDouble112018DrawDialog","acDouble112018ChatDialog"}
    elseif type == "zjbjd" then --战机补给点
        return acZjbjdVo,acZjbjdVoApi,{"acZjbjdVo","acZjbjdVoApi","acZjbjdDialog","acZjbjdTab1","acZjbjdTab2"} 
    elseif type == "zjsd" then --战机商店
        return acZjsdVo,acZjsdVoApi,{"acZjsdVo","acZjsdVoApi","acZjsdDialog","acZjsdTab1","acZjsdTab2"} 
    elseif type == "hljf" then --欢乐积分
        return acHljfVo,acHljfVoApi,{"acHljfVo","acHljfVoApi","acHljfDialog","acHljfTab1","acHljfTab2"} 
    elseif type == "jrhd" then --节日花朵
        return acJrhdVo,acJrhdVoApi,{"acJrhdVo","acJrhdVoApi","acJrhdDialog","acJrhdTab1","acJrhdTab2","acJrhdTab3"} 
    elseif type == "jtzksd" then --军团折扣商店
        return acjtzksdVo,acjtzksdVoApi,{"acjtzksdVo","acjtzksdVoApi","acjtzksdDialog","acjtzksdTab1","acjtzksdTab2"} 
    elseif type == "gejpt" then --感恩节拼图
        return acGejptVo,acGejptVoApi,{"acGejptVo","acGejptVoApi","acGejptDialog","acGejptTab1","acGejptTab2","acGejptTab3"}    
    elseif type == "mlqk" then --马力全开
        return acMlqkVo,acMlqkVoApi,{"acMlqkVo","acMlqkVoApi","acMlqkDialog","acMlqkTab1","acMlqkTab2"} 
    elseif type == "xyjl" then --幸运锦鲤
        return acXyjlVo,acXyjlVoApi,{"acXyjlVo","acXyjlVoApi","acXyjlDialog","acXyjlTab1","acXyjlTab2"} 
    elseif type == "cztg" then --充值团购
        return acCztgVo,acCztgVoApi,{"acCztgVo","acCztgVoApi","acCztgDialog","acCztgTab1","acCztgTab2"} 
    elseif type == "vipkh" then --vip狂欢
        return acVipkhVo,acVipkhVoApi,{"acVipkhVo","acVipkhVoApi","acVipkhDialog"} 
    elseif type == "sdrl" then --圣诞日历
        return acSdrlVo,acSdrlVoApi,{"acSdrlVo","acSdrlVoApi","acSdrlDialog","acSdrlTab1","acSdrlTab2","acSdrlTab3"} 
    elseif type == "lphm" then --礼炮轰鸣
        return acLphmVo,acLphmVoApi,{"acLphmVo","acLphmVoApi","acLphmDialog","acLphmTab1","acLphmTab2"} 
    elseif type == "fzjk" then --反钻金库
        return acFzjkVo,acFzjkVoApi,{"acFzjkVo","acFzjkVoApi","acFzjkDialog"} 
    elseif type == "sccz" then --首充重置
        return acScczVo,acScczVoApi,{"acScczVo","acScczVoApi","acScczDialog"} 
    elseif type == "bjbz" then --铂金宝藏
        return acBjbzVo,acBjbzVoApi,{"acBjbzVo","acBjbzVoApi","acBjbzDialog","acBjbzTab1","acBjbzTab2","acBjbzTab3"} 
    elseif type == "zbxljj" then --装备训练基金
        return acZbxljjVo,acZbxljjVoApi,{"acZbxljjVo","acZbxljjVoApi","acZbxljjDialog"} 
    elseif type == "jhsr" then --军火商人
        return acJhsrVo,acJhsrVoApi,{"acJhsrVo","acJhsrVoApi","acJhsrDialog","acJhsrTab1","acJhsrTab2"}   
    elseif type == "nhsc" then --年货商船
        return acNhscVo,acNhscVoApi,{"acNhscVo","acNhscVoApi","acNhscDialog","acNhscTab1","acNhscTab2"} 
    elseif type == "zysc" then --自由市场
        return acZyscVo,acZyscVoApi,{"acZyscVo","acZyscVoApi","acZyscDialog"} 
    elseif type == "armamentsUpdate1" or type == "armamentsUpdate2" then --军备换代
        return acArmamentsUpdateVo,acArmamentsUpdateVoApi,{"acArmamentsUpdateVo","acArmamentsUpdateVoApi","acArmamentsUpdateDialog","acArmamentsUpdateDialog1"} 
    elseif type == "qgjz" then --情感见证
        return acQgjzVo,acQgjzVoApi,{"acQgjzVo","acQgjzVoApi","acQgjzDialog","acQgjzTab1","acQgjzTab2","acQgjzPageDialog"} 
    elseif type == "hlddp" then --欢乐对对碰
        return acHlddpVo,acHlddpVoApi,{"acHlddpVo","acHlddpVoApi","acHlddpDialog","acHlddpTab1","acHlddpTab2","acHlddpSelectDialog","acHlddpExchangeDialog"}
    elseif type == "hzdl" then --徽章打捞  
        return acHzdlVo,acHzdlVoApi,{"acHzdlVo","acHzdlVoApi","acHzdlDialog","acHzdlTab1","acHzdlTab2","acHzdlSelectDialog"}
    elseif type == "smpm" then --神秘拍卖
        return acSmpmVo,acSmpmVoApi,{"acSmpmVo","acSmpmVoApi","acSmpmDialog","acSmpmTab1","acSmpmTab2","acSmpmSelectDialog","acSmpmLogDialog","acSmpmBuyDialog"}
    elseif type == "xhlb" then --循环礼包
        return acXhlbVo,acXhlbVoApi,{"acXhlbVo","acXhlbVoApi","acXhlbDialog","acXhlbPageDialog"} 
    -- elseif type == "ttjj" then --天天基金
    --     return acTtjjVo,acTtjjVoApi,{"acTtjjVo","acTtjjVoApi","acTtjjDialog"} 
    elseif type == "pfzm" then --皮肤专卖
        return acPfzmVo,acPfzmVoApi,{"acPfzmVo","acPfzmVoApi","acPfzmDialog","acPfzmTab1","acPfzmTab2","acPfzmBuyDialog"}   
    elseif type == "nlgc" then --能量工厂
        return acNlgcVo,acNlgcVoApi,{"acNlgcVo","acNlgcVoApi","acNlgcDialog","acNlgcTab1","acNlgcTab2","acNlgcBuyDialog"}   
    elseif type == "xuyuanlu" then --许愿炉
        return acXuyuanluVo,acXuyuanluVoApi,{"acXuyuanluVo","acXuyuanluVoApi","acXuyuanluDialog","acXuyuanluTab1","acXuyuanluTab2","acXuyuanluHistory","acXuyuanluDialog2"}   
    elseif type == "jjzz" then --紧急征召
        return acJjzzVo,acJjzzVoApi,{"acJjzzVo","acJjzzVoApi","acJjzzDialog","acJjzzSelectDialog"} 
    elseif type == "hqwy" then --欢庆五一  
        return acHqwyVo,acHqwyVoApi,{"acHqwyVo","acHqwyVoApi","acHqwyDialog","acHqwySelectDialog","acHqwySureDialog"}
    elseif type == "cwdfs" then --橙武大放送
        return acCwdfsVo,acCwdfsVoApi,{"acCwdfsVo","acCwdfsVoApi","acCwdfsDialog","acCwdfsLogDialog","acCwdfsJFDialog"} 
    elseif type == "ryml" then --荣耀密令
        return acRymlVo,acRymlVoApi,{"acRymlVo","acRymlVoApi","acRymlDialog","acRymlTab1","acRymlTab2","acRymlTab3","acRymlBuyDialog","acRymlUnLockDialog"}
    elseif type=="xpdh" then--芯片兑换
        return acXpdhVo,acXpdhVoApi,{"acXpdhVo","acXpdhVoApi","acXpdhDialog","acXpdhTab1","acXpdhTab2","acXpdhResolveDialog"}
    elseif type == "syzs" then --闪耀钻石
        return acSyzsVo,acSyzsVoApi,{"acSyzsVo","acSyzsVoApi","acSyzsDialog","acSyzsBuyDialog"} 
    elseif type == "yhhz" then --优惠徽章
        return acYhhzVo,acYhhzVoApi,{"acYhhzVo","acYhhzVoApi","acYhhzDialog","acYhhzTab1","acYhhzTab2","acYhhzSelectDialog","acYhhzSelect2Dialog"}   
    elseif type == "hdlz" then --环岛龙舟
        return acHdlzVo,acHdlzVoApi,{"acHdlzVo","acHdlzVoApi","acHdlzDialog","acHdlzTab1","acHdlzTab2","acHdlzBuyDialog"}   
    elseif type == "zjzb" then --战机整备
        return acZjzbVo,acZjzbVoApi,{"acZjzbVo","acZjzbVoApi","acZjzbDialog","acZjzbTab1","acZjzbTab2","acZjzbSelectDialog"}   
    elseif type == 'xrqd' then --夏日庆典
        return acXrqdVo,acXrqdVoApi,{'acXrqdVo', 'acXrqdVoApi', 'acXrqdDialog', 'acXrqdTab1', 'acXrqdTab2', 'acXrqdTab3', "acXrqdShowDialog"}
    elseif type == 'pjzz' then --配件组装
        return acPjzzVo,acPjzzVoApi,{'acPjzzVo', 'acPjzzVoApi', 'acPjzzDialog', }
    elseif type == 'siren' then --活动副本
        return acSirenVo,acSirenVoApi,{'acSirenVo', 'acSirenVoApi', 'acSirenDialog', 'acSirenSetTankDialog'}
    elseif type == 'zglb' then --直购礼包
        return acZglbVo,acZglbVoApi,{'acZglbVo', 'acZglbVoApi', 'acZglbDialog', }
    elseif type == 'wlh' then --未来号
        return acWlhVo,acWlhVoApi,{'acWlhVo', 'acWlhVoApi', 'acWlhDialog', 'acWlhTab1', 'acWlhTab2', "acWlhBuyDialog"}
    elseif type == 'jtczyl' then --军团充值有礼
        return acJtczylVo,acJtczylVoApi,{'acJtczylVo', 'acJtczylVoApi', 'acJtczylDialog', }
    elseif type=="zlhk" then--战略回馈
        return acZlhkVo,acZlhkVoApi,{"acZlhkVo","acZlhkVoApi","acZlhkDialog"}
    elseif type=="wlzcm" then--未来招财猫
        return acWlzcmVo,acWlzcmVoApi,{"acWlzcmVo","acWlzcmVoApi","acWlzcmDialog"}
    elseif type=="wnxp" then
        return acWnxpVo,acWnxpVoApi,{"acWnxpVo","acWnxpVoApi","acWnxpDialog"}
    elseif type=="jbtb" then
        return acJbtbVo,acJbtbVoApi,{"acJbtbVo","acJbtbVoApi","acJbtbDialog"}
    elseif type == 'hglx' then --海怪来袭
        return acHglxVo,acHglxVoApi,{'acHglxVo', 'acHglxVoApi', 'acHglxDialog', 'acHglxTab1', 'acHglxTab2', 'acHglxTab3', 'acHglxMap', 'acHglxBigMap', 'acHglxSetTankDialog', 'acHglxRankDialog', 'acHglxChapter1Dialog', 'acHglxBossRankDialog', 'battleScene4th', 'acHglxBuyDialog'}
    elseif type=="sqhx" then --神奇海星
        return acSqhxVo,acSqhxVoApi,{"acSqhxVo","acSqhxVoApi","acSqhxDialog",'acSqhxBuffDialog'}
    elseif type=="bbw" then--表白屋
        return acBbwVo,acBbwVoApi,{"acBbwVo","acBbwVoApi","acBbwDialog","acBbwCommonDialog","acBbwTab1","acBbwTab2"}
    elseif type=="ypgf" then--永攀高峰
        return acYpgfVo,acYpgfVoApi,{"acYpgfVo","acYpgfVoApi","acYpgfDialog"}
    elseif type=="tzjw" then--添砖加瓦
        return acTzjwVo,acTzjwVoApi,{"acTzjwVo","acTzjwVoApi","acTzjwDialog"}
    elseif type=="sjhx" then--收集海星
        return acSjhxVo,acSjhxVoApi,{"acSjhxVo","acSjhxVoApi","acSjhxDialog"}
    elseif type=="qghd" then--抢购活动
        return acQghdVo,acQghdVoApi,{"acQghdVo","acQghdVoApi","acQghdDialog"}
    elseif type=="hby" then--红包雨
        return acHbyVo,acHbyVoApi,{"acHbyVo","acHbyVoApi","acHbyDialog"}
    elseif type=="nyx" then--闹元宵
        return acNyxVo,acNyxVoApi,{"acNyxVo","acNyxVoApi","acNyxDialog","acNyxDialog_v2"}
     elseif type=="nszb" then--女神节
        return acNszbVo,acNszbVoApi,{"acNszbVo","acNszbVoApi","acNszbDialog","acNszbTab1","acNszbTab2",}
    elseif type=="cwzs" then--女神节
        return acCwzsVo,acCwzsVoApi,{"acCwzsVo","acCwzsVoApi","acCwzsDialog","acCwzsTab1","acCwzsTab2",}
    elseif type=="tzdh" then--涂装兑换
        return acTzdhVo,acTzdhVoApi,{"acTzdhVo","acTzdhVoApi","acTzdhDialog"}
    elseif type and string.find(type, "jblb") ~= nil then--金币礼包系列
        return acJblbVo,acJblbVoApi,{"acJblbVo","acJblbVoApi","acJblbDialog"}
    elseif type=='fgtx' then --副官特训
        return acFgtxVo,acFgtxVoApi,{'acFgtxVo', 'acFgtxVoApi', 'acFgtxDialog','acFgtxDialogV2', }
    elseif type=='qhpd' then --枪火炮弹
        return acQhpdVo,acQhpdVoApi,{'acQhpdVo', 'acQhpdVoApi', 'acQhpdDialog', 'acQhpdRewardDialog'}
    elseif type == 'ycy' then -- 云春游
        return acYcyVo,acYcyVoApi,{'acYcyVo', 'acYcyVoApi', 'acYcyDialog', }
    elseif type == 'qshy' then --清扫海域
        return acQshyVo,acQshyVoApi,{'acQshyVo', 'acQshyVoApi', 'acQshyDialog', 'acQshyTab1', 'acQshyTab2', 'acQshyTab3', 'acQshyRewardDialog' }
    elseif type == 'fgql' then --副官青睐
        return acFgqlVo,acFgqlVoApi,{'acFgqlVo', 'acFgqlVoApi', 'acFgqlDialog', 'acFgqlTab1', 'acFgqlTab2', }
    elseif type == 'cypw' then --穿云破雾
        return acCypwVo,acCypwVoApi,{'acCypwVo', 'acCypwVoApi', 'acCypwDialog', 'acCypwTab1', 'acCypwTab2', }
    elseif type == 'aiyf' then --AI研发
        return acAiyfVo,acAiyfVoApi,{'acAiyfVo', 'acAiyfVoApi', 'acAiyfDialog', }
    elseif type == 'kxdllj' then --可选登陆领奖
        return acKxdlljVo,acKxdlljVoApi,{'acKxdlljVo', 'acKxdlljVoApi', 'acKxdlljDialog'}
    elseif type == 'hhjj' then --航海基金
        return acHhjjVo,acHhjjVoApi,{'acHhjjVo', 'acHhjjVoApi', 'acHhjjDialog','acHhjjDialog_v2', 'acHhjjRewardDialog'}
    elseif type == 'ainlt' then --AI能量图
        return acAinltVo,acAinltVoApi,{'acAinltVo', 'acAinltVoApi', 'acAinltDialog', 'acAinltTab1', 'acAinltTab2', 'acAinltTab3', 'acAinltExDialog'}
    elseif type == 'jzzz' then --军章制作
        return acJzzzVo,acJzzzVoApi,{'acJzzzVo', 'acJzzzVoApi', 'acJzzzDialog', 'acJzzzTab1', 'acJzzzTab2', 'acJzzzRdDialog', 'acJzzzLvRdDialog', 'acJzzzExDialog'}
    elseif type == 'wnmh' then --万能魔盒
        return acWnmhVo,acWnmhVoApi,{'acWnmhVo', 'acWnmhVoApi', 'acWnmhDialog', 'acWnmhDialog_v3'}
    elseif type == 'hgwj' then --海怪危机
        return acHgwjVo,acHgwjVoApi,{'acHgwjVo', 'acHgwjVoApi', 'acHgwjDialog', }
    elseif type == 'zcrw' then --周常任务
        return acZcrwVo,acZcrwVoApi,{'acZcrwVo', 'acZcrwVoApi', 'acZcrwDialog', }
    elseif type == 'tbdzz' then --探宝大作战
        return acTbdzzVo,acTbdzzVoApi,{'acTbdzzVo', 'acTbdzzVoApi', 'acTbdzzDialog', 'acTbdzzTab1', 'acTbdzzTab2', }
    elseif type == 'jtkcd' then --军团开采队
        return acJtkcdVo,acJtkcdVoApi,{'acJtkcdVo', 'acJtkcdVoApi', 'acJtkcdDialog', 'acJtkcdBuyDialog'}
    elseif type == 'flzb' then --福利装扮
        return acFlzbVo,acFlzbVoApi,{'acFlzbVo', 'acFlzbVoApi', 'acFlzbDialog', 'acFlzbTab1', 'acFlzbTab2', 'acFlzbTab3', 'acFlzbTab4', 'acFlzbExDialog', 'acFlzbSkinDialog', 'acFlzbPage'}
    elseif type=="wxtm" then --五星同盟  , 'acWxtmMap', 'acWxtmSetTankDialog', 'acWxtmChapter1Dialog', 'battleSceneWxtm', 'acWxtmBuyDialog'
        return acWxtmVo,acWxtmVoApi,{'acWxtmVo', 'acWxtmVoApi', 'acWxtmDialog', 'acWxtmTab1', 'acWxtmTab2', 'acWxtmTab3', 'acWxtmBossAttackDialog', 'acWxtmBaseRepairDialog', 'acWxtmSelectPropNumDialog', 'acHdlzBuyDialog', 'acWxtmSetTankDialog', 'battleScene4th', 'acWxtmRankDetailDialog', 'acSwsdDialog', 'acWxtmShopSelectNumDialog'}
    elseif type == 'lshg' then -- 猎杀海怪
        return acLshgVo,acLshgVoApi,{'acLshgVo', 'acLshgVoApi', 'acLshgDialog', }
    elseif type == 'xwtb' then --旋涡探宝
        return acXwtbVo,acXwtbVoApi,{'acXwtbVo', 'acXwtbVoApi', 'acXwtbDialog', 'acXwtbTab1', 'acXwtbTab2', 'acXwtbRewardPreviewDialog'}
    elseif type == 'zzjx' then --至臻精选
        return acZzjxVo,acZzjxVoApi,{'acZzjxVo', 'acZzjxVoApi', 'acZzjxDialog', 'acZzjxRewardSelectDialog'}
    elseif type == 'mjcs' then -- 名将成双
        return acMjcsVo,acMjcsVoApi,{'acMjcsVo', 'acMjcsVoApi', 'acMjcsDialog', 'acMjcsTab1', 'acMjcsTab2', 'acMjcsTab2_v2'}
    elseif type == "znjy" then --周年集运
        return acZnjyVo,acZnjyVoApi,{'acZnjyVo', 'acZnjyVoApi', 'acZnjyDialog', 'acZnjyTab1', 'acZnjyTab2', 'acZnjyGiveOrReceiveDialog', 'acZnjyLogDialog'}
    elseif type == "wrtg" then --万人团购
        return acWrtgVo,acWrtgVoApi,{'acWrtgVo', 'acWrtgVoApi', 'acWrtgDialog', 'acWrtgTab1', 'acWrtgTab2', 'acWrtgBuyLogDialog'}
    elseif type == 'bsjzzz' then --宝石精准转置
        return acBsjzzzVo,acBsjzzzVoApi,{'acBsjzzzVo', 'acBsjzzzVoApi', 'acBsjzzzDialog', 'acBsjzzzLogDialog', 'acBsjzzzStoneSelectDialog', 'acBsjzzzStoneInfoChooseDialog'}
    elseif type == 'gxhy' then --高效还原
        return acGxhyVo,acGxhyVoApi,{'acGxhyVo', 'acGxhyVoApi', 'acGxhyDialog', }
    elseif type == 'jscs' then --金色传说
        return acJscsVo,acJscsVoApi,{'acJscsVo', 'acJscsVoApi', 'acJscsDialog', 'acJscsTab1', 'acJscsTab2', 'acJscsLogDialog', 'acJscsDisplaySD', 'acJscsSelectSD'}
    elseif type == 'jscs2' then --金色传说2
        return acJscs2Vo,acJscs2VoApi,{'acJscs2Vo', 'acJscs2VoApi', 'acJscs2Dialog', 'acJscs2Tab1', 'acJscs2Tab2', 'acJscs2LogDialog', 'acJscs2DisplaySD', 'acJscs2SelectSD'}
    elseif type == "nqct" then --牛气冲天
        return acNqctVo,acNqctVoApi,{'acNqctVo', 'acNqctVoApi', 'acNqctDialog', 'acNqctBatchFeedDialog'}
    elseif type == "jntt" then --金牛踏蹄
        return acJnttVo,acJnttVoApi,{'acJnttVo', 'acJnttVoApi', 'acJnttDialog'}
    elseif type == "xsnd" then --小试牛刀
        return acXsndVo,acXsndVoApi,{'acXsndVo', 'acXsndVoApi', 'acXsndDialog'}
    elseif type == 'zzjx2' then --至臻精选
        return acZzjx2Vo,acZzjx2VoApi,{'acZzjx2Vo', 'acZzjx2VoApi', 'acZzjx2Dialog', 'acZzjx2RewardSelectDialog'}
    elseif type == 'bjwz' then --补给物资
        return acBjwzVo,acBjwzVoApi,{'acBjwzVo', 'acBjwzVoApi', 'acBjwzDialog', 'acBjwzTab1', 'acBjwzTab2', 'acBjwzBuyDialog'}
    elseif type == 'nsx' then --女神像
        return acNsxVo,acNsxVoApi,{'acNsxVo', 'acNsxVoApi', 'acNsxDialog', 'acNsxTab1', 'acNsxTab2', 'acNsxTab3','acNsxShowReward','acNsxBuyDialog'}
    elseif type == 'rcxl1' then --日常训练1
        return acRcxl1Vo,acRcxl1VoApi,{'acRcxl1Vo', 'acRcxl1VoApi', 'acRcxl1Dialog'}
    elseif type == 'rcxl2' then --日常训练2
        return acRcxl2Vo,acRcxl2VoApi,{'acRcxl2Vo', 'acRcxl2VoApi', 'acRcxl2Dialog'}
    elseif type == 'rjdj' then --日进斗金
        return acRjdjVo,acRjdjVoApi,{'acRjdjVo', 'acRjdjVoApi', 'acRjdjDialog', 'acRjdjShowRewardSDX'}
    elseif type == "wyjz" then --五一集字
        return acWyjzVo,acWyjzVoApi,{'acWyjzVo', 'acWyjzVoApi', 'acWyjzDialog', 'acWyjzTab1', 'acWyjzTab2', 'acWyjzGiveOrReceiveDialog', 'acWyjzLogDialog'}
    elseif type == "wyhd" then --五一活动
        return acWyhdVo,acWyhdVoApi,{'acWyhdVo', 'acWyhdVoApi', 'acWyhd1Dialog', 'acWyhd2Dialog'}
    elseif type == 'zsbbx' then --钻石百宝箱
        return acZsbbxVo,acZsbbxVoApi,{'acZsbbxVo', 'acZsbbxVoApi', 'acZsbbxDialog', 'acZsbbxTab1', 'acZsbbxTab2'}
    elseif type == "mrdlzx" then --每日登陆自选
        return acMrdlzxVo,acMrdlzxVoApi,{'acMrdlzxVo', 'acMrdlzxVoApi', 'acMrdlzxDialog'}
    elseif type == "bzdl" then --宝藏打捞（首充奖励）
        return acBzdlVo,acBzdlVoApi,{'acBzdlVo', 'acBzdlVoApi', 'acBzdlDialog'}
    elseif type == "firstChargeDouble" then --首充翻倍 add by wangdongqi [2021/06/24 by wangdongqi]
        return acScfbVo,acScfbVoApi,{'acScfbVo', 'acScfbVoApi'}
    elseif type == "zsfd" then --赠送福袋 [2021/06/15 by wangdongqi]
        return acZsfdVo, acZsfdVoApi,{'acZsfdVo', 'acZsfdVoApi', 'acZsfdDialog'}
    elseif  type  == "yxrq" then --异形入侵
        return acYxrqVo, acYxrqVoApi,{'acYxrqVo', 'acYxrqVoApi', 'acYxrqDialog'}
    elseif type == "fglp" then --副官轮盘
        return acFglpVo,acFglpVoApi,{'acFglpVo', 'acFglpVoApi', 'acFglpDialog'}
    elseif type == 'rcxl3' then --日常训练3
        return acRcxl3Vo,acRcxl3VoApi,{'acRcxl3Vo', 'acRcxl3VoApi', 'acRcxl3Dialog', 'acRcxl3Tab1', 'acRcxl3Tab2', 'acRcxl3ExchangeSDialog'}
    elseif type == "pjlx" then --叛军入侵[改版夏日庆典]
        return acPjlxVo,acPjlxVoApi,{'acPjlxVo', 'acPjlxVoApi', 'acPjlxDialog', 'acPjlxTab1', 'acPjlxTab2', 'acPjlxTab3', "acPjlxShowDialog","acPjlxRewardSmallDialog", "acPjlxRankSmallDialog"}
    elseif type == 'activeShop' then -- 国庆节活动组商店
        return acActiveShopVo,acActiveShopVoApi,{'acActiveShopVo', 'acActiveShopVoApi', 'acActiveShopDialog', 'acActiveShopTab1', 'acActiveShopTab2','acBundleSmallDialog'}
    elseif type == 'activeTask' then -- 国庆节活动组任务
        return acActiveTaskVo,acActiveTaskVoApi,{'acActiveTaskVo', 'acActiveTaskVoApi', 'acActiveTaskDialog', 'acActiveTaskTab1', 'acActiveTaskTab2'}
    elseif type == 'tthq' then -- 天天欢庆配置6及以后
        return acTthqVo,acTthqVoApi,{'acTthqVo', 'acTthqVoApi', 'acTthqDialogFullSrc', 'acTthqDialog_Thanksgiving'}
    elseif type == "yjxd" then --营救行动
        return acYjxdVo,acYjxdVoApi,{'acYjxdVo', 'acYjxdVoApi', 'acYjxdDialog'}
    elseif type == "hygd" then --营救行动
        return acHygdVo,acHygdVoApi,{'acHygdVo', 'acHygdVoApi', 'acHygdDialog', 'acHygdTab1', 'acHygdTab2', 'acHygdTab3', 'acHygdBoxDialog', 'acHygdBoxSDialog', 'acHygdShopSDialog'}
    elseif type == "xsdh" then --火线补给中限时兑换
        return acXsdhVo,acXsdhVoApi,{'acXsdhVo', 'acXsdhVoApi', 'acXsdhSmallDialog'}
    elseif type == "jzgf" then --军装工坊
        return acJzgfVo,acJzgfVoApi,{'acJzgfVo', 'acJzgfVoApi', 'acJzgfDialog', 'acJzgfTab1', 'acJzgfTab2', 'acJzgfTab3'}
    elseif type == "gxzj" then --革新总结
        return acGxzjVo,acGxzjVoApi,{'acGxzjVo', 'acGxzjVoApi', 'acGxzjDialog'}
    elseif type == "yfqh" then
        return acYfqhVo,acYfqhVoApi,{'acYfqhVo', 'acYfqhVoApi', 'acYfqhDialog', 'acYfqhTab1', 'acYfqhTab2', 'acRcxl3ExchangeSDialog', 'acYfqhExchangeSDialog'}
    elseif type == "xytz" then
        return acXytzVo,acXytzVoApi,{'acXytzVo', 'acXytzVoApi', 'acXytzDialog'}
    elseif type == "zshp" then --钻石花牌
        return acZshpVo,acZshpVoApi,{'acZshpVo', 'acZshpVoApi', 'acZshpDialog'}
    elseif type == "flzk" then -- 福利折扣
        return acFlzkVo,acFlzkVoApi,{'acFlzkVo', 'acFlzkVoApi', 'acFlzkDialog', 'acFlzkTab1', 'acFlzkTab2'}
    elseif type == "dlft" then -- 点亮飞艇
        return acDlftVo,acDlftVoApi,{'acDlftVo', 'acDlftVoApi', 'acDlftDialog', 'acDlftTab1', 'acDlftTab2'}
    elseif type == "foolday2022" then -- 2022年愚人节活动
        return acYrjVo,acYrjVoApi,{'acYrjVo', 'acYrjVoApi', 'acYrjDialog'}
    elseif type == "fhjtb" then -- 复活节探宝
        return acFhjtbVo,acFhjtbVoApi,{'acFhjtbVo', 'acFhjtbVoApi', 'acFhjtbDialog', 'acFhjtbTab1', 'acFhjtbTab2'}
    elseif type == "zlcb" then --战略储备
        return acZlcbVo,acZlcbVoApi,{'acZlcbVo', 'acZlcbVoApi', 'acZlcbDialog', 'acZlcbPhbDialog', 'acZlcbPhjlDialog'}
    elseif type == "ftlb" then -- 飞艇礼包
        return acFtlbVo,acFtlbVoApi,{'acFtlbVo','acFtlbVoApi','acFtlbDialog'}
    elseif type == "allianceDinner" then -- 军团宴会
        return acAllianceDinnerVo,acAllianceDinnerVoApi,{'acAllianceDinnerVo', 'acAllianceDinnerVoApi', 'acAllianceDinnerDialog', 'acAllianceDinnerTab1', 'acAllianceDinnerTab2', 'acAllianceDinnerTab3'}
    elseif type == "fqzz" then -- 奋起直追
        return acFqzzVo,acFqzzVoApi,{'acFqzzVo','acFqzzVoApi','acFqzzDialog','acFqzzTab1','acFqzzTab2'}
    elseif type == "lzjs" then
        return acLzjsVo,acLzjsVoApi,{'acLzjsVo','acLzjsVoApi','acLzjsDialog','acLzjsMainDialog'}
    elseif type == "cszx" then -- 擦拭阵型
        return acCszxVo,acCszxVoApi,{'acCszxVo','acCszxVoApi','acCszxDialog','acCszxTab1','acCszxTab2'}
    elseif type == "qmqg" then -- 全民抢购
        return acQmqgVo,acQmqgVoApi,{'acQmqgVo','acQmqgVoApi','acQmqgDialog','acQmqgTab1','acQmqgTab2'}
    elseif type == "pjjl" then
        return acPjjlVo,acPjjlVoApi,{'acPjjlVo','acPjjlVoApi','acPjjlDialog','acPjjlTab1','acPjjlTab2'}
    elseif type == "fymm" then
        return acFymmVo,acFymmVoApi,{'acFymmVo','acFymmVoApi','acFymmDialog'}
    elseif type == "nzcx" then -- 年中促销
        return acNzcxVo,acNzcxVoApi,{'acNzcxVo','acNzcxVoApi','acNzcxDialog','acNzcxTab1','acNzcxTab2'}
    elseif type == "jlxy" then -- 将领学院
        return acJlxyVo,acJlxyVoApi,{'acJlxyVo','acJlxyVoApi','acJlxyDialog','acJlxyTab1','acJlxyTab2'}
    elseif type == "planegame" then
        return acPlaneGameVo,acPlaneGameVoApi,{'acPlaneGameVo','acPlaneGameVoApi','acPlaneGameDialog',"acPlaneGameSoundMag"}
    elseif type == "qyhd" then -- 祈愿活动
        return acQyhdVo,acQyhdVoApi,{'acQyhdVo','acQyhdVoApi','acQyhdDialog'}
    elseif type == "sykt" then -- 石油勘探
        return acSyktVo,acSyktVoApi,{'acSyktVo','acSyktVoApi','acSyktDialog'}
    elseif type == "qcbs" then -- 祈愿活动
        return acQcbsVo,acQcbsVoApi,{'acQcbsVo','acQcbsVoApi','acQcbsDialog'}
    elseif type == "lldj" then -- 历练对决
        return acLldjVo,acLldjVoApi,{'acLldjVo','acLldjVoApi','acLldjMainDialog'}
    elseif type == "jzpy" then -- 极致培养
        return acJzpyVo,acJzpyVoApi,{'acJzpyVo','acJzpyVoApi','acJzpyDialog'}
    elseif type == "jszlg" then -- 军事展览馆
        return acJszlgVo,acJszlgVoApi,{'acJszlgVo', 'acJszlgVoApi', 'acJszlgDialog'}
    elseif type == "bsky" then
        return acBskyVo,acBskyVoApi,{'acBskyVo', 'acBskyVoApi', 'acBskyDialog'}
    elseif type == "kjjh" then -- 补给科技进化
        return acBjkjjhVo, acBjkjjhVoApi, {'acBjkjjhVo', 'acBjkjjhVoApi', 'acBjkjjhDialog'}
    elseif type == "zhp" then -- 杂货铺
        return acZhpVo,acZhpVoApi,{'acZhpVo', 'acZhpVoApi', 'acZhpDialog'}
    elseif type == "dbzb" then -- 夺宝争霸
        return acDbzbVo, acDbzbVoApi, {'acDbzbVo', 'acDbzbVoApi', 'acDbzbDialog', 'acDbzbTab1', 'acDbzbTab2', 'acDbzbTab3'}
    elseif type == "hhjs" then -- 花花僵尸 （坦克合成争霸）
        return acHhjsVo, acHhjsVoApi, {'acHhjsVo', 'acHhjsVoApi', 'acHhjsDialog'}
    elseif type == "zzft" then -- 组装飞艇
        return acZzftVo,acZzftVoApi,{'acZzftVo', 'acZzftVoApi', 'acZzftDialog'}
    elseif type == 'rjdj2' then --日进斗金
        return acRjdj2Vo,acRjdj2VoApi,{'acRjdj2Vo', 'acRjdj2VoApi', 'acRjdj2Dialog'}
    elseif type == "activeShop2" then --世界杯活动组特殊商店
        return acActiveShop2Vo,acActiveShop2VoApi,{'acActiveShop2Vo','acActiveShop2VoApi','acActiveShop2Dialog','acActiveShop2Tab1','acActiveShop2Tab2','acActiveShop2Tab3'}
    elseif type == "sjbzl" then --世界杯活动组战令
        return acSjbzlVo,acSjbzlVoApi,{'acSjbzlVo','acSjbzlVoApi','acSjbzlDialog','acSjbzlTab1','acSjbzlTab2','acSjbzlTab3','acSjbzlTab4'}
    elseif type == "sjbqd" then -- 世界杯签到
        return acSjbqdVo,acSjbqdVoApi,{'acSjbqdVo', 'acSjbqdVoApi', 'acSjbqdDialog'}
    elseif type == "qsjc" then -- 球赛竞猜
        return acQsjcVo,acQsjcVoApi,{'acQsjcVo', 'acQsjcVoApi', 'acQsjcDialog'}
    elseif type == 'zqjl' then --足球经理
        return acZqjlVo,acZqjlVoApi,{'acZqjlVo', 'acZqjlVoApi', 'acZqjlDialog'}
    elseif type == "lhdk" then -- 联合对抗
        return acLhdkVo,acLhdkVoApi,{'acLhdkVo', 'acLhdkVoApi', 'acLhdkDialog'}
    elseif type == "yhzc" then -- 远海侦查
        return acYhzcVo,acYhzcVoApi,{'acYhzcVo', 'acYhzcVoApi', 'acYhzcDialog'}
    elseif type == 'jjsjs' then --家具设计师
        return acJjsjsVo,acJjsjsVoApi,{'acJjsjsVo', 'acJjsjsVoApi', 'acJjsjsDialog'}
    elseif type == 'sjhx2' then --收集海星2
        return acShjx2Vo,acShjx2VoApi,{'acSjhx2Vo', 'acSjhx2VoApi', 'acSjhx2Dialog'}
    elseif type == "hstqd" then -- 回收特遣队
        return acHstqdVo,acHstqdVoApi,{'acHstqdVo', 'acHstqdVoApi', 'acHstqdDialog'}
    elseif type == 'zbbk' then -- 装扮宝库
        return acZbbkVo,acZbbkVoApi,{'acZbbkVo', 'acZbbkVoApi', 'acZbbkDialog'}
    elseif type == "jynd" then -- 吉运扭蛋
        return acJyndVo,acJyndVoApi,{'acJyndVo', 'acJyndVoApi', 'acJyndDialog'}
    elseif type == 'xrdz' then --雪人大战
        return acXrdzVo,acXrdzVoApi,{'acXrdzVo','acXrdzVoApi','acXrdzDialog'}
    elseif type == 'xnlh' then -- 新年礼盒
        return acXnlhVo,acXnlhVoApi,{'acXnlhVo', 'acXnlhVoApi', 'acXnlhDialog'}
    elseif type == "elslpd" then -- 俄罗斯轮盘赌
        return acElslpdVo,acElslpdVoApi,{'acElslpdVo', 'acElslpdVoApi', 'acElslpdDialog'}
    elseif type == "zbjlds" then
        return acZbjldsVo,acZbjldsVoApi,{'acZbjldsVo','acZbjldsVoApi','acZbjldsDialog','acZbjldsTab1','acZbjldsTab2'}
    elseif type == 'xygj' then -- 携友共进
        return acXygjVo,acXygjVoApi,{'acXygjVo','acXygjVoApi','acXygjDialog'}
    elseif type == 'tycj' then -- 汤圆抽奖
        return acTycjVo,acTycjVoApi,{'acTycjVo', 'acTycjVoApi', 'acTycjDialog'}
    elseif type == 'szrh' then -- 数字融合
        return acSzrhVo,acSzrhVoApi,{'acSzrhVo', 'acSzrhVoApi', 'acSzrhDialog'}
    elseif type == 'smda' then -- 神秘档案
        return acSmdaVo,acSmdaVoApi,{'acSmdaVo', 'acSmdaVoApi'}
    elseif type == 'jtzdy' then -- 军团总动员
        return acJtzdyVo,acJtzdyVoApi,{'acJtzdyVo', 'acJtzdyVoApi', 'acJtzdyDialog'}
    elseif type == 'shcj' then -- 神秘档案
        return acShcjVo,acShcjVoApi,{'acShcjVo', 'acShcjVoApi', 'acShcjDialog'}
    elseif type == 'jldh' then -- 军旅兑换
        return acJldhVo,acJldhVoApi,{'acJldhVo', 'acJldhVoApi', 'acJldhDialog', 'acJldhTab1', 'acJldhTab2'},acJldhDialog
    elseif type == "xycg" then -- 幸运采购
        return acXycgVo,acXycgVoApi,{'acXycgVo', 'acXycgVoApi', 'acXycgDialog'}
    elseif type == "xzzz" then -- 旋转指针
        return acXzzzVo,acXzzzVoApi,{'acXzzzVo', 'acXzzzVoApi', 'acXzzzDialog'}
    elseif type == "xrzz" then -- 旋转指针
        return acXrzzVo,acXrzzVoApi,{'acXrzzVo', 'acXrzzVoApi', 'acXrzzDialog'}
    elseif type == "hllx" then -- 好礼连线
        return acGoodGiftLigatureVo,acGoodGiftLigatureVoApi,{'acGoodGiftLigatureVo','acGoodGiftLigatureVoApi','acGoodGiftLigatureDialog'}
    elseif type == "jjjg" then -- 集结进攻
        return acJjjgVo,acJjjgVoApi,{'acJjjgVo', 'acJjjgVoApi', 'acJjjgDialog'}
    elseif type == "zjbp" then -- 传记比拼
        return acZjbpVo,acZjbpVoApi,{'acZjbpVo', 'acZjbpVoApi', 'acZjbpDialog','acZjbpTab1','acZjbpTab2'}
    elseif type == "ftyx" then -- 飞艇演习
       
        return acFtyxVo,acFtyxVoApi,{'acFtyxVo', 'acFtyxVoApi', 'acFtyxDialog','acFtyxTab1','acFtyxTab2','acFtyxTab3','acFtyxTab4'}
    elseif type == "etjtb" then -- 儿童节活动
        return acEtjtbVo,acEtjtbVoApi,{'acEtjtbVo','acEtjtbVoApi','acEtjtbDialog'}
    elseif type == "ljmx" then -- 历久弥新
        return acLjmxVo,acLjmxVoApi,{'acLjmxVo', 'acLjmxVoApi', 'acLjmxDialog'}
    elseif type == "jsct" then -- 聚沙成塔
        return acJsctVo,acJsctVoApi,{'acJsctVo','acJsctVoApi','acJsctDialog','acJsctTab1','acJsctTab2'}
    elseif type == "jhzz" then -- 军火转赠
        return acJhzzVo,acJhzzVoApi,{'acJhzzVo', 'acJhzzVoApi', 'acJhzzDialog','acJhzzTab1','acJhzzTab2','acJhzzTab3'}
    elseif type == "yjqx" then -- 儿童节活动
        return acYjqxVo,acYjqxVoApi,{'acYjqxVo','acYjqxVoApi','acYjqxDialog','acYjqxTab1','acYjqxTab2','acYjqxTab3'}
    elseif type == "jjry" then -- 机甲荣耀
        return acJjryVo,acJjryVoApi,{'acJjryVo', 'acJjryVoApi', 'acJjryDialog'}
    elseif type == "kxz" then -- 开箱子
        return crazytankVo,crazytankVoApi,{'crazytankVo','crazytankVoApi','crazytankScene'}
    elseif type == "srcx" then -- 双人成行
        return acSrcxVo,acSrcxVoApi,{'acSrcxVo', 'acSrcxVoApi', 'acSrcxDialog'}
    elseif type == "yylm" then -- 鱼跃龙门
        return acYylmVo,acYylmVoApi,{'acYylmVo', 'acYylmVoApi', 'acYylmDialog'}
    elseif type == 'xwlk' then -- 星外来客
        return acXwlkVo,acXwlkVoApi,{'acXwlkVo', 'acXwlkVoApi', 'acXwlkDialog', }
    elseif type == 'xplr' then -- 芯片录入
        return acXplrVo,acXplrVoApi,{'acXplrVo', 'acXplrVoApi', 'acXplrDialog', },acXplrDialog
    elseif type == 'ylc' then -- 幽灵船
        return acYlcVo,acYlcVoApi,{'acYlcVo', 'acYlcVoApi', 'acYlcDialog', }
    elseif type == "lpbx" then -- 
        return acLpbxVo,acLpbxVoApi,{'acLpbxVo', 'acLpbxVoApi', 'acLpbxDialog'}
    elseif type == 'qdzl' then -- 群岛占领
        return acQdzlVo,acQdzlVoApi,{'acQdzlVo', 'acQdzlVoApi', 'acQdzlDialog', }
    elseif type == "ylbd" then -- 银龙部队
        return acYlbdVo,acYlbdVoApi,{'acYlbdVo', 'acYlbdVoApi', 'acYlbdDialog',}
    elseif type == 'jyzdy' then -- 幽灵船
        return acJyzdyVo,acJyzdyVoApi,{'acJyzdyVo', 'acJyzdyVoApi', 'acJyzdyDialog', }
    elseif type == 'zlbs' then --
        return acZlbsVo,acZlbsVoApi,{'acZlbsVo', 'acZlbsVoApi', 'acZlbsDialog'}
    elseif type == 'ydcz' then -- 月度充值
        return acYdczVo,acYdczVoApi,{'acYdczVo', 'acYdczVoApi', 'acYdczDialog', }
    elseif type == 'fshh' then -- 幽灵船
        return acFshhVo,acFshhVoApi,{'acFshhVo', 'acFshhVoApi', 'acFshhDialog', 'acFshhTab1','acFshhTab2','acFshhTab3'}
    elseif type == 'ddp' then -- 对对碰
        return acDdpVo,acDdpVoApi,{'acDdpVo', 'acDdpVoApi', 'acDdpDialog', 'acDdpTab1','acDdpTab2'}
    elseif type == 'cskf' then -- 程式开发
        return acCskfVo,acCskfVoApi,{'acCskfVo', 'acCskfVoApi', 'acCskfDialog', 'acCskfTab1', 'acCskfTab2'},acCskfDialog
    elseif type == 'yzrq' then -- 异种入侵
        return acYzrqVo,acYzrqVoApi,{'acYzrqVo', 'acYzrqVoApi', 'acYzrqDialog'},acYzrqDialog
    elseif type == 'cwzj' then -- 船坞专精
        return acCwzjVo,acCwzjVoApi,{'acCwzjVo', 'acCwzjVoApi', 'acCwzjDialog', 'acCwzjTab1', 'acCwzjTab2'},acCwzjDialog
    elseif type == 'jyxz' then -- 军营箱子特卖
        return acJyxzVo,acJyxzVoApi,{'acJyxzVo', 'acJyxzVoApi', 'acJyxzDialog', 'acJyxzTab1', 'acJyxzTab2'},acJyxzDialog
    elseif type == 'xssh' then -- 下水试航
        return acXsshVo,acXsshVoApi,{'acXsshVo', 'acXsshVoApi', 'acXsshDialog', 'acXsshTab1', 'acXsshTab2', 'acXsshTab3'},acXsshDialog
    elseif type == 'fsjnl' then -- 仿生聚能炉
        return acFsjnlVo,acFsjnlVoApi,{'acFsjnlVo', 'acFsjnlVoApi', 'acFsjnlDialog', }
    elseif type == 'shwj' then -- 深海挖掘
        return acShwjVo,acShwjVoApi,{'acShwjVo', 'acShwjVoApi', 'acShwjDialog', 'acShwjTab1', 'acShwjTab2', 'acShwjBuySD'},acShwjDialog
    elseif type == 'czsxy' then -- 充值活动
        return acCzsxyVo,acCzsxyVoApi,{'acCzsxyVo', 'acCzsxyVoApi', 'acCzsxyDialog', }
    elseif type == 'jjsw' then -- 机甲守卫
        return acJjswVo,acJjswVoApi,{'acJjswVo', 'acJjswVoApi', 'acJjswDialog', 'acJjswTab1', 'acJjswTab2', 'acJjswTab3', 'acJjswBuffSD', 'acJjswSelectSD'},acJjswDialog
    elseif type == 'jlby' then -- 军令编译
        return acJlbyVo,acJlbyVoApi,{'acJlbyVo', 'acJlbyVoApi', 'acJlbyDialog', 'acJlbyTab1', 'acJlbyTab2'},acJlbyDialog
    elseif type == 'jhsz' then -- 进化骰子
        return acJhszVo,acJhszVoApi,{'acJhszVo', 'acJhszVoApi', 'acJhszDialog', }
    elseif type == 'lhgf' then -- 礼花工坊
        return acLhgfVo,acLhgfVoApi,{'acLhgfVo', 'acLhgfVoApi', 'acLhgfDialog',},acLhgfDialog
    elseif type == 'dxwj' then -- 地心挖掘
        return acDxwjVo,acDxwjVoApi,{'acDxwjVo', 'acDxwjVoApi', 'acDxwjDialog', },acDxwjDialog
    elseif type == 'hwsr' then -- 海湾商人
        return acHwsrVo,acHwsrVoApi,{'acHwsrVo', 'acHwsrVoApi', 'acHwsrDialog', 'acHwsrTab1', 'acHwsrTab2'}
    elseif type == 'sjgl' then -- 时间管理
        return acSjglVo,acSjglVoApi,{'acSjglVo', 'acSjglVoApi', 'acSjglDialog', 'acSjglTab1', 'acSjglTab2'}
    elseif type == 'fdqgz' then -- 放大器共振
        return acFdqgzVo,acFdqgzVoApi,{'acFdqgzVo', 'acFdqgzVoApi', 'acFdqgzDialog', }
    elseif type == 'xpggl' then -- 芯片刮刮乐
        return acXpgglVo,acXpgglVoApi,{'acXpgglVo', 'acXpgglVoApi', 'acXpgglDialog', }
    elseif type == 'lhljBox' then -- 联合利剑
        return acLhljBoxVo,acLhljBoxVoApi,{'acLhljBoxVo', 'acLhljBoxVoApi'}
    elseif type == "lhljBzdl" then --宝藏打捞（首充奖励）
        return acLhljBzdlVo,acLhljBzdlVoApi,{'acLhljBzdlVo', 'acLhljBzdlVoApi', 'acLhljBzdlDialog'}
    elseif type == 'xpyfs' then -- 芯片研发所
        return acXpyfsVo,acXpyfsVoApi,{'acXpyfsVo', 'acXpyfsVoApi', 'acXpyfsDialog', 'acXpyfsTab1', 'acXpyfsTab2', "acXpyfsExchangeSD"}
    elseif type == 'yxzhq' then -- 异星转换器
        return acYxzhqVo,acYxzhqVoApi,{'acYxzhqVo', 'acYxzhqVoApi', 'acYxzhqDialog', },acYxzhqDialog
    elseif type == 'double12' then -- 双12
        return acDouble12Vo,acDouble12VoApi,{'acDouble12Vo', 'acDouble12VoApi', 'acDouble12Dialog', }
    elseif type == "xyc" then -- 许愿池
        return acXycVo,acXycVoApi,{'acXycVo', 'acXycVoApi', 'acXycDialog'}, acXycDialog
    elseif type == 'yxrhl' then -- 异星融合炉
        return acYxrhlVo,acYxrhlVoApi,{'acYxrhlVo', 'acYxrhlVoApi', 'acYxrhlDialog', 'acYxrhlSelectSD', 'acYxrhlExchangeSD'}
    elseif type == "zjql" then -- 战舰清理
        return acZjqlVo,acZjqlVoApi,{'acZjqlVo', 'acZjqlVoApi', 'acZjqlDialog', 'acZjqlTab1', 'acZjqlTab2'}, acZjqlDialog
    elseif type == 'lmzj' then -- 浪漫战舰
        return acLmzjVo,acLmzjVoApi,{'acLmzjVo', 'acLmzjVoApi', 'acLmzjDialog', 'acLmzjTab1', 'acLmzjTaskDialog', 'acLmzjVipSD'}
    elseif type == 'qbqq' then -- 幽灵船
        return acQbqqVo,acQbqqVoApi,{'acQbqqVo', 'acQbqqVoApi', 'acQbqqDialog', 'acQbqqTab1','acQbqqTab2','acQbqqTab3'}
    elseif type == "gjwf" then -- 挂机玩法
        return tankAdventureVo,tankAdventureVoApi,{'tankAdventureVo', 'tankAdventureVoApi','tankAdventure/tankAdventureMainDialog'}, tankAdventureMainDialog
    elseif type == "stxd" then -- 沙滩小店（杂货铺改版）
        return acStxdVo,acStxdVoApi,{'acStxdVo', 'acStxdVoApi', 'acStxdDialog'}, acStxdDialog
    elseif type == 'dlsjl' then -- 幽灵船
        return acDlsjlVo,acDlsjlVoApi,{'acDlsjlVo', 'acDlsjlVoApi', 'acDlsjlDialog'}
    elseif type == 'kbhs' then -- 狂暴海兽
        return acKbhsVo,acKbhsVoApi,{'acKbhsVo','acKbhsVoApi'}
    elseif type == 'cuikulaxiu' then -- 摧枯拉朽
        return acCuikulaxiuVo,acCuikulaxiuVoApi,{'acCuikulaxiuVo', 'acCuikulaxiuVoApi', 'acCuikulaxiuDialog', 'acCuikulaxiuTab1', 'acCuikulaxiuTab2'}
    elseif type == "bossbattle" then
        return nil,BossBattleVoApi
    elseif type == 'lbdb' then -- 列兵打靶
        return acLbdbVo,acLbdbVoApi,{'acLbdbVo','acLbdbVoApi', 'acLbdbDialog', 'acLbdbTab1', 'acLbdbTab2', 'acLbdbTab3', 'acLbdbSelectSD'}
    elseif type == "mmpy" then -- 密码破译",
        return acMmpyVo,acMmpyVoApi,{'acMmpyVo', 'acMmpyVoApi', 'acMmpyDialog', 'acMmpyTab1', 'acMmpyTab2', 'acMmpyTab3', 'acMmpyZGSD'}, acMmpyDialog
    elseif type == 'cssx' then -- 擦拭神像
        return acCssxVo,acCssxVoApi,{'acCssxVo', 'acCssxVoApi', 'acCssxDialog', }
    elseif type == 'xymm' then -- 狂暴海兽
        return acXymmVo,acXymmVoApi,{'acXymmVo','acXymmVoApi',"acXymmDialog"}
    elseif type == 'hwlk' then -- 捍卫领空
        return acHwlkVo,acHwlkVoApi,{'acHwlkVo','acHwlkVoApi', 'acHwlkDialog', 'acHwlkTab1', 'acHwlkTab2', 'acHwlkSelectSD'}
    elseif type == 'fyjh' then -- 飞鹰计划
        return acFyjhVo,acFyjhVoApi,{'acFyjhVo', 'acFyjhVoApi', 'acFyjhDialog', }
    elseif type == 'fknd' then -- 疯狂扭蛋
        return acFkndVo,acFkndVoApi,{'acFkndVo','acFkndVoApi',"acFkndDialog", 'acFkndSelectRewardSD', 'acFkndSelectBLSD'}
    elseif type == 'fmhd' then -- 伐木活动组
        return acLoggingVo,acLoggingVoApi,{'acLoggingVo', 'acLoggingVoApi', 'acLoggingDialog'}
    elseif type == 'jdgf' then -- 据点攻防
        return acJdgfVo,acJdgfVoApi,{'acJdgfVo', 'acJdgfVoApi', 'acJdgfDialog', }
    elseif type == 'bjhh' then -- 狂暴海兽
        return acBjhhVo,acBjhhVoApi,{'acBjhhVo','acBjhhVoApi'}
    elseif type == 'mmmy' then -- 秘密贸易
        return acMmmyVo,acMmmyVoApi,{'acMmmyVo', 'acMmmyVoApi', 'acMmmyDialog', 'acMmmyTab1','acMmmyTab2'}
    elseif type == 'qmngy' then -- 奇妙南瓜夜
        return acQmngyVo,acQmngyVoApi,{'acQmngyVo', 'acQmngyVoApi', 'acQmngyDialog'}
    elseif type == 'hdsg' then -- 海钓时光
        return acHdsgVo,acHdsgVoApi,{'acHdsgVo','acHdsgVoApi', 'acHdsgDialog'}
    elseif type == "bzld" then
        return acBzldVo,acBzldVoApi,{'acBzldVo','acBzldVoApi'}
    elseif type == 'qxzz' then -- 枪械组装
        return acQxzzVo,acQxzzVoApi,{'acQxzzVo', 'acQxzzVoApi', 'acQxzzDialog'}
    elseif type == 'zjdmx' then -- 战舰大冒险
        return zjdmxVo,zjdmxVoApi,{'zjdmxVo', 'zjdmxVoApi'}
    elseif type == 'qdjm' then
        return acQdjmVo,acQdjmVoApi,{'acQdjmVo','acQdjmVoApi', 'acQdjmDialog',}
    elseif type == 'hpxj' then -- 火炮行军
        return acHpxjVo,acHpxjVoApi,{'acHpxjVo', 'acHpxjVoApi', 'acHpxjDialog'}
    elseif type == 'hymz' then -- 鸿运满载
        return acHymzVo,acHymzVoApi,{'acHymzVo', 'acHymzVoApi', 'acHymzDialog'}
    elseif type == 'yxcb' then -- 元宵城堡
        return acYxcbVo,acYxcbVoApi,{'acYxcbVo', 'acYxcbVoApi', 'acYxcbDialog'}
    elseif type == 'ksdb' then
        return acKsdbVo,acKsdbVoApi,{'acKsdbVo', 'acKsdbVoApi', 'acKsdbDialog'}
    elseif type == 'ccmz' then
        return acCcmzVo,acCcmzVoApi,{'acCcmzVo', 'acCcmzVoApi', 'acCcmzDialog'}
    elseif type == 'xyggq' then -- 新晋战区
        return acXyggqVo,acXyggqVoApi,{'acXyggqVo', 'acXyggqVoApi', 'acXyggqDialog'}
    elseif type == 'jwdj' then -- 降维打击
        return acJwdjVo,acJwdjVoApi,{'acJwdjVo', 'acJwdjVoApi', 'acJwdjDialog'}
    elseif type == 'twld' then -- 天外来敌
        return acTwldVo,acTwldVoApi,{'acTwldVo', 'acTwldVoApi', 'acTwldDialog'}
    elseif type == "tzjh" then -- 投资计划
        return acTzjhVo,acTzjhVoApi,{'acTzjhVo', 'acTzjhVoApi', 'acTzjhDialog', 'acTzjhTab1','acTzjhTab2'}, acTzjhDialog
    elseif type == "rqxt" then -- 入侵系统
        return acRqxtVo,acRqxtVoApi,{'acRqxtVo', 'acRqxtVoApi', 'acRqxtDialog'}, acRqxtDialog
    elseif type == 'hhzf' then -- 幻海争锋
        return acHhzfVo,acHhzfVoApi,{'acHhzfVo', 'acHhzfVoApi', 'acHhzfDialog', 'acHhzfTab1','acHhzfTab2'}
    elseif type == "jtyf" then -- 军团研发
        return acJtyfVo,acJtyfVoApi,{'acJtyfVo', 'acJtyfVoApi', 'acJtyfDialog', 'acJtyfDialogTab1','acJtyfDialogTab2'}
    elseif type == "jjzb" then -- 机甲整备
        return acJjzbVo,acJjzbVoApi,{'acJjzbVo', 'acJjzbVoApi', 'acJjzbDialog', 'acJjzbTab1','acJjzbTab2','acJjzbTab3'}, acJjzbDialog
    elseif type == "gdxy" then -- 孤岛巡游
        return acGdxyVo,acGdxyVoApi,{'acGdxyVo', 'acGdxyVoApi', 'acGdxyDialog', 'acGdxyTab1','acGdxyTab2'}, acGdxyDialog
    elseif type == "slht" then -- 失落海图
        return acSlhtVo,acSlhtVoApi,{'acSlhtVo', 'acSlhtVoApi', 'acSlhtDialog', 'acSlhtTab1','acSlhtTab2'}, acSlhtDialog
    end
    --##autoCoder##
    return activityVo,activityVoApi,{}
end
