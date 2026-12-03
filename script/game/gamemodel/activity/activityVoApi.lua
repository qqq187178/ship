activityVoApi={
    init = false,  -- 是否已经初始化过数据
    newNum = 0,
	allActivity={},

    callbackNum=0,
    require "luascript/script/game/scene/gamedialog/activityAndNote/activityDialog",
    require "luascript/script/game/gamemodel/activity/activityVo",
    require "luascript/script/game/scene/gamedialog/activityAndNote/activityAndNoteDialog2",
    require "luascript/script/game/gamemodel/activity/activityVoApi2",

}

function activityVoApi:requireByType(type)
    require "luascript/script/componet/propInfoDialog"
	if type == "discount" then
        require "luascript/script/game/gamemodel/activity/acDiscountVo"
        require "luascript/script/game/gamemodel/activity/acDiscountVoApi"
        require "luascript/script/game/scene/gamedialog/activityAndNote/acDiscountDialog"
	elseif type == "moscowGambling" then
        require "luascript/script/game/gamemodel/activity/acMoscowGamblingVo"
        require "luascript/script/game/gamemodel/activity/acMoscowGamblingVoApi"
        require "luascript/script/game/scene/gamedialog/activityAndNote/lotteryDialog"
    elseif type == "moscowGamblingGai" then
        require "luascript/script/game/gamemodel/activity/acMoscowGamblingGaiVo"
        require "luascript/script/game/gamemodel/activity/acMoscowGamblingGaiVoApi"
        require "luascript/script/game/scene/gamedialog/activityAndNote/acMoscowGamblingGaiDialog"        
    elseif type == "firstRecharge" then
    	require "luascript/script/game/gamemodel/activity/acFirstRechargeVo"
        require "luascript/script/game/gamemodel/activity/acFirstRechargeVoApi"
        require "luascript/script/game/scene/gamedialog/activityAndNote/acFirstRechargeDialog"
    elseif type == "fbReward" then
    	require "luascript/script/game/gamemodel/activity/acFbRewardVo"
        require "luascript/script/game/gamemodel/activity/acFbRewardVoApi"
        require "luascript/script/game/scene/gamedialog/activityAndNote/acFbRewardDialog"
	    require "luascript/script/game/scene/gamedialog/activityAndNote/acFbRewardTab1"
	    require "luascript/script/game/scene/gamedialog/activityAndNote/acFbRewardTab2"
    elseif type == "dayRechargeForEquip" then
    	require "luascript/script/game/gamemodel/activity/acDayRechargeForEquipVo"
        require "luascript/script/game/gamemodel/activity/acDayRechargeForEquipVoApi"
        require "luascript/script/game/scene/gamedialog/activityAndNote/acDayRechargeForEquipDialog"
    elseif type == "fightRank" then
        require "luascript/script/game/gamemodel/activity/acFightRankVo"
        require "luascript/script/game/gamemodel/activity/acFightRankVoApi"
        require "luascript/script/game/scene/gamedialog/activityAndNote/acFightRankDialog"
        require "luascript/script/game/scene/gamedialog/activityAndNote/acFightRankTab1"
        require "luascript/script/game/scene/gamedialog/activityAndNote/acFightRankTab2"
    elseif type == "baseLeveling" then
        require "luascript/script/game/gamemodel/activity/acBaseLevelingVo"
        require "luascript/script/game/gamemodel/activity/acBaseLevelingVoApi"
        require "luascript/script/game/scene/gamedialog/activityAndNote/acBaseLevelingDialog"
    elseif type == "wheelFortune" then
        require "luascript/script/game/gamemodel/activity/acRouletteVo"
        require "luascript/script/game/gamemodel/activity/acRouletteVoApi"
        require "luascript/script/game/scene/gamedialog/activityAndNote/acRouletteDialog"
	    require "luascript/script/game/scene/gamedialog/activityAndNote/acRouletteDialogTab1"
	    require "luascript/script/game/scene/gamedialog/activityAndNote/acRouletteDialogTab2"
	    require "luascript/script/game/scene/gamedialog/activityAndNote/acRouletteDialogTab3"
	elseif type == "allianceLevel" then
		require "luascript/script/game/gamemodel/activity/acAllianceLevelVo"
        require "luascript/script/game/gamemodel/activity/acAllianceLevelVoApi"
        require "luascript/script/game/scene/gamedialog/activityAndNote/acAllianceLevelDialog"
        require "luascript/script/game/scene/gamedialog/activityAndNote/acAllianceLevelTab1"
        require "luascript/script/game/scene/gamedialog/activityAndNote/acAllianceLevelTab2"
    elseif type == "allianceFight" then
		require "luascript/script/game/gamemodel/activity/acAllianceFightVo"
        require "luascript/script/game/gamemodel/activity/acAllianceFightVoApi"
        require "luascript/script/game/scene/gamedialog/activityAndNote/acAllianceFightDialog"
        require "luascript/script/game/scene/gamedialog/activityAndNote/acAllianceFightTab1"
        require "luascript/script/game/scene/gamedialog/activityAndNote/acAllianceFightTab2"
    elseif type == "personalHonor" then
        require "luascript/script/game/gamemodel/activity/acPersonalHonorVo"
        require "luascript/script/game/gamemodel/activity/acPersonalHonorVoApi"
        require "luascript/script/game/scene/gamedialog/activityAndNote/acPersonalHonorDialog"
        require "luascript/script/game/scene/gamedialog/activityAndNote/acPersonalHonorTab1"
        require "luascript/script/game/scene/gamedialog/activityAndNote/acPersonalHonorTab2"
    elseif type == "personalCheckPoint" then
        require "luascript/script/game/gamemodel/activity/acPersonalCheckPointVo"
        require "luascript/script/game/gamemodel/activity/acPersonalCheckPointVoApi"
        require "luascript/script/game/scene/gamedialog/activityAndNote/acPersonalCheckPointDialog"
        require "luascript/script/game/scene/gamedialog/activityAndNote/acPersonalCheckPointTab1"
        require "luascript/script/game/scene/gamedialog/activityAndNote/acPersonalCheckPointTab2"
    elseif type == "allianceHonor" then
    	require "luascript/script/game/gamemodel/activity/acAllianceHonorVo"
        require "luascript/script/game/gamemodel/activity/acAllianceHonorVoApi"
        require "luascript/script/game/scene/gamedialog/activityAndNote/acAllianceHonorDialog"
    elseif type == "crystalHarvest" then
        require "luascript/script/game/gamemodel/activity/acCrystalYieldVo"
        require "luascript/script/game/gamemodel/activity/acCrystalYieldVoApi"
        require "luascript/script/game/scene/gamedialog/activityAndNote/acCrystalYieldDialog"
    elseif type == "equipSearch" then
    	require "luascript/script/game/gamemodel/activity/acEquipSearchVo"
        require "luascript/script/game/gamemodel/activity/acEquipSearchVoApi"
        require "luascript/script/game/scene/gamedialog/activityAndNote/acEquipSearchDialogForKo"
        require "luascript/script/game/scene/gamedialog/activityAndNote/acEquipSearchTab1ForKo"
        require "luascript/script/game/scene/gamedialog/activityAndNote/acEquipSearchTab3ForKo"
        require "luascript/script/game/scene/gamedialog/activityAndNote/acEquipSearchDialog"
        require "luascript/script/game/scene/gamedialog/activityAndNote/acEquipSearchTab1"
        require "luascript/script/game/scene/gamedialog/activityAndNote/acEquipSearchTab2"
	elseif type == "rechargeRebate" then
		require "luascript/script/game/gamemodel/activity/acRechargeRebateVo"
        require "luascript/script/game/gamemodel/activity/acRechargeRebateVoApi"
        require "luascript/script/game/scene/gamedialog/activityAndNote/acRechargeRebateDialog"
    elseif type == "customRechargeRebate" then --定制化充值返利 日本
		require "luascript/script/game/gamemodel/activity/acCustomRechargeRebateVo"
        require "luascript/script/game/gamemodel/activity/acCustomRechargeRebateVoApi"
        require "luascript/script/game/scene/gamedialog/activityAndNote/acCustomRechargeRebateDialog"
    elseif type == "monsterComeback" then
        require "luascript/script/game/gamemodel/activity/acMonsterComebackVo"
        require "luascript/script/game/gamemodel/activity/acMonsterComebackVoApi"
        require "luascript/script/game/scene/gamedialog/activityAndNote/acMonsterComebackDialog"
    elseif type == "growingPlan" then
    	require "luascript/script/game/gamemodel/activity/acGrowingPlanVo"
        require "luascript/script/game/gamemodel/activity/acGrowingPlanVoApi"
        require "luascript/script/game/scene/gamedialog/activityAndNote/acGrowingPlanDialog"
	elseif type == "harvestDay" then
    	require "luascript/script/game/gamemodel/activity/acHarvestDayVo"
        require "luascript/script/game/gamemodel/activity/acHarvestDayVoApi"
        require "luascript/script/game/scene/gamedialog/activityAndNote/acHarvestDayDialog"
    elseif type == "oldUserReturn" then
    	require "luascript/script/game/gamemodel/activity/acReturnVo"
        require "luascript/script/game/gamemodel/activity/acReturnVoApi"
        require "luascript/script/game/scene/gamedialog/activityAndNote/acReturnDialog"
        require "luascript/script/game/scene/gamedialog/activityAndNote/acReturnDialogTab1"
        require "luascript/script/game/scene/gamedialog/activityAndNote/acReturnDialogTab2"
    elseif type == "accessoryEvolution" then
    	require "luascript/script/game/gamemodel/activity/acAccessoryUpgradeVo"
        require "luascript/script/game/gamemodel/activity/acAccessoryUpgradeVoApi"
        require "luascript/script/game/scene/gamedialog/activityAndNote/acAccessoryUpgradeDialog"
    elseif type == "accessoryFight" then
    	require "luascript/script/game/gamemodel/activity/acAccessoryFightVo"
        require "luascript/script/game/gamemodel/activity/acAccessoryFightVoApi"
        require "luascript/script/game/scene/gamedialog/activityAndNote/acAccessoryFightDialog"
    elseif type == "allianceDonate" then
    	require "luascript/script/game/gamemodel/activity/acAllianceDonateVo"
        require "luascript/script/game/gamemodel/activity/acAllianceDonateVoApi"
        require "luascript/script/game/scene/gamedialog/activityAndNote/acAllianceDonateDialog"
        require "luascript/script/game/scene/gamedialog/activityAndNote/acAllianceDonateDialogTabIntro"
        require "luascript/script/game/scene/gamedialog/activityAndNote/acAllianceDonateDialogTabRank"
    elseif type == "equipSearchII" then
        if G_isKakao() == true then
            require "luascript/script/game/scene/gamedialog/activityAndNote/acEquipSearchDialogIIForKo"
            require "luascript/script/game/scene/gamedialog/activityAndNote/acEquipSearchIITab1ForKo"
            require "luascript/script/game/scene/gamedialog/activityAndNote/acEquipSearchIITab3ForKo"
        else
            require "luascript/script/game/scene/gamedialog/activityAndNote/acEquipSearchIIDialog"
            require "luascript/script/game/scene/gamedialog/activityAndNote/acEquipSearchIITab1"
        end

        require "luascript/script/game/scene/gamedialog/activityAndNote/acEquipSearchIITab2"
    	require "luascript/script/game/gamemodel/activity/acEquipSearchIIVo"
        require "luascript/script/game/gamemodel/activity/acEquipSearchIIVoApi"
        require "luascript/script/game/scene/gamedialog/activityAndNote/acTreasureOfKafukaDialog"
        require "luascript/script/game/scene/gamedialog/activityAndNote/acTreasureOfKafukaTab1"
        require "luascript/script/game/scene/gamedialog/activityAndNote/acKafukabaozangDialog"
        require "luascript/script/game/scene/gamedialog/activityAndNote/acKafukabaozangTab1"
        require "luascript/script/game/scene/gamedialog/activityAndNote/acKafukabaozangTab2"
        require "luascript/script/game/scene/gamedialog/activityAndNote/acFeixutansuoRewardTip"
    elseif type == "rechargeDouble" then
        require "luascript/script/game/gamemodel/activity/acRechargeDoubleVo"
        require "luascript/script/game/gamemodel/activity/acRechargeDoubleVoApi"
        require "luascript/script/game/scene/gamedialog/activityAndNote/acRechargeDoubleDialog"
    elseif type == "rechargeFight" then
        CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/acRechargeFight/acRechargeFight.plist")
        -- CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/acRechargeFight/dimondjump.plist")
        -- CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/acRechargeFight/starglow2.plist")
        require "luascript/script/game/gamemodel/activity/acRechargeFightVo"
        require "luascript/script/game/gamemodel/activity/acRechargeFightVoApi"
        require "luascript/script/game/scene/gamedialog/activityAndNote/acRechargeFightDialog"
	elseif type == "vipRight" then
        require "luascript/script/game/gamemodel/activity/acVipRightVo"
        require "luascript/script/game/gamemodel/activity/acVipRightVoApi"
        require "luascript/script/game/scene/gamedialog/activityAndNote/acVipRightDialog"
    elseif type == "heartOfIron" then
        require "luascript/script/game/gamemodel/activity/acHeartOfIronVo"
        require "luascript/script/game/gamemodel/activity/acHeartOfIronVoApi"
        require "luascript/script/game/scene/gamedialog/activityAndNote/acHeartOfIronDialog"
    elseif type == "userFund" then
        require "luascript/script/game/gamemodel/activity/acUserFundVo"
        require "luascript/script/game/gamemodel/activity/acUserFundVoApi"
        require "luascript/script/game/scene/gamedialog/activityAndNote/acUserFundDialog"
        require "luascript/script/game/scene/gamedialog/activityAndNote/acUserFundDialogTab1"
        require "luascript/script/game/scene/gamedialog/activityAndNote/acUserFundDialogTab2"
    elseif type == "tendayslogin" then
        require "luascript/script/game/gamemodel/activity/acTenDaysLoginVo"
        require "luascript/script/game/gamemodel/activity/acTenDaysLoginVoApi"
        require "luascript/script/game/scene/gamedialog/activityAndNote/acTenDaysLoginDialog"
    elseif type == "vipAction" then
        require "luascript/script/game/gamemodel/activity/acVipActionVo"
        require "luascript/script/game/gamemodel/activity/acVipActionVoApi"
        require "luascript/script/game/scene/gamedialog/activityAndNote/acVipActionDialog"
    elseif type == "investPlan" then
        require "luascript/script/game/gamemodel/activity/acInvestPlanVo"
        require "luascript/script/game/gamemodel/activity/acInvestPlanVoApi"
        require "luascript/script/game/scene/gamedialog/activityAndNote/acInvestPlanDialog"
    elseif type == "hardGetRich" then
        require "luascript/script/game/gamemodel/activity/acHardGetRichVo"
        require "luascript/script/game/gamemodel/activity/acHardGetRichVoApi"
        require "luascript/script/game/scene/gamedialog/activityAndNote/acHardGetRichDialog"
    elseif type == "wheelFortune4" then
        require "luascript/script/game/gamemodel/activity/acRoulette4Vo"
        require "luascript/script/game/gamemodel/activity/acRoulette4VoApi"
        require "luascript/script/game/scene/gamedialog/activityAndNote/acRoulette4Dialog"
        require "luascript/script/game/scene/gamedialog/activityAndNote/acRoulette4DialogTab1"
        require "luascript/script/game/scene/gamedialog/activityAndNote/acRoulette4DialogTab2"
    elseif type == "openGift" then
        require "luascript/script/game/gamemodel/activity/acOpenGiftVo"
        require "luascript/script/game/gamemodel/activity/acOpenGiftVoApi"
        require "luascript/script/game/scene/gamedialog/activityAndNote/acOpenGiftDialog"
    elseif type == "wheelFortune2" then
        require "luascript/script/game/gamemodel/activity/acRoulette2Vo"
        require "luascript/script/game/gamemodel/activity/acRoulette2VoApi"
        require "luascript/script/game/scene/gamedialog/activityAndNote/acRoulette2Dialog"
        if G_isKakao() == true then
            require "luascript/script/game/scene/gamedialog/activityAndNote/acRoulette2DialogTab1ForKo"
        else
            require "luascript/script/game/scene/gamedialog/activityAndNote/acRoulette2DialogTab1"
        end
        require "luascript/script/game/scene/gamedialog/activityAndNote/acRoulette2DialogTab2"
        require "luascript/script/game/scene/gamedialog/activityAndNote/acRoulette2DialogTab3"
    elseif type == "wheelFortune3" then
        require "luascript/script/game/gamemodel/activity/acRoulette3Vo"
        require "luascript/script/game/gamemodel/activity/acRoulette3VoApi"
        require "luascript/script/game/scene/gamedialog/activityAndNote/acRoulette3Dialog"
        require "luascript/script/game/scene/gamedialog/activityAndNote/acRoulette3DialogTab1"
        require "luascript/script/game/scene/gamedialog/activityAndNote/acRoulette3DialogTab2"
        require "luascript/script/game/scene/gamedialog/activityAndNote/acRoulette3DialogTab3"
    elseif type=="stormrocket" then
        require "luascript/script/game/gamemodel/activity/acStormRocketVo"
        require "luascript/script/game/gamemodel/activity/acStormRocketVoApi"
        require "luascript/script/game/scene/gamedialog/activityAndNote/acStormRocketDialog"
        require "luascript/script/game/scene/gamedialog/activityAndNote/acStormRocketV3Dialog"
    elseif type=="grabRed" then
        require "luascript/script/game/gamemodel/activity/acGrabRedVo"
        require "luascript/script/game/gamemodel/activity/acGrabRedVoApi"
        require "luascript/script/game/scene/gamedialog/activityAndNote/acGrabRedDialog"
        require "luascript/script/game/scene/gamedialog/activityAndNote/acGrabRedGrabDialog"
    elseif type == "armsRace" then -- 军备竞赛
        require "luascript/script/componet/recodeDialog"
        require "luascript/script/game/gamemodel/activity/acArmsRaceVo"
        require "luascript/script/game/gamemodel/activity/acArmsRaceVoApi"
        require "luascript/script/game/scene/gamedialog/activityAndNote/acArmsRaceDialog"
    elseif type == "slotMachine" then -- 老虎机
        require "luascript/script/game/gamemodel/activity/acSlotMachineVo"
        require "luascript/script/game/gamemodel/activity/acSlotMachineVoApi"
        require "luascript/script/game/scene/gamedialog/activityAndNote/acSlotMachineDialog"
        require "luascript/script/game/scene/gamedialog/activityAndNote/acSlotMachineExchangeDialog"
    elseif type == "slotMachine2" then -- 老虎机
        require "luascript/script/game/gamemodel/activity/acSlotMachine2Vo"
        require "luascript/script/game/gamemodel/activity/acSlotMachine2VoApi"
        require "luascript/script/game/scene/gamedialog/activityAndNote/acSlotMachine2Dialog"
        require "luascript/script/game/scene/gamedialog/activityAndNote/acSlotMachineExchange2Dialog"
    elseif type == "customLottery" then -- 老虎机
        require "luascript/script/game/gamemodel/activity/acCustomLotteryVo"
        require "luascript/script/game/gamemodel/activity/acCustomLotteryVoApi"
        require "luascript/script/game/scene/gamedialog/activityAndNote/acCustomLotteryDialog"
    elseif type == "slotMachineCommon" then -- 幸运抽奖
        require "luascript/script/game/gamemodel/activity/acSlotMachineCommonVo"
        require "luascript/script/game/gamemodel/activity/acSlotMachineCommonVoApi"
        if G_isKakao() == true then
            require "luascript/script/game/scene/gamedialog/activityAndNote/acSlotMachineCommonDialogForKo"
        else
            require "luascript/script/game/scene/gamedialog/activityAndNote/acSlotMachineCommonDialog"
        end
        require "luascript/script/game/scene/gamedialog/activityAndNote/acSlotMachineExchangeCommonDialog"
    elseif type == "shareHappiness" then -- 有福同享
        require "luascript/script/game/gamemodel/activity/acShareHappinessVo"
        require "luascript/script/game/gamemodel/activity/acShareHappinessVoApi"
        require "luascript/script/game/scene/gamedialog/activityAndNote/acShareHappinessDialog"
        require "luascript/script/game/scene/gamedialog/activityAndNote/acShareHappinessTab1"
        require "luascript/script/game/scene/gamedialog/activityAndNote/acShareHappinessTab2"
    elseif type == "holdGround" then -- 坚守阵地
        require "luascript/script/game/gamemodel/activity/acHoldGroundVo"
        require "luascript/script/game/gamemodel/activity/acHoldGroundVoApi"
        require "luascript/script/game/scene/gamedialog/activityAndNote/acHoldGroundDialog"
        
    elseif type == "fundsRecruit" then --军团招募
        require "luascript/script/game/gamemodel/activity/acFundsRecruitVo"
        require "luascript/script/game/gamemodel/activity/acFundsRecruitVoApi"
        require "luascript/script/game/scene/gamedialog/activityAndNote/acFundsRecruitDialog"
    elseif type == "continueRecharge" then --连续充值领大礼
        require "luascript/script/game/gamemodel/activity/acContinueRechargeVo"
        require "luascript/script/game/gamemodel/activity/acContinueRechargeVoApi"
        require "luascript/script/game/scene/gamedialog/activityAndNote/acContinueRechargeDialog"
    elseif type == "rewardingBack" then --满载而归
        require "luascript/script/game/gamemodel/activity/acRewardingBackVo"
        require "luascript/script/game/gamemodel/activity/acRewardingBackVoApi"
        require "luascript/script/game/scene/gamedialog/activityAndNote/acRewardingBackDialog"
    elseif type == "miBao" then -- 秘宝探寻
        require "luascript/script/game/gamemodel/activity/acMiBaoVo"
        require "luascript/script/game/gamemodel/activity/acMiBaoVoApi"
        CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/mibaoImage.plist")
        require "luascript/script/game/scene/gamedialog/activityAndNote/acMiBaoDialog"
    elseif type == "leveling" then -- 冲级三重奏
        require "luascript/script/game/gamemodel/activity/acLevelingVo"
        require "luascript/script/game/gamemodel/activity/acLevelingVoApi"
        require "luascript/script/game/scene/gamedialog/activityAndNote/acLevelingDialog"
    elseif type == "leveling2" then -- 冲级三重奏
        require "luascript/script/game/gamemodel/activity/acLeveling2Vo"
        require "luascript/script/game/gamemodel/activity/acLeveling2VoApi"
        require "luascript/script/game/scene/gamedialog/activityAndNote/acLeveling2Dialog"
    elseif type == "holdGround1" then -- 新兵军饷，坚守阵地改配置
        require "luascript/script/game/gamemodel/activity/acHoldGround1Vo"
        require "luascript/script/game/gamemodel/activity/acHoldGround1VoApi"
        require "luascript/script/game/scene/gamedialog/activityAndNote/acHoldGround1Dialog"
     elseif type == "autumnCarnival" then -- 中秋狂欢
        require "luascript/script/game/gamemodel/activity/acAutumnCarnivalVo"
        require "luascript/script/game/gamemodel/activity/acAutumnCarnivalVoApi"
        require "luascript/script/game/scene/gamedialog/activityAndNote/acAutumnCarnivalDialog"
    elseif type == "luckUp" then -- 周末狂欢
        require "luascript/script/game/gamemodel/activity/acLuckUpVo"
        require "luascript/script/game/gamemodel/activity/acLuckUpVoApi"
        require "luascript/script/game/scene/gamedialog/activityAndNote/acLuckUpDialog"
    elseif type == "republicHui" then -- 共和国之辉
        if G_isKakao() == true then
            CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/acTopBkg.plist")
            CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/acRepublicHuiForKo.plist")
            require "luascript/script/game/scene/gamedialog/activityAndNote/acRepublicHuiDialogForKo"
        else
            CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/acRepublicHui.plist")
            require "luascript/script/game/scene/gamedialog/activityAndNote/acRepublicHuiDialog"
        end
        require "luascript/script/game/gamemodel/activity/acRepublicHuiVo"
        require "luascript/script/game/gamemodel/activity/acRepublicHuiVoApi"

    elseif type == "calls" then -- 战地通讯
        require "luascript/script/game/gamemodel/activity/acCallsVo"
        require "luascript/script/game/gamemodel/activity/acCallsVoApi"
        require "luascript/script/game/scene/gamedialog/activityAndNote/acCallsDialog"
        require "luascript/script/game/scene/gamedialog/activityAndNote/acCallsExchangeDialog"

    elseif type == "newTech" then -- 技术革新
        require "luascript/script/game/gamemodel/activity/acNewTechVo"
        require "luascript/script/game/gamemodel/activity/acNewTechVoApi"
        require "luascript/script/game/scene/gamedialog/activityAndNote/acNewTechDialog"
        require "luascript/script/game/scene/gamedialog/activityAndNote/acNewTechTab"
    elseif type == "nationalCampaign" then -- 国庆攻势
        require "luascript/script/game/gamemodel/activity/acNationalCampaignVo"
        require "luascript/script/game/gamemodel/activity/acNationalCampaignVoApi"
        require "luascript/script/game/scene/gamedialog/activityAndNote/acNationalCampaignDialog"
    elseif type == "ghostWars" then -- 驱鬼大战
        require "luascript/script/game/gamemodel/activity/acGhostWarsVo"
        require "luascript/script/game/gamemodel/activity/acGhostWarsVoApi"
        require "luascript/script/game/scene/gamedialog/activityAndNote/acGhostWarsDialog"
     elseif type == "doorGhost" then -- 驱鬼大战
        require "luascript/script/game/gamemodel/activity/acDoorGhostVo"
        require "luascript/script/game/gamemodel/activity/acDoorGhostVoApi"
        require "luascript/script/game/scene/gamedialog/activityAndNote/acDoorGhostDialog"
        require "luascript/script/game/scene/gamedialog/activityAndNote/acDoorGhostTab1"
        require "luascript/script/game/scene/gamedialog/activityAndNote/acDoorGhostTab2"
    elseif type == "refitPlanT99" then -- 改装计划——T99
        require "luascript/script/game/gamemodel/activity/acRefitPlanVo"
        require "luascript/script/game/gamemodel/activity/acRefitPlanVoApi"
        require "luascript/script/game/scene/gamedialog/activityAndNote/acRefitPlanDialog"
        require "luascript/script/game/scene/gamedialog/activityAndNote/acRefitPlanDialogTab1"
        require "luascript/script/game/scene/gamedialog/activityAndNote/acRefitPlanDialogTab2"
    elseif type == "qunfenglaixi" then -- 群蜂来袭
        require "luascript/script/game/gamemodel/activity/acQunfenglaixiVo"
        require "luascript/script/game/gamemodel/activity/acQunfenglaixiVoApi"
        require "luascript/script/game/scene/gamedialog/activityAndNote/acQunfenglaixiDialog"
        require "luascript/script/game/scene/gamedialog/activityAndNote/acQunfenglaixiTab1"
        require "luascript/script/game/scene/gamedialog/activityAndNote/acQunfenglaixiTab2"
    elseif type == "preparingPeak" then -- 备战巅峰
        require "luascript/script/game/gamemodel/activity/acPreparingPeakVo"
        require "luascript/script/game/gamemodel/activity/acPreparingPeakVoApi"
        require "luascript/script/game/scene/gamedialog/activityAndNote/acPreparingPeakDialog"
     elseif type == "singles" then -- 脱光行动
        require "luascript/script/game/gamemodel/activity/acSinglesVo"
        require "luascript/script/game/gamemodel/activity/acSinglesVoApi"
        require "luascript/script/game/scene/gamedialog/activityAndNote/acSinglesDialog"
        require "luascript/script/game/scene/gamedialog/activityAndNote/acSinglesTab1"
        require "luascript/script/game/scene/gamedialog/activityAndNote/acSinglesTab2"
    elseif type == "jidongbudui" then -- "鸡"动部队
        if G_isKakao() == true then
            CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/acTopBkg.plist")
            -- CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/acJiDongBuDuiForKo.plist")
            require "luascript/script/game/scene/gamedialog/activityAndNote/acJidongbuduiDialogForKo"
            require "luascript/script/game/scene/gamedialog/activityAndNote/acJidongbuduiTabForKo1"
        else
            require "luascript/script/game/scene/gamedialog/activityAndNote/acJidongbuduiDialog"
            require "luascript/script/game/scene/gamedialog/activityAndNote/acJidongbuduiTab1"
        end
        require "luascript/script/game/gamemodel/activity/acJidongbuduiVo"
        require "luascript/script/game/gamemodel/activity/acJidongbuduiVoApi"
        require "luascript/script/game/scene/gamedialog/activityAndNote/acJidongbuduiTab2"
        require "luascript/script/game/scene/gamedialog/activityAndNote/acJidongbuduiRecord"
    -- elseif type =="baifudali" then
    --     require "luascript/script/game/gamemodel/activity/acBaifudaliVo"
    --     require "luascript/script/game/gamemodel/activity/acBaifudaliVoApi"
    --     require "luascript/script/game/scene/gamedialog/activityAndNote/acBaifudaliDialog"
    elseif type == "feixutansuo" then -- 改装计划——T99
        require "luascript/script/game/gamemodel/activity/acFeixutansuoVo"
        require "luascript/script/game/gamemodel/activity/acFeixutansuoVoApi"
        require "luascript/script/game/scene/gamedialog/activityAndNote/acFeixutansuoDialog"
        require "luascript/script/game/scene/gamedialog/activityAndNote/acFeixutansuoTab1"
        require "luascript/script/game/scene/gamedialog/activityAndNote/acFeixutansuoTab2"
        require "luascript/script/game/scene/gamedialog/activityAndNote/acFeixutansuoRewardTip"

    elseif type == "kuangnuzhishi" then -- 摧枯拉朽
        require "luascript/script/game/gamemodel/activity/acKuangnuzhishiVo"
        require "luascript/script/game/gamemodel/activity/acKuangnuzhishiVoApi"
        require "luascript/script/game/scene/gamedialog/activityAndNote/acKuangnuzhishiDialog"
        require "luascript/script/game/scene/gamedialog/activityAndNote/acKuangnuzhishiTab1"
        require "luascript/script/game/scene/gamedialog/activityAndNote/acKuangnuzhishiTab2"
    elseif type == "zhenqinghuikui" then --坦克轮盘（ 飞流 ）
        require "luascript/script/game/gamemodel/activity/acRoulette5Vo"
        require "luascript/script/game/gamemodel/activity/acRoulette5VoApi"
        require "luascript/script/game/scene/gamedialog/activityAndNote/acRoulette5Dialog"
        require "luascript/script/game/scene/gamedialog/activityAndNote/acRoulette5Tab1"
        require "luascript/script/game/scene/gamedialog/activityAndNote/acRoulette5Tab2"
     elseif type =="shengdanbaozang" then
        require "luascript/script/game/gamemodel/activity/acShengdanbaozangVo"
        require "luascript/script/game/gamemodel/activity/acShengdanbaozangVoApi"
        require "luascript/script/game/scene/gamedialog/activityAndNote/acShengdanbaozangDialog"
        require "luascript/script/game/scene/gamedialog/activityAndNote/acShengdanbaozangTab1"
        require "luascript/script/game/scene/gamedialog/activityAndNote/acShengdanbaozangTab2"      
    elseif type =="shengdankuanghuan" then
        require "luascript/script/game/gamemodel/activity/acShengdankuanghuanVo"
        require "luascript/script/game/gamemodel/activity/acShengdankuanghuanVoApi"
        require "luascript/script/game/scene/gamedialog/activityAndNote/acShengdankuanghuanDialog"
        require "luascript/script/game/scene/gamedialog/activityAndNote/acShengdankuanghuanTab1"
        require "luascript/script/game/scene/gamedialog/activityAndNote/acShengdankuanghuanTab2"
    elseif type == "yuandanxianli" then --元旦献礼
        require "luascript/script/game/gamemodel/activity/acYuandanxianliVo"
        require "luascript/script/game/gamemodel/activity/acYuandanxianliVoApi"
        require "luascript/script/game/scene/gamedialog/activityAndNote/acYuandanxianliDialog"
        require "luascript/script/game/scene/gamedialog/activityAndNote/acYuandanxianliDialogTab1"
        require "luascript/script/game/scene/gamedialog/activityAndNote/acYuandanxianliDialogTab2"
        require "luascript/script/game/scene/gamedialog/activityAndNote/acYuandanxianliDialogTab3"
     elseif type =="onlineReward" then
        require "luascript/script/game/gamemodel/activity/acOnlineRewardVo"
        require "luascript/script/game/gamemodel/activity/acOnlineRewardVoApi"
        require "luascript/script/game/scene/gamedialog/activityAndNote/acOnlineRewardDialog"
        require "luascript/script/game/scene/gamedialog/activityAndNote/acFeixutansuoRewardTip"
     elseif type == "tankjianianhua" then -- 坦克嘉年华
        require "luascript/script/game/gamemodel/activity/acTankjianianhuaVo"
        require "luascript/script/game/gamemodel/activity/acTankjianianhuaVoApi"
        require "luascript/script/game/scene/gamedialog/activityAndNote/acTankjianianhuaDialog"
        require "luascript/script/game/scene/gamedialog/activityAndNote/acTankjianianhuaExplain"
     elseif type == "shuijinghuikui" then -- 水晶回馈
        require "luascript/script/game/gamemodel/activity/acShuijinghuikuiVo"
        require "luascript/script/game/gamemodel/activity/acShuijinghuikuiVoApi"
        require "luascript/script/game/scene/gamedialog/activityAndNote/acShuijinghuikuiDialog"

    elseif type == "xinchunhongbao" then -- 新春红包
        require "luascript/script/game/gamemodel/activity/acXinchunhongbaoVo"
        require "luascript/script/game/gamemodel/activity/acXinchunhongbaoVoApi"
        require "luascript/script/game/scene/gamedialog/activityAndNote/acXinchunhongbaoDialog"
        require "luascript/script/game/scene/gamedialog/activityAndNote/acXinchunhongbaoSmallDialog"
        require "luascript/script/game/scene/gamedialog/activityAndNote/acFeixutansuoRewardTip"
    elseif type == "junzipaisong" then --军资派送
        if G_isKakao() == true then
            CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/acTopBkg.plist")
            require "luascript/script/game/scene/gamedialog/activityAndNote/acJunzipaisongForKoDialog"
        else
            require "luascript/script/game/scene/gamedialog/activityAndNote/acJunzipaisongDialog"
        end
        require "luascript/script/game/gamemodel/activity/acJunzipaisongVo"
        require "luascript/script/game/gamemodel/activity/acJunzipaisongVoApi"
    elseif type =="chongzhiyouli" then
        require "luascript/script/game/gamemodel/activity/acChongZhiYouLiVo"
        require "luascript/script/game/gamemodel/activity/acChongZhiYouLiVoApi"
        require "luascript/script/game/scene/gamedialog/activityAndNote/acChongZhiYouLiDialog"
    elseif type == "junshijiangtan" then --军事学院
        require "luascript/script/game/gamemodel/activity/acJunshijiangtanVo"
        require "luascript/script/game/gamemodel/activity/acJunshijiangtanVoApi"
        CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/serverWarCommon.plist")
        require "luascript/script/game/scene/gamedialog/activityAndNote/acJunshijiangtanDialog"
        require "luascript/script/game/scene/gamedialog/activityAndNote/acJunshijiangtanTab1"
        require "luascript/script/game/scene/gamedialog/activityAndNote/acJunshijiangtanTab2"
    elseif type =="songjiangling" then
        require "luascript/script/game/gamemodel/activity/acSendGeneralVo"
        require "luascript/script/game/gamemodel/activity/acSendGeneralVoApi"
        require "luascript/script/game/scene/gamedialog/activityAndNote/acSendGeneralDialog"       
    elseif type =="huoxianmingjianggai" then
        require "luascript/script/game/gamemodel/activity/acMingjiangVo"
        require "luascript/script/game/gamemodel/activity/acMingjiangVoApi"
        require "luascript/script/game/scene/gamedialog/activityAndNote/acMingjiangDialog"
        require "luascript/script/game/scene/gamedialog/activityAndNote/acMingjiangTab1"
        require "luascript/script/game/scene/gamedialog/activityAndNote/acMingjiangTab2"
    elseif type =="xingyunzhuanpan" then
        require "luascript/script/game/gamemodel/activity/acMayDayVo"
        require "luascript/script/game/gamemodel/activity/acMayDayVoApi"
        require "luascript/script/game/scene/gamedialog/activityAndNote/acMayDayDialog"
        require "luascript/script/game/scene/gamedialog/activityAndNote/acMayDayTab1"
        require "luascript/script/game/scene/gamedialog/activityAndNote/acMayDayTab2"
    elseif type =="taibumperweek" then
        require "luascript/script/game/gamemodel/activity/acTitaniumOfharvestVo"
        require "luascript/script/game/gamemodel/activity/acTitaniumOfharvestVoApi"
        require "luascript/script/game/scene/gamedialog/activityAndNote/acTitaniumOfharvestDialog"
        require "luascript/script/game/scene/gamedialog/activityAndNote/acTitaniumOfharvestTab1"
        require "luascript/script/game/scene/gamedialog/activityAndNote/acTitaniumOfharvestTab2"
        require "luascript/script/game/scene/gamedialog/activityAndNote/acTitaniumOfharvestTab3"
    elseif type == "battleRoad" then
        require "luascript/script/game/gamemodel/activity/acBattleRoadVo"
        require "luascript/script/game/gamemodel/activity/acBattleRoadVoApi"
        require "luascript/script/game/scene/gamedialog/activityAndNote/acBattleRoadDialog"
    elseif type == "qixi" then
        CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("boatImage/mainUi/activity/acQiXi.plist")
        require "luascript/script/game/gamemodel/activity/acQiXiVo"
        require "luascript/script/game/gamemodel/activity/acQiXiVoApi"
        require "luascript/script/game/scene/gamedialog/activityAndNote/acQiXiDialog"
    elseif type =="yuedujiangling" then
        require "luascript/script/game/gamemodel/activity/acYueduHeroVo"
        require "luascript/script/game/gamemodel/activity/acYueduHeroVoApi"
        require "luascript/script/game/scene/gamedialog/activityAndNote/acYueduHeroDialog"
    elseif type =="kafkagift" then
        require "luascript/script/game/gamemodel/activity/acKafkaGiftVo"
        require "luascript/script/game/gamemodel/activity/acKafkaGiftVoApi"
        require "luascript/script/game/scene/gamedialog/activityAndNote/acKafkaGiftDialog"
        require "luascript/script/game/scene/gamedialog/activityAndNote/acKafkaGiftSmallDialog"
    elseif type =="speedupdisc" then
        require "luascript/script/game/gamemodel/activity/acSpeedUpDiscVo"
        require "luascript/script/game/gamemodel/activity/acSpeedUpDiscVoApi"
        require "luascript/script/game/scene/gamedialog/activityAndNote/acSpeedUpDiscDialog"
    elseif type =="monthlysign" then
        require "luascript/script/game/gamemodel/activity/acMonthlysignVo"
        require "luascript/script/game/gamemodel/activity/acMonthlysignVoApi"
        require "luascript/script/game/scene/gamedialog/activityAndNote/acMonthlysignDialog"
        require "luascript/script/game/scene/gamedialog/activityAndNote/acMonthlysignFree"
        require "luascript/script/game/scene/gamedialog/activityAndNote/acMonthlysignPay"
    elseif type =="wanshengjiedazuozhan" then -- 万圣节大作战
        require "luascript/script/game/gamemodel/activity/acWanshengjiedazuozhanVo"
        require "luascript/script/game/gamemodel/activity/acWanshengjiedazuozhanVoApi"
        require "luascript/script/game/scene/gamedialog/activityAndNote/acWanshengjiedazuozhanDialog"
        require "luascript/script/game/scene/gamedialog/activityAndNote/acWanshengjiedazuozhanTab2"
        -- if(G_isJapan() == true) then
            require "luascript/script/game/scene/gamedialog/activityAndNote/acWanshengjiedazuozhanTab1_ja"
        -- else
        --     require "luascript/script/game/scene/gamedialog/activityAndNote/acWanshengjiedazuozhanTab1"
        -- end
    elseif type =="zhanshuyantao" then --战术研讨
        require "luascript/script/game/gamemodel/activity/acTacticalDiscussVo"
        require "luascript/script/game/gamemodel/activity/acTacticalDiscussVoApi"
        require "luascript/script/game/scene/gamedialog/activityAndNote/acTacticalDiscussDialog"
    elseif type == "yongwangzhiqian" then--勇往直前
        require "luascript/script/game/gamemodel/activity/acMoveForwardVo"
        require "luascript/script/game/gamemodel/activity/acMoveForwardVoApi"
        require "luascript/script/game/scene/gamedialog/activityAndNote/acMoveForwardDialog"
    elseif type == "searchEasterEgg" then
        require "luascript/script/game/gamemodel/activity/acSearchEasterEggVo"
        require "luascript/script/game/gamemodel/activity/acSearchEasterEggVoApi"
        require "luascript/script/game/scene/gamedialog/activityAndNote/acSearchEasterEggDialog"
    elseif type == "eastergift" then
        require "luascript/script/game/gamemodel/activity/acEasterGiftVo"
        require "luascript/script/game/gamemodel/activity/acEasterGiftVoApi"
        require "luascript/script/game/scene/gamedialog/activityAndNote/acEasterGiftDialogForJanpa"
    elseif type == "hundredactive" then--舰队版百服大礼（跟坦克的百福大礼活动不同）
        require "luascript/script/game/gamemodel/activity/acHundredactiveVo"
        require "luascript/script/game/gamemodel/activity/acHundredactiveVoApi"
        require "luascript/script/game/scene/gamedialog/activityAndNote/acHundredactiveDialog"
    elseif type =="yunshiyelian" then
        require "luascript/script/game/scene/gamedialog/activityAndNote/acYunShiYeLianDialog"
        require "luascript/script/game/scene/gamedialog/activityAndNote/acYunShiYeLianTab1"
        require "luascript/script/game/scene/gamedialog/activityAndNote/acYunShiYeLianTab2"
        require "luascript/script/game/gamemodel/activity/acYunShiYeLianVo"
        require "luascript/script/game/gamemodel/activity/acYunShiYeLianVoApi"
    elseif type =="pjjnh" then
        require "luascript/script/game/scene/gamedialog/activityAndNote/acPjjnhDialog"
        require "luascript/script/game/gamemodel/activity/acPjjnhVo"
        require "luascript/script/game/gamemodel/activity/acPjjnhVoApi"
    elseif type =="rechargeFeedback" then -- 充值大回馈
        require "luascript/script/game/gamemodel/activity/acRechargeFeedbackVo"
        require "luascript/script/game/gamemodel/activity/acRechargeFeedbackVoApi"
        require "luascript/script/game/scene/gamedialog/activityAndNote/acRechargeFeedbackDialog"
    elseif type == "rechargebag" then
        require "luascript/script/game/scene/gamedialog/activityAndNote/acRechargeBagDialog"
        require "luascript/script/game/scene/gamedialog/activityAndNote/acRechargeBagTab1"
        require "luascript/script/game/scene/gamedialog/activityAndNote/acRechargeBagTab2"
        require "luascript/script/game/gamemodel/activity/acRechargeBagVo"
        require "luascript/script/game/gamemodel/activity/acRechargeBagVoApi"
    elseif type =="benfuqianxian" then
        require "luascript/script/game/scene/gamedialog/activityAndNote/acBenfuqianxianDialog"
        require "luascript/script/game/scene/gamedialog/activityAndNote/acBenfuqianxianTab1"
        require "luascript/script/game/scene/gamedialog/activityAndNote/acBenfuqianxianTab2"
        require "luascript/script/game/gamemodel/activity/acBenfuqianxianVo"
        require "luascript/script/game/gamemodel/activity/acBenfuqianxianVoApi"
    elseif type =="twohero" then
        require "luascript/script/game/gamemodel/activity/acHeroGiftVo"
        require "luascript/script/game/gamemodel/activity/acHeroGiftVoApi"
        require "luascript/script/game/scene/gamedialog/activityAndNote/acHeroGiftDialog"
        require "luascript/script/game/scene/gamedialog/activityAndNote/acHeroGiftTab1"
        require "luascript/script/game/scene/gamedialog/activityAndNote/acHeroGiftTab2"
    elseif type =="diancitanke" then
        require "luascript/script/game/gamemodel/activity/acDiancitankeVo"
        require "luascript/script/game/gamemodel/activity/acDiancitankeVoApi"
        require "luascript/script/game/scene/gamedialog/activityAndNote/acDiancitankeDialog"
        require "luascript/script/game/scene/gamedialog/activityAndNote/acDiancitankeTab1"
        require "luascript/script/game/scene/gamedialog/activityAndNote/acDiancitankeTab2"
    elseif type =="olympic" then 
        require "luascript/script/game/scene/gamedialog/activityAndNote/acOlympicDialog"
        require "luascript/script/game/scene/gamedialog/activityAndNote/acOlympicGetRewardDialog"
        require "luascript/script/game/scene/gamedialog/activityAndNote/acOlympicRecordDialog"
        require "luascript/script/game/scene/gamedialog/activityAndNote/acOlympicAwardRuleDialog"
        require "luascript/script/game/gamemodel/activity/acOlympicVo"
        require "luascript/script/game/gamemodel/activity/acOlympicVoApi"
    elseif type =="superEquipEvent" then 
        require "luascript/script/game/scene/gamedialog/activityAndNote/acSuperEquipEventDialog"
        require "luascript/script/game/gamemodel/activity/acSuperEquipEventVo"
        require "luascript/script/game/gamemodel/activity/acSuperEquipEventVoApi"
    elseif type =="mingjiangpeiyang" then
        require "luascript/script/game/scene/gamedialog/activityAndNote/acMingjiangpeiyangDialog"
        require "luascript/script/game/gamemodel/activity/acMingjiangpeiyangVo"
        require "luascript/script/game/gamemodel/activity/acMingjiangpeiyangVoApi"
    elseif type=="midautumn" then
        require "luascript/script/game/scene/gamedialog/activityAndNote/acMidAutumnDialog"
        require "luascript/script/game/scene/gamedialog/activityAndNote/acChunjiepanshengSmallDialog"
        require "luascript/script/game/gamemodel/activity/acMidAutumnVo"
        require "luascript/script/game/gamemodel/activity/acMidAutumnVoApi"
    elseif type =="superEquipOff" then
        require "luascript/script/game/scene/gamedialog/activityAndNote/acSuperEquipOffDialog"
        require "luascript/script/game/gamemodel/activity/acSuperEquipOffVo"
        require "luascript/script/game/gamemodel/activity/acSuperEquipOffVoApi"
    elseif type == "nationalDay" then
        require "luascript/script/game/scene/gamedialog/activityAndNote/acNationalDayDialog"
        require "luascript/script/game/scene/gamedialog/activityAndNote/acNationalDayTab1"
        require "luascript/script/game/scene/gamedialog/activityAndNote/acNationalDayTab2"
        require "luascript/script/game/scene/gamedialog/activityAndNote/acNationalDayTab3"
        require "luascript/script/game/scene/gamedialog/activityAndNote/acNationalDayAwardDialog"
        require "luascript/script/game/gamemodel/activity/acNationalDayVo"
        require "luascript/script/game/gamemodel/activity/acNationalDayVoApi"
    elseif type =="anniversary" then
        require "luascript/script/game/scene/gamedialog/activityAndNote/acAnniversaryDialog"
        require "luascript/script/game/scene/gamedialog/activityAndNote/acAnniversaryTab1"
        require "luascript/script/game/scene/gamedialog/activityAndNote/acAnniversaryTab2"
        require "luascript/script/game/scene/gamedialog/activityAndNote/acAnniversaryLR"
        require "luascript/script/game/gamemodel/activity/acAnniversaryVo"
        require "luascript/script/game/gamemodel/activity/acAnniversaryVoApi"
    elseif type =="christmasfight" then--圣诞节大作战回馈
        require "luascript/script/game/gamemodel/activity/acChristmasFightVo"
        require "luascript/script/game/gamemodel/activity/acChristmasFightVoApi"
        require "luascript/script/game/scene/gamedialog/activityAndNote/acChristmasFightDialog"
        require "luascript/script/game/scene/gamedialog/activityAndNote/acChristmasFightTab1"
        require "luascript/script/game/scene/gamedialog/activityAndNote/acChristmasFightTab2"
        require "luascript/script/game/scene/gamedialog/activityAndNote/acChristmasFightTab3"       
    elseif type == "halloween" then
        require "luascript/script/game/gamemodel/activity/acSweetTroubleVo"
        require "luascript/script/game/gamemodel/activity/acSweetTroubleVoApi"
        require "luascript/script/game/scene/gamedialog/activityAndNote/acSweetTroubleDialog"
        require "luascript/script/game/scene/gamedialog/activityAndNote/acSweetTroubleTab1"
        require "luascript/script/game/scene/gamedialog/activityAndNote/acSweetTroubleTab2"
    elseif type =="double11" then -- 积分翻盘
        require "luascript/script/game/gamemodel/activity/acDouble11Vo"
        require "luascript/script/game/gamemodel/activity/acDouble11VoApi"
        require "luascript/script/game/scene/gamedialog/activityAndNote/acDouble11Tab1"
        require "luascript/script/game/scene/gamedialog/activityAndNote/acDouble11Tab2"
        require "luascript/script/game/scene/gamedialog/activityAndNote/acDouble11Dialog"
        require "luascript/script/game/scene/gamedialog/activityAndNote/acDouble11SellDialog"
    elseif type == "limitsequip" then
        require "luascript/script/game/scene/gamedialog/activityAndNote/acSuperEquipLimitDialog"
        require "luascript/script/game/scene/gamedialog/activityAndNote/acSuperEquipLimitTab1"
        require "luascript/script/game/scene/gamedialog/activityAndNote/acSuperEquipLimitTab2"
        require "luascript/script/game/gamemodel/activity/acSuperEquipLimitVo"
        require "luascript/script/game/gamemodel/activity/acSuperEquipLimitVoApi"
    elseif type =="shengdanqianxi" then--圣诞前夕
        require "luascript/script/game/gamemodel/activity/acChrisEveVo"
        require "luascript/script/game/gamemodel/activity/acChrisEveVoApi"
        require "luascript/script/game/scene/gamedialog/activityAndNote/acChrisEveDialog"
        require "luascript/script/game/scene/gamedialog/activityAndNote/acChrisEveSmallDialog"
        require "luascript/script/game/scene/gamedialog/activityAndNote/acChrisEveTab3"
        require "luascript/script/game/scene/gamedialog/activityAndNote/acChrisEveTab2"
        require "luascript/script/game/scene/gamedialog/activityAndNote/acChrisEveTab1"
    elseif type=="openyear2024" then
        require "luascript/script/game/gamemodel/activity/acOpenyearVo"
        require "luascript/script/game/gamemodel/activity/acOpenyearVoApi"
        require "luascript/script/game/scene/gamedialog/activityAndNote/acOpenyearDialog"
        require "luascript/script/game/scene/gamedialog/activityAndNote/acOpenyearTab1"
        require "luascript/script/game/scene/gamedialog/activityAndNote/acOpenyearTab2"
        require "luascript/script/game/scene/gamedialog/activityAndNote/acOpenyearTab3"
    elseif type =="chunjiepansheng" then -- 春节攀升计划
        require "luascript/script/game/gamemodel/activity/acChunjiepanshengVo"
        require "luascript/script/game/gamemodel/activity/acChunjiepanshengVoApi"
        require "luascript/script/game/scene/gamedialog/activityAndNote/acChunjiepanshengDialog_v2"
        require "luascript/script/game/scene/gamedialog/activityAndNote/acChunjiepanshengDialog"
        require "luascript/script/game/scene/gamedialog/activityAndNote/acChunjiepanshengTab1"
        require "luascript/script/game/scene/gamedialog/activityAndNote/acChunjiepanshengTab2"
        require "luascript/script/game/scene/gamedialog/activityAndNote/acChunjiepanshengTask"
        require "luascript/script/game/scene/gamedialog/activityAndNote/acChunjiepanshengSmallDialog"
    elseif type == "newyeareva" then --夕兽降临（除夕之夜）
        require "luascript/script/game/gamemodel/activity/acNewYearsEveVo"
        require "luascript/script/game/gamemodel/activity/acNewYearsEveVoApi"
        require "luascript/script/game/scene/gamedialog/activityAndNote/acNewYearsEveDialog"
        require "luascript/script/game/scene/gamedialog/activityAndNote/acNewYearsEveDialogTab3"
        require "luascript/script/game/scene/gamedialog/activityAndNote/acNewYearsEveDialogTab2"
        require "luascript/script/game/scene/gamedialog/activityAndNote/acNewYearsEveDialogTab1"
        require "luascript/script/game/scene/gamedialog/activityAndNote/acNewYearsEveSmallDialog"
    elseif type == "leijixiaofei" then --累计消费
        require "luascript/script/game/gamemodel/activity/acLeijixiaofeiVo"
        require "luascript/script/game/gamemodel/activity/acLeijixiaofeiVoApi"
        require "luascript/script/game/scene/gamedialog/activityAndNote/acLeijixiaofeiDialog"
        require "luascript/script/game/scene/gamedialog/activityAndNote/acLeijixiaofeiTab1"
        require "luascript/script/game/scene/gamedialog/activityAndNote/acLeijixiaofeiTab2"
        require "luascript/script/game/scene/gamedialog/activityAndNote/acLeijixiaofeiSmallDialog"
    elseif type=="qxtw" then
        -- require "luascript/script/game/gamemodel/superEquip/superEquipVoApi"
        -- require "luascript/script/game/newguid/superEquipGuideMgr"
        require "luascript/script/game/gamemodel/superEquip/superEquipVo"
        require "luascript/script/config/gameconfig/superEquipListCfg"
        require "luascript/script/config/gameconfig/superEquipCfg"

        require "luascript/script/game/gamemodel/activity/acQxtwVo"
        require "luascript/script/game/gamemodel/activity/acQxtwVoApi"
        require "luascript/script/game/scene/gamedialog/activityAndNote/acQxtwDialog"
        require "luascript/script/game/scene/gamedialog/activityAndNote/acQxtwTab1"
        require "luascript/script/game/scene/gamedialog/activityAndNote/acQxtwTab2"
    elseif type =="rechargeredbag" then 
        require "luascript/script/game/scene/gamedialog/activityAndNote/acChongZhiSongHBDialog"
        require "luascript/script/game/gamemodel/activity/acChongZhiSongHBVo"
        require "luascript/script/game/gamemodel/activity/acChongZhiSongHBVoApi"
    elseif type=="limitdiscount" then--配件箱限时限购折扣
        require "luascript/script/game/gamemodel/activity/acLimitDiscountVo"
        require "luascript/script/game/gamemodel/activity/acLimitDiscountVoApi"
        require "luascript/script/game/scene/gamedialog/activityAndNote/acLimitDiscountDialog"
    elseif type=="kxz" then--配件箱限时限购折扣
        require "luascript/script/game/gamemodel/crazytank/crazytankVo"
        require "luascript/script/game/gamemodel/crazytank/crazytankVoApi"
        require "luascript/script/game/scene/scene/crazytankScene"
    elseif type=="lhljBox" then
        require "luascript/script/game/gamemodel/crazytank/crazytankVoApi"
        require "luascript/script/game/gamemodel/acLhljBox/acLhljBoxVo"
        require "luascript/script/game/gamemodel/acLhljBox/acLhljBoxVoApi"
        require "luascript/script/game/scene/gamedialog/acLhljBox/acLhljBoxMainDialog"
    elseif type=="bzld" then
        require "luascript/script/game/gamemodel/activity/acBzldVo"
        require "luascript/script/game/gamemodel/activity/acBzldVoApi"
        require "luascript/script/game/scene/gamedialog/activityAndNote/bzld/acBzldDialog"
        
	else
        local vo,voApi,requireTb=self:getAcData(type)
        for k,v in pairs(requireTb) do
            if k>2 then
                require ("luascript/script/game/scene/gamedialog/activityAndNote/"..requireTb[k])
            else
                require ("luascript/script/game/gamemodel/activity/"..requireTb[k])
            end
        end
        return activityVo
	end
end

function activityVoApi:getVoByType(type)
	if type == "discount" then
        return acDiscountVo
	elseif type == "moscowGambling" then
        return acMoscowGamblingVo
    elseif type == "moscowGamblingGai" then
        return acMoscowGamblingGaiVo
    elseif type == "firstRecharge" then
        return acFirstRechargeVo
    elseif type == "fbReward" then
        return acFbRewardVo
    elseif type == "dayRechargeForEquip" then
        return acDayRechargeForEquipVo
    elseif type == "fightRank" then
        return acFightRankVo
    elseif type == "baseLeveling" then
        return acBaseLevelingVo
    elseif type == "wheelFortune" then
        return acRouletteVo
    elseif type == "allianceLevel" then
		return acAllianceLevelVo
	elseif type == "allianceFight" then
		return acAllianceFightVo
    elseif type == "personalHonor" then
        return acPersonalHonorVo
    elseif type == "personalCheckPoint" then
        return acPersonalCheckPointVo
    elseif type == "allianceHonor" then
    	return acAllianceHonorVo
    elseif type == "crystalHarvest" then
        return acCrystalYieldVo
    elseif type == "equipSearch" then
    	return acEquipSearchVo
    elseif type == "rechargeRebate" then
    	return acRechargeRebateVo
     elseif type == "customRechargeRebate" then
    	return acCustomRechargeRebateVo
    elseif type == "monsterComeback" then
    	return acMonsterComebackVo
    elseif type == "growingPlan" then
    	return acGrowingPlanVo
    elseif type == "harvestDay" then
    	return acHarvestDayVo
    elseif type == "oldUserReturn" then
        return acReturnVo
    elseif type == "accessoryEvolution" then
        return acAccessoryUpgradeVo
    elseif type == "accessoryFight" then
        return acAccessoryFightVo
    elseif type == "allianceDonate" then
        return acAllianceDonateVo
    elseif type == "equipSearchII" then
    	return acEquipSearchIIVo
    elseif type == "rechargeDouble" then
        return acRechargeDoubleVo
    elseif type == "rechargeFight" then
        return acRechargeFightVo
    elseif type == "vipRight" then
        return acVipRightVo        
    elseif type == "heartOfIron" then
        return acHeartOfIronVo   
    elseif type == "userFund" then
        return acUserFundVo
    elseif type == "tendayslogin" then
        return acTenDaysLoginVo
    elseif type == "vipAction" then
        return acVipActionVo
    elseif type == "investPlan" then
        return acInvestPlanVo
    elseif type == "hardGetRich" then
        return acHardGetRichVo
    elseif type == "wheelFortune4" then
        return acRoulette4Vo
    elseif type == "openGift" then
        return acOpenGiftVo
    elseif type == "wheelFortune2" then
        return acRoulette2Vo
    elseif type == "wheelFortune3" then
        return acRoulette3Vo
    elseif type == "stormrocket" then
        return acStormRocketVo
    elseif type == "grabRed" then
        return acGrabRedVo
    elseif type == "armsRace" then
        return acArmsRaceVo
    elseif type == "slotMachine" then
        return acSlotMachineVo
    elseif type == "slotMachine2" then
        return acSlotMachine2Vo
    elseif type == "slotMachineCommon" then
        return acSlotMachineCommonVo
    elseif type == "customLottery" then
        return acCustomLotteryVo
    elseif type == "shareHappiness" then
        return acShareHappinessVo
    elseif type == "holdGround" then
        return acHoldGroundVo
    elseif type == "fundsRecruit" then
        return acFundsRecruitVo
    elseif type == "continueRecharge" then
        return acContinueRechargeVo
    elseif type == "rewardingBack" then
        return acRewardingBackVo
    elseif type == "miBao" then
        return acMiBaoVo
    elseif type == "leveling" then
        return acLevelingVo
    elseif type == "leveling2" then
        return acLeveling2Vo
    elseif type == "holdGround1" then
        return acHoldGround1Vo
    elseif type == "autumnCarnival" then
        return acAutumnCarnivalVo
    elseif type == "calls" then
        return acCallsVo
    elseif type == "newTech" then
        return acNewTechVo
    elseif type == "luckUp" then
        return acLuckUpVo
    elseif type == "republicHui" then
        return acRepublicHuiVo
    elseif type == "nationalCampaign" then
        return acNationalCampaignVo
    elseif type == "ghostWars" then
        return acGhostWarsVo
    elseif type == "doorGhost" then
        return acDoorGhostVo
    elseif type == "refitPlanT99" then
        return acRefitPlanVo
    elseif type == "qunfenglaixi" then
        return acQunfenglaixiVo
    elseif type == "preparingPeak" then
        return acPreparingPeakVo
    elseif type == "singles" then
        return acSinglesVo
    elseif type == "jidongbudui" then
        return acJidongbuduiVo
    -- elseif type == "baifudali" then
    --     return acBaifudaliVo
    elseif type == "feixutansuo" then
        return acFeixutansuoVo
    elseif type == "kuangnuzhishi" then
        return acKuangnuzhishiVo
    elseif type == "zhenqinghuikui" then
        return acRoulette5Vo
    elseif type == "shengdanbaozang" then
        return acShengdanbaozangVo
    elseif type == "shengdankuanghuan" then
        return acShengdankuanghuanVo
    elseif type == "yuandanxianli" then
        return acYuandanxianliVo
    elseif type == "onlineReward" then
        return acOnlineRewardVo
    elseif type == "tankjianianhua" then
        return acTankjianianhuaVo
    elseif type == "shuijinghuikui" then
        return acShuijinghuikuiVo
    elseif type == "xinchunhongbao" then
        return acXinchunhongbaoVo
    elseif type == "junzipaisong" then
        return acJunzipaisongVo
    elseif type == "chongzhiyouli" then
        return acChongZhiYouLiVo
    elseif type == "junshijiangtan" then
        return acJunshijiangtanVo
    elseif type =="songjiangling" then
        return acSendGeneralVo
    elseif type == "huoxianmingjianggai" then
        return acMingjiangVo
    elseif type =="xingyunzhuanpan" then
        return acMayDayVo
    elseif type =="taibumperweek" then
        return acTitaniumOfharvestVo
    elseif type == "battleRoad" then
        return acBattleRoadVo
    elseif type == "qixi" then
        return acQiXiVo
	elseif type =="yuedujiangling" then
        return acYueduHeroVo
    elseif type =="kafkagift" then
        return acKafkaGiftVo
    elseif type =="speedupdisc" then
        return acSpeedUpDiscVo
    elseif type=="monthlysign" then
        return acMonthlysignVo
    elseif type =="wanshengjiedazuozhan" then
        return acWanshengjiedazuozhanVo
    elseif type =="zhanshuyantao" then
        return acTacticalDiscussVo
    elseif type == "yongwangzhiqian" then
        return acMoveForwardVo
    elseif type == "searchEasterEgg" then
        return acSearchEasterEggVo
    elseif type == "eastergift" then
        return acEasterGiftVo
    elseif type == "hundredactive" then
        return acHundredactiveVo
    elseif type =="rechargeFeedback" then
        return acRechargeFeedbackVo
    elseif type=="yunshiyelian" then
        return acYunShiYeLianVo
    elseif type=="pjjnh" then
        return acPjjnhVo
    elseif type=="rechargebag" then
        return acRechargeBagVo
    elseif type=="benfuqianxian" then
        return acBenfuqianxianVo
    elseif type =="twohero" then
        return acHeroGiftVo
    elseif type=="diancitanke" then
        return acDiancitankeVo
    elseif type=="olympic" then
        return acOlympicVo
    elseif type=="superEquipEvent" then
        return acSuperEquipEventVo
    elseif type=="mingjiangpeiyang" then
        return acMingjiangpeiyangVo
    elseif type=="midautumn" then
        return acMidAutumnVo
    elseif type=="superEquipOff" then
        return acSuperEquipOffVo   
    elseif type=="nationalDay" then
        return acNationalDayVo
    elseif type=="anniversary" then
        return acAnniversaryVo 
    elseif type =="halloween" then
        return acSweetTroubleVo
    elseif type =="double11" then
        return acDouble11Vo
    elseif type =="christmasfight" then
        return acChristmasFightVo
    elseif type=="limitsequip" then
        return acSuperEquipLimitVo
    elseif type =="shengdanqianxi" then
        return acChrisEveVo
    elseif type=="openyear2024" then
        return acOpenyearVo
    elseif type =="chunjiepansheng" then
        return acChunjiepanshengVo
    elseif type == "newyeareva" then
        return acNewYearsEveVo
    elseif type == "leijixiaofei" then
        return acLeijixiaofeiVo
    elseif type == "qxtw" then
        return acQxtwVo
    elseif type=="rechargeredbag" then
        return acChongZhiSongHBVo
    elseif type=="limitdiscount" then
        return acLimitDiscountVo
	else
        local vo,voApi,requireTb=self:getAcData(type)
        return vo
	end
end

function activityVoApi:getAcData(type)
    return activityVoApi2:getAcData(type)
end

function activityVoApi:checkIfHideForVersion(type)
    if G_getBHVersion() == 2 then
        local hideTable1 = {"moscowGamblingGai","equipSearch","equipSearchII","vipRight","wheelFortune2","wheelFortune3","stormrocket","slotMachine","slotMachine2","slotMachineCommon"}
        local hideTable2 = {"customLottery","miBao","autumnCarnival","luckUp","republicHui","doorGhost","singles","jidongbudui","shengdanbaozang","tankjianianhua"}
        local hideTable3 = {"xuyuanlu","huoxianmingjiang","junzipaisong","junshijiangtan","kafkagift","wanshengjiedazuozhan","xingyunzhuanpan","zhanshuyantao"}
        local hideTable4 = {"battleRoad","midautumn","nationalDay","pjjnh","twohero","mingjiangpeiyang","feixutansuo","diancitanke","olympic","benfuqianxian"}
        for k1,v1 in pairs(hideTable1) do
            if type==v1 then
                return true
            end
        end

        for k2,v2 in pairs(hideTable2) do
            if type==v2 then
                return true
            end
        end

        for k3,v3 in pairs(hideTable3) do
            if type==v3 then
                return true
            end
        end

        for k4,v4 in pairs(hideTable4) do
            if type==v4 then
                return true
            end
        end

        return false
    end
    return false
end

function activityVoApi:getVoApiByType(type)
	if type == "discount" then
        return acDiscountVoApi
	elseif type == "moscowGambling" then
        return acMoscowGamblingVoApi
    elseif type == "moscowGamblingGai" then
        return acMoscowGamblingGaiVoApi
    elseif type == "firstRecharge" then
        return acFirstRechargeVoApi
    elseif type == "fbReward" then
        return acFbRewardVoApi
    elseif type == "dayRechargeForEquip" then
        return acDayRechargeForEquipVoApi
    elseif type == "fightRank" then
        return acFightRankVoApi
    elseif type == "baseLeveling" then
        return acBaseLevelingVoApi
    elseif type == "wheelFortune" then
        return acRouletteVoApi
    elseif type == "allianceLevel" then
		return acAllianceLevelVoApi
	elseif type == "allianceFight" then
		return acAllianceFightVoApi
    elseif type == "personalHonor" then
        return acPersonalHonorVoApi
    elseif type == "personalCheckPoint" then
        return acPersonalCheckPointVoApi
    elseif type == "allianceHonor" then
    	return acAllianceHonorVoApi
    elseif type == "crystalHarvest" then
    	return acCrystalYieldVoApi
    elseif type == "equipSearch" then
    	return acEquipSearchVoApi
    elseif type == "rechargeRebate" then
    	return acRechargeRebateVoApi
    elseif type == "customRechargeRebate" then
    	return acCustomRechargeRebateVoApi
    elseif type == "monsterComeback" then
    	return acMonsterComebackVoApi
    elseif type == "growingPlan" then
    	return acGrowingPlanVoApi
    elseif type == "harvestDay" then
    	return acHarvestDayVoApi
    elseif type == "oldUserReturn" then
        return acReturnVoApi
    elseif type == "accessoryEvolution" then
        return acAccessoryUpgradeVoApi
    elseif type == "accessoryFight" then
        return acAccessoryFightVoApi
    elseif type == "allianceDonate" then
        return acAllianceDonateVoApi
    elseif type == "equipSearchII" then
    	return acEquipSearchIIVoApi
    elseif type == "rechargeDouble" then
        return acRechargeDoubleVoApi
    elseif type == "rechargeFight" then
        return acRechargeFightVoApi
    elseif type == "vipRight" then
        return acVipRightVoApi
    elseif type == "heartOfIron" then
        return acHeartOfIronVoApi
    elseif type == "userFund" then
        return acUserFundVoApi
    elseif type == "tendayslogin" then
        return acTenDaysLoginVoApi
    elseif type == "vipAction" then
        return acVipActionVoApi
    elseif type == "investPlan" then
        return acInvestPlanVoApi
    elseif type == "hardGetRich" then
        return acHardGetRichVoApi
    elseif type == "wheelFortune4" then
        return acRoulette4VoApi
    elseif type == "openGift" then
        return acOpenGiftVoApi
    elseif type == "wheelFortune2" then
        return acRoulette2VoApi
    elseif type == "wheelFortune3" then
        return acRoulette3VoApi
    elseif type == "stormrocket" then
        return acStormRocketVoApi
    elseif type == "grabRed" then
        return acGrabRedVoApi
    elseif type == "armsRace" then
        return acArmsRaceVoApi
    elseif type == "slotMachine" then
        return acSlotMachineVoApi
    elseif type == "slotMachine2" then
        return acSlotMachine2VoApi
    elseif type == "slotMachineCommon" then
        return acSlotMachineCommonVoApi
    elseif type == "customLottery" then
        return acCustomLotteryVoApi
    elseif type == "shareHappiness" then
        return acShareHappinessVoApi
    elseif type == "holdGround" then
        return acHoldGroundVoApi
    elseif type == "fundsRecruit" then
        return acFundsRecruitVoApi
    elseif type == "continueRecharge" then
        return acContinueRechargeVoApi
    elseif type == "rewardingBack" then
        return acRewardingBackVoApi
    elseif type == "miBao" then
        return acMiBaoVoApi
    elseif type == "leveling" then
        return acLevelingVoApi
    elseif type == "leveling2" then
        return acLeveling2VoApi
    elseif type == "holdGround1" then
        return acHoldGround1VoApi
    elseif type == "autumnCarnival" then
        return acAutumnCarnivalVoApi
    elseif type == "calls" then
        return acCallsVoApi
    elseif type == "newTech" then
        return acNewTechVoApi
    elseif type == "luckUp" then
        return acLuckUpVoApi
    elseif type == "republicHui" then
        return acRepublicHuiVoApi
    elseif type == "nationalCampaign" then
        return acNationalCampaignVoApi
    elseif type == "ghostWars" then
        return acGhostWarsVoApi
    elseif type == "doorGhost" then
        return acDoorGhostVoApi
    elseif type == "refitPlanT99" then
        return acRefitPlanVoApi
    elseif type == "qunfenglaixi" then
        return acQunfenglaixiVoApi
    elseif type == "preparingPeak" then
        return acPreparingPeakVoApi
    elseif type == "singles" then
        return acSinglesVoApi
    elseif type == "jidongbudui" then
        return acJidongbuduiVoApi
    -- elseif type == "baifudali" then
    --     return acBaifudaliVoApi
    elseif type == "feixutansuo" then
        return acFeixutansuoVoApi
    elseif type == "kuangnuzhishi" then
        return acKuangnuzhishiVoApi
    elseif type == "zhenqinghuikui" then
        return acRoulette5VoApi
    elseif type == "shengdanbaozang" then
        return acShengdanbaozangVoApi
    elseif type == "shengdankuanghuan" then
        return acShengdankuanghuanVoApi
    elseif type == "yuandanxianli" then
        return acYuandanxianliVoApi
    elseif type == "onlineReward" then
        return acOnlineRewardVoApi
    elseif type == "tankjianianhua" then
        return acTankjianianhuaVoApi
    elseif type == "shuijinghuikui" then
        return acShuijinghuikuiVoApi
    elseif type == "xinchunhongbao" then
        return acXinchunhongbaoVoApi
    elseif type == "junzipaisong" then
        return acJunzipaisongVoApi
    elseif type == "chongzhiyouli" then
        return acChongZhiYouLiVoApi
    elseif type == "junshijiangtan" then
        return acJunshijiangtanVoApi
    elseif type == "songjiangling" then
        return acSendGeneralVoApi
    elseif type == "huoxianmingjianggai" then
        return acMingjiangVoApi
    elseif type =="xingyunzhuanpan" then
        return acMayDayVoApi
    elseif type =="taibumperweek" then
        return acTitaniumOfharvestVoApi
    elseif type == "battleRoad" then
        return acBattleRoadVoApi
    elseif type == "qixi" then
        return acQiXiVoApi
	elseif type =="yuedujiangling" then
        return acYueduHeroVoApi
    elseif type =="kafkagift" then
        return acKafkaGiftVoApi
    elseif type =="speedupdisc" then
        return acSpeedUpDiscVoApi
    elseif type=="monthlysign" then
        return acMonthlysignVoApi
    elseif type =="wanshengjiedazuozhan" then
        return acWanshengjiedazuozhanVoApi
    elseif type =="zhanshuyantao" then
        return acTacticalDiscussVoApi
    elseif type == "yongwangzhiqian" then
        return acMoveForwardVoApi
    elseif type == "searchEasterEgg" then
        return acSearchEasterEggVoApi
    elseif type == "eastergift" then
        return acEasterGiftVoApi
    elseif type == "hundredactive" then
        return acHundredactiveVoApi
    elseif type =="rechargeFeedback" then
        return acRechargeFeedbackVoApi
    elseif type =="yunshiyelian" then
        return acYunShiYeLianVoApi
    elseif type =="pjjnh" then
        return acPjjnhVoApi
    elseif type=="rechargebag" then
        return acRechargeBagVoApi
    elseif type=="benfuqianxian" then
        return acBenfuqianxianVoApi
    elseif type=="olympic" then
        return acOlympicVoApi
    elseif type =="twohero" then
        return acHeroGiftVoApi
    elseif type=="diancitanke" then
        return acDiancitankeVoApi
    elseif type=="superEquipEvent" then
        return acSuperEquipEventVoApi
    elseif type=="mingjiangpeiyang" then
        return acMingjiangpeiyangVoApi
    elseif type=="midautumn" then
        return acMidAutumnVoApi
    elseif type=="superEquipOff" then
        return acSuperEquipOffVoApi   
    elseif type=="nationalDay" then
        return acNationalDayVoApi
    elseif type=="anniversary" then
        return acAnniversaryVoApi 
    elseif type =="christmasfight" then
        return acChristmasFightVoApi   
    elseif type =="halloween" then
        return acSweetTroubleVoApi
    elseif type =="double11" then
        return acDouble11VoApi
    elseif type=="limitsequip" then
        return acSuperEquipLimitVoApi
    elseif type =="shengdanqianxi" then
        return acChrisEveVoApi
    elseif type=="openyear2024" then
        return acOpenyearVoApi
    elseif type =="chunjiepansheng" then
        return acChunjiepanshengVoApi
    elseif type == "newyeareva" then
        return acNewYearsEveVoApi
    elseif type == "leijixiaofei" then
        return acLeijixiaofeiVoApi
    elseif type=="qxtw" then
        return acQxtwVoApi
    elseif type=="rechargeredbag" then
        return acChongZhiSongHBVoApi
    elseif type=="limitdiscount" then
        return acLimitDiscountVoApi
	 else
		local vo,voApi,requireTb=self:getAcData(type)
        return voApi
	end
end

function activityVoApi:clear()
	local needClearVoApi = {}
	if self.allActivity then
		for k,v in pairs(self.allActivity) do
			local voApi = self:getVoApiByType(self:getRealType(v.type))
			if voApi ~= nil and voApi.clearAll ~= nil then
    		     voApi:clearAll()
    	    end
			self.allActivity[k]=nil
		end
	end
	self.allActivity={}
	self.init = false
    self.newNum = 0

    self.callbackNum=0
end

-- 获取真实的活动类型，smda_1是活动名，smda才是活动类型
function activityVoApi:getRealType(key)
    if string.sub(key,1,4) == "smda" then
        return "smda"
    end
    return key
end

function activityVoApi:initAcVo(k,v,key,flag)
    local isHide = false
    if G_getBHVersion() == 2 then
        isHide = self:checkIfHideForVersion(k)
    end
    if isHide == false and k ~= "nhsc" then
        local vo = self:getActivityVo(k)
        if vo == nil then
            self:requireByType(self:getRealType(k))
            vo = self:getVoByType(self:getRealType(k)):new()
            vo:init(k)
            table.insert(self.allActivity, vo)
        end
        vo:updateData(v)
        if key ~= nil then
            vo[key] = true
        end
        if flag == true then
            self:updateShowState(vo)
        end
    end
end

function activityVoApi:formatData(data)
	if data ~= nil and data[1] then
		for k,v in pairs(data[1]) do
            self:initAcVo(k,v)
        end
	end
	self:sortById()
end

function activityVoApi:formatDetailData(data)
	for k,v in pairs(data) do
        self:initAcVo(k,v,"hasData",true)
	end
	self:sortById()
	self:initUserDefault()

	self.newNum = self:newAcNum()
	print("初始化新活动个数：",self.newNum)
end

function activityVoApi:formatActivityListData(data)
	for k, v in pairs(data) do
        self:initAcVo(k,v,"initCfg",true)
	end
	self:sortById()
	self.init = true
	self:updateUserDefault()
	self.newNum = self:newAcNum()
	print("初始化列表时更新新活动个数：",self.newNum)
end

function activityVoApi:sortById()
	local function sortAsc(a, b)
		if tonumber(a.sortId) ~= tonumber(b.sortId) then
		    return tonumber(a.sortId) < tonumber(b.sortId)
		end
		return a.st < b.st
	end
	table.sort(self.allActivity,sortAsc)
end

-- 活动数据发生改变，更新活动数据
function activityVoApi:updateVoByType(data)
	for k, v in pairs(data) do
	    local vo = self:getActivityVo(k)
	    if vo == nil then
			vo = activityVoApi:getVoByType(k):new(k)
		end
	    vo:updateData(v)
	    self:updateShowState(vo)
        vo.stateChanged = true
        if k == "tzjw" and mainUI and mainUI.showTzjwAcBtn then
            mainUI:showTzjwAcBtn()
        elseif k == "ylbd" then -- 银龙部队自己的怪被击杀后数据刷新
            vo:updateData({ylbd=v})
            if v.ms and v.ms[4] and next(v.ms[4]) and v.ms[6] and v.ms[6] <= 0 then
                local baseVo = worldBaseVoApi:getBaseVo(v.ms[4][1], v.ms[4][2])
                if baseVo and baseVo.type == G_landType_acYlbd then
                    worldBaseVoApi:setMonsterIsKill(baseVo.x, baseVo.y)
                    if worldScene.clayer ~= nil then
                        worldScene:worldBaseTick()
                    end
                end
                -- eventDispatcher:dispatchEvent("worldScene.mineChange",{{x=v.ms[4][1], y=v.ms[4][2]}})
            end
            eventDispatcher:dispatchEvent("acYlbd.monsterDie")
        end
	end
end

function activityVoApi:shareHappinessAddGiftList(data)
    local shareHappinessVo = self:getActivityVo("shareHappiness")
    if shareHappinessVo ~=nil and self:isStart(shareHappinessVo) == true then
       acShareHappinessVoApi:addGift(data)
    end
end

function activityVoApi:afterPushCallsData(data)
    local callVo = self:getActivityVo("calls")
    if callVo ~=nil and self:isStart(callVo) == true then
       acCallsVoApi:afterPushStatus(data,true)
    end
end

-- 获得所有正在进行中的活动
function activityVoApi:getAllActivity(needInitCfg)
	local all = {}
    local heroOpenLv=base.heroOpenLv or 20
    local heroEquipOpenLv=base.heroEquipOpenLv or 30
    local acWithLevelLimit={xyggq = 1,ksdb = 1,ccmz = 1,jwdj = 1,qdjm = 1,bzld = 1,qxzz = 1,mmmy = 1,dlsjl = 1,qbqq = 1,cwzs = 1,cskf=1,yzrq=1,jldh=1,ddp = 1,jyxz=1,xssh=1,jhsz=1,dxwj=1, yxzhq=1,xyc=1,zjql=1,stxd=1,fknd=1,fmhd=1,tzjh=1,rqxt=1,jjzb=1,gdxy=1,slht=1}
	for k, v in pairs(self.allActivity) do
		if v and self:isStart(v) == true and v.over == false and v.hasData==true and (((needInitCfg==nil or needInitCfg==true) and v.initCfg==true) or needInitCfg==false) then
            if v.type =="growingPlan" then
                local growingPlanCfg = playerCfg.growingPlan
                if playerVoApi:getGrowingPlanRewarded()<growingPlanCfg.playerLevelAndRewards[SizeOfTable(growingPlanCfg.playerLevelAndRewards)]["lv"] then

                        table.insert(all, v)
                end
            elseif zdyhdzVoApi:checkAcInList(v.type) == true then -- 活动组里面的那些活动
            elseif (v.type=="pjlx" and v.version == 8) or (v.type=="hllx" and v.version == 3) or (v.type=="hhjj" and v.cfgVersion == 8) then
            elseif v.type=="lhljBox" or (v.type=="hhjj" and v.cfgVersion == 7) or v.type=="gjwf" then
            elseif v.type=="wyhd" or v.type=="wyjz" or v.type=='activeShop' or v.type=='activeTask' or v.type=='hygd' or v.type=="lhljBzdl" then -- 各种活动组
            elseif v.type=="xsdh" or (v.type=="pfzm" and v.version ~= 5 and v.version ~= 6 and v.version ~= 94 and v.version ~= 95 and v.version ~= 19 and v.version ~= 20 and v.version ~= 21 and v.version ~= 22) then -- 火线补给里限时兑换不在活动列表显示
            elseif(v.type=="twohero" or v.type=="mingjiangpeiyang" or v.type=="epichero")then
                if playerVoApi:getPlayerLevel()>=heroOpenLv then
                    table.insert(all,v)
                end
            elseif(v.type=="superEquipEvent" or v.type=="qxtw")then
                if playerVoApi:getPlayerLevel()>=superEquipCfg.equipOpenLevel then
                    table.insert(all,v)
                end
            elseif(v.type=="limitsequip")then
                if playerVoApi:getPlayerLevel()>=superEquipCfg.equipOpenLevel then
                    table.insert(all,v)
                end
            elseif(v.type=="superEquipOff")then
                if playerVoApi:getPlayerLevel()>=superEquipCfg.equipOpenLevel then
                    table.insert(all,v)
                end
            elseif(v.type=="yunshiyelian")then
                if playerVoApi:getPlayerLevel()>=base.alienTechOpenLv then
                    table.insert(all,v)
                end
            elseif(v.type=="nationalDay")then
                local nationalDayVo = activityVoApi:getActivityVo("nationalDay")
                local openL = nationalDayVo.equipOpenLevel or 0
                if nationalDayVo and playerVoApi:getPlayerLevel()>=openL then
                    table.insert(all,v)
                end
            elseif v.openLv and playerVoApi:getPlayerLevel() < v.openLv then
                --未达到等级限制的活动不开放
            elseif v.type=="hwlk" or v.type=="shwj" or v.type=="yxrhl" or v.type=="double12" or v.type=="qhpd" or v.type=="qshy" or v.type=="jzzz"  or v.type =="zsfd" or v.type == "yxrq" or v.type == "pjlx"  or  v.type == "jzgf"  or  v.type == "dbzb" or v.type == "cwzj" or v.type=="lmzj" then
                if playerVoApi:getPlayerLevel() >= v.acCfg.levelLimit then
                    table.insert(all,v)
                end
            elseif(v.type=="armorRestricted")then
                local permitLevel = armorMatrixVoApi:getPermitLevel()
                if playerVoApi:getPlayerLevel()>=permitLevel then
                    table.insert(all,v)
                end
            elseif(v.type=="seikoStoneShop")then
                if base.he==1 and playerVoApi:getPlayerLevel()>=heroEquipOpenLv then
                    table.insert(all,v)
                end
            elseif(v.type=="userreturn")then
                local rewardState = acOldPlayerBackVoApi:getRewardState()
                if rewardState == 1  then--可领奖
                    local version = acOldPlayerBackVoApi:getVersion()
                    if version == 1 or (version == 2 and acOldPlayerBackVoApi:canReward() == true) then
                        local needLv = acOldPlayerBackVoApi:getNeedLvCfg()
                        if needLv > 0 and playerVoApi:getPlayerLevel()>=needLv and v.st > playerVoApi:getRegdate() then
                            local vipLv = acOldPlayerBackVoApi:getNeedVipLvCfg()
                            if playerVoApi:getVipLevel() >= vipLv then
                                table.insert(all,v)
                            end
                        end
                    end
                end
            elseif(v.type=="aliencampsite")then
                if base.alienWeaponSwitch==1 and playerVoApi:getPlayerLevel()>=(alienWeaponCfg.funcOpenLv or 30) then
                    table.insert(all,v)
                end
            elseif(v.type=="recallpay" or v.type=="ljtscz" or v.type=="ljczsjb" or v.type=="wwyf" or v.type=="jnbsd")then
                --召回付费礼包，不在活动里显示
            elseif v.type=="oneshot" or v.type=="worldcupexchange" or v.type=="gerrecall" or v.type=="wcguess" or v.type=="subscribe" then
                --世界杯活动，不在活动里显示
            elseif(v.type=="sctjgift" or v.type=="ryml")then
                --三周年系列活动，不在活动里显示
            elseif v.type=="cpem" or v.type=="sznczfl" or v.type=="firstRecharge" or v.type=="bzdl" or v.type=="hhzf" then
                --德国首充条件礼包,不在活动里显示
            elseif v.type== "firstChargeDouble" then 
                --首充翻倍不再活动列表显示
            elseif v.type=="germancard" then
                if acGermancardVoApi then
                    local isOver,isStop=acGermancardVoApi:isOver()
                    if isOver==false then
                        table.insert(all, v)
                    end
                end
            elseif v.type=="double112018" then
                if acDouble112018VoApi then
                    local isOver=acDouble112018VoApi:isOver()
                    if isOver==false then
                        table.insert(all, v)
                    end
                end
            elseif v.type=="ttjj" then
            elseif v.type=="hqwy" then
                if playerVoApi:getPlayerLevel()>=acHqwyVoApi:getAcVo().acCfg.levelLimit then
                    table.insert(all,v)
                end
            elseif v.type=="planegame" then
                if playerVoApi:getPlayerLevel()>=acPlaneGameVoApi:getAcVo().acCfg.levelLimit then
                    table.insert(all,v)
                end
            elseif v.type=="fgtx" then
                if playerVoApi:getPlayerLevel()>=acFgtxVoApi:getAcVo().acCfg.levelLimit then
                    table.insert(all,v)
                end
            elseif v.type=="flzb" then
                if playerVoApi:getPlayerLevel()>=acFlzbVoApi:getAcVo().acCfg.levelLimit then
                    table.insert(all,v)
                end
            elseif(v.type=="cwdfs")then
                local vo=acCwdfsVoApi:getAcVo()
                if vo and playerVoApi:getPlayerLevel()>=vo.acCfg.levelLimit then
                    table.insert(all,v)
                end
            elseif(v.type=="ainlt") and base.AITroopsSwitch==1 then
                local vo=acAinltVoApi:getAcVo()
                if vo and playerVoApi:getPlayerLevel()>=vo.acCfg.levelLimit then
                    table.insert(all,v)
                end
            elseif v.type=="wlh" then
                local vo=acWlhVoApi:getAcVo()
                if vo and playerVoApi:getPlayerLevel()>=vo.acCfg.levelLimit then
                    table.insert(all,v)
                end
            elseif(v.type=="xpdh")then
                local vo=acXpdhVoApi:getAcVo()
                if vo and playerVoApi:getPlayerLevel()>=vo.acCfg.levelLimit then
                    local voType = acXpdhVoApi:getTypes()
                    if voType == 2 then
                        local alienTechOpenLv=base.alienTechOpenLv or alienTechCfg.openlevel
                        if base.alien==1 and base.richMineOpen==1 and playerVoApi:getPlayerLevel()>=alienTechOpenLv then
                            table.insert(all,v)
                        end
                    else
                        table.insert(all,v)
                    end
                end
            elseif v.type=="yhhz" and playerVoApi:getPlayerLevel()>= badgeCfg.main.unlocklevel then
                table.insert(all,v)
            elseif v.type=="siren" then
                if medalVoApi and medalVoApi:isOpenMedal()==1 then
                    table.insert(all,v)
                end
            elseif v.type=="czsxy" or v.type=="xrzz" or v.type=="jyzdy" then
            elseif v.type=="hglx" or v.type=="tzjw" or v.type=="qghd" or v.type=="hby" or v.type=="kxdllj" or v.type=="fhjtb" or v.type=="fymm" or v.type=="jszlg" or v.type == "zhp" or v.type == "lhdk" or v.type == "kxz" then
            elseif v.type=="wxtm" or v.type=="nqct" or v.type == "jntt" or v.type == "xsnd" or v.type == "zzjx2" then -- 五周年系列活动,不在活动列表里显示（五星同盟、牛气冲天、金牛踏蹄）
	        elseif v.type=="qgjz" and v.appear == 5 then
            elseif v.type=="flzk" and v.version == 4 then
            elseif v.type=="sqhx" and v.version==1 then
            elseif v.type=="tthq" and v.appear~=4 and v.appear~=5 and v.appear~=7 then -- appear=4 感恩节版本，放在活动列表中
            elseif v.type=="hhjs" or v.type=="xygj" or v.type=="lhgf" then
            elseif v.type=="bbw" and (v.acCfg.showType==1 or v.acCfg.showType==nil) then
            elseif v.type=="hhjj" and v.cfgVersion==5 then
            elseif v.type=="rjdj2" and (v.version == 2 or v.version == 3) then
            elseif v.type=="zsbbx" and v.version == 2 then
            elseif v.type=="xrdz" or v.type == "ylbd" then  
            elseif v.type=="allianceDinner" then  --军团盛宴 2023感恩节
            elseif v.type == "srcx" or v.type == "yylm" then -- 2023双11
            elseif v.type=="fqdzz" or v.type=="hhjj" then
            elseif v.type=="qsjc" or v.type=="sjbzl" or v.type=="sjbqd" or v.type=="activeShop2" or v.type=="zqjl" or v.type=="lhdk" then
            elseif G_isShowZeroPay(v.type)==false then
            elseif v.type == "jjjg" or v.type=="zjdmx" then
            elseif v.type == "etjtb" or  v.type == "activeTask" or v.type == "activeShop" then   --2023 夏日活动组
            elseif v.type=="zsbbx" and v.version == 2 then
            elseif v.type=="wnxp" then
                local vo = acWnxpVoApi:getAcVo()
                if vo and vo.acCfg then
                    if vo.acCfg.levelLimit == nil or (vo.acCfg.levelLimit and playerVoApi:getPlayerLevel()>=vo.acCfg.levelLimit) then
                        table.insert(all,v)
                    end
                end
            elseif v.type=="ypgf" then
                local vo = acYpgfVoApi:getAcVo()
                if vo and vo.acCfg then
                    if vo.acCfg.levelLimit == nil or (vo.acCfg.levelLimit and playerVoApi:getPlayerLevel()>=vo.acCfg.levelLimit) then
                        table.insert(all,v)
                    end
                end
            elseif v.type=="sjhx" then
                local vo = acSjhxVoApi:getAcVo()
                if vo and vo.acCfg then
                    if vo.acCfg.levelLimit == nil or (vo.acCfg.levelLimit and playerVoApi:getPlayerLevel()>=vo.acCfg.levelLimit) then
                        table.insert(all,v)
                    end
                end
            elseif v.type=="nyx" then
                local vo = acNyxVoApi:getAcVo()
                if vo and vo.acCfg then
                    if vo.acCfg.levelLimit == nil or (vo.acCfg.levelLimit and playerVoApi:getPlayerLevel()>=vo.acCfg.levelLimit) then
                        table.insert(all,v)
                    end
                end
            elseif v.type=="jtkcd" then
                local vo = acJtkcdVoApi:getAcVo()
                if vo and vo.acCfg then
                    if vo.acCfg.levelLimit == nil or (vo.acCfg.levelLimit and playerVoApi:getPlayerLevel()>=vo.acCfg.levelLimit) and base.serverTime <= vo.st + 86400 * vo.acCfg.TotalWeeks * vo.acCfg.daysPerWeek  then
                        table.insert(all,v)
                    end
                end
            elseif v.type=="nszb" then
                local vo = acNszbVoApi:getAcVo()
                if vo and vo.acCfg then
                    if vo.acCfg.levelLimit == nil or (vo.acCfg.levelLimit and playerVoApi:getPlayerLevel()>=vo.acCfg.levelLimit) then
                        table.insert(all,v)
                    end
                end
            elseif v.type=="mjcs" then
                local vo = acMjcsVoApi:getAcVo()
                if vo and vo.acCfg ~=nil then
                    if vo.acCfg.levelLimit == nil or (vo.acCfg.levelLimit and playerVoApi:getPlayerLevel()>=vo.acCfg.levelLimit) then
                        table.insert(all,v)
                    end
                end
            elseif v.type=="gxhy" then
                local vo = acGxhyVoApi:getAcVo()
                if vo and vo.acCfg ~=nil then
                    if vo.acCfg.openLv == nil or (vo.acCfg.openLv and playerVoApi:getPlayerLevel()>=vo.acCfg.openLv) then
                        table.insert(all,v)
                    end
                end
            elseif v.type=="tzdh" then
                local vo = acTzdhVoApi:getAcVo()
                if vo and vo.acCfg then
                    if vo.acCfg.levelLimit == nil or (vo.acCfg.levelLimit and playerVoApi:getPlayerLevel()>=vo.acCfg.levelLimit) then
                        table.insert(all,v)
                    end
                end
            elseif v.type=="zlhk" then -- 战略回馈等级不够不显示
                local vo = acZlhkVoApi:getAcVo()
                if vo and playerVoApi:getPlayerLevel() >= vo.levelLimit then
                    table.insert(all,v)
                end
            elseif v.type=="hllx" and (v.version==17 or v.version==18) then
            -- 需要卡等级的活动直接在此加or就行,但是前提得在activityVoApi2:getAcData中处理过
            elseif v.type=="zlbs" or v.type=="qdzl" or v.type=="sjgl" or v.type=="xpggl" or v.type=="xpyfs" or v.type=="hwsr" or v.type=="ylc" or v.type=="xwlk"  or v.type=="fgql" or v.type=="cypw" or v.type=="aiyf" or v.type=="wnmh" or v.type=="hgwj" or v.type=="zcrw" or v.type=="tbdzz" or v.type=="pfzm"
                or v.type=="xwtb" or v.type=="znjy" or v.type=="zzjx" or v.type=="wrtg" or v.type=="bsjzzz" or v.type=="lshg" or v.type == "nqct" or v.type == "jntt" 
                or v.type == "xsnd" or v.type == "zzjx2" or v.type == "jscs" or v.type == "jscs2" or v.type == "nsx" or v.type == "bjwz" or v.type == "rcxl1" 
                or v.type == "rcxl2" or v.type == "rjdj" or v.type == "zsbbx" or v.type == "mrdlzx"  or v.type == "fglp" or v.type == "rcxl3" or v.type == "gxzj" 
                or v.type == "yfqh" or v.type == "flzk" or v.type == "zshp" or v.type=="dlft" or v.type == "foolday2022" or v.type == "fhjtb" or v.type=="zlcb" 
                or v.type=="ftlb" or v.type=="fqzz" or v.type == "allianceDinner" or v.type == "lzjs" or v.type == "cszx" or v.type == "pjjl" or v.type == "qmqg" or v.type == "jrhd" 
                or v.type == "nzcx" or v.type == "jlxy" or v.type == "qyhd" or v.type == "sykt" or v.type == "qcbs" or v.type == "xytz" or v.type == "jzpy" or v.type == "jszlg"
                or v.type == "bsky" or v.type == "kjjh" or v.type == "zhp" or v.type == "zzft" or v.type == "rjdj2" or v.type == "sjbzl" or v.type == "qsjc" or v.type == "lhdk" 
                or v.type == "yhzc" or v.type == "jjsjs" or v.type == "hstqd" or v.type == "sjhx2" or v.type == "zbbk" or v.type == "xnlh" or v.type == "elslpd" or v.type == "xplr"
                or v.type == "xygj" or v.type == "tycj" or v.type == "zbjlds" or v.type == "szrh" or v.type == "jtzdy" or v.type == "shcj" or v.type == "hhjj"
                or v.type == "xycg" or v.type == "xzzz" or v.type == "hllx" or v.type == "zjbp" or v.type == "ftyx" or v.type == "ljmx" or v.type == "jsct" or v.type == "jhzz" or v.type == "yjqx" or v.type == "jjry" or v.type == "kxz" or v.type == "lpbx" or v.type == "jyzdy" or v.type == "fshh" or v.type == "fsjnl"
                or acWithLevelLimit[v.type] or v.type == "jjsw" or v.type=="jlby" or v.type=="fdqgz" or v.type=="lbdb" or v.type=="mmpy" or v.type=="cssx" or v.type=="xymm" or v.type=="hpxj" or v.type=="hymz" or v.type=="twld" or v.type=="jtyf" then

                local tmp1,voapi = activityVoApi2:getAcData(v.type)
                local vo = voapi:getAcVo()
                if vo and vo.acCfg then
                    if vo.acCfg.levelLimit == nil or (vo.acCfg.levelLimit and playerVoApi:getPlayerLevel()>=vo.acCfg.levelLimit) then
                        table.insert(all,v)
                    end
                end
            elseif v.type == "jynd" then -- 吉运扭蛋
                local tmp1,voapi = activityVoApi2:getAcData(v.type)
                local vo = voapi:getAcVo()
                if vo and vo.acCfg then
                    if (vo.acCfg.levelLimit == nil or (vo.acCfg.levelLimit and playerVoApi:getPlayerLevel()>=vo.acCfg.levelLimit)) and voapi:checkAllDrawn() == false then
                        table.insert(all,v)
                    end
                end
            elseif v.type=="lldj" or string.sub(v.type,1,4)=="smda" or v.type == "kbhs" or v.type == "bjhh" or v.type == "hdsg" then -- 历练对决
            else
                --如果绑定活动未开启，隐藏绑定活动
                if base.bindActive==0 and v.bd and v.bd==1 then
                elseif v.bd and v.bd==1 and v.bindTime==nil then--如果绑定活动，没有绑定数据，说明活动已经过期
                else
                    table.insert(all, v)
                end
            end
		end
    end
    
    if acJblbVoApi then
        local acTb = acJblbVoApi:getAllAc()
        if acTb then
            for k,v in pairs(acTb) do
                if v and self:isStart(v) == true and acJblbVoApi:checkIsOpened(v.acId) == true then
                    table.insert(all, v)
                end
            end
        end
    end
    local function sortAsc(a, b)
        if string.find(a.type, "jblb") ~= nil and string.find(b.type, "jblb") ~= nil then
            return a.st > b.st
        elseif string.find(a.type, "jblb") ~= nil or string.find(b.type, "jblb") ~= nil then
            return string.find(a.type, "jblb") ~= nil
        end
        if tonumber(a.sortId) ~= tonumber(b.sortId) then
            return tonumber(a.sortId) < tonumber(b.sortId)
        end
        return a.st < b.st
    end
    table.sort(all,sortAsc)
    return all
end

function activityVoApi:hadActivity()
	local num = SizeOfTable(self:getAllActivity(false))
	if num > 0 then
		return true
	end
	return false
end

function activityVoApi:initUserDefault()
	local zoneId=tostring(base.curZoneID)
    local gameUid=tostring(playerVoApi:getUid())
	local settingsKey = "activity@"..gameUid.."@"..zoneId
	local settingsValue = CCUserDefault:sharedUserDefault():getStringForKey(settingsKey)
	local valueT
    if settingsValue ~= nil and settingsValue~= "" then
	    valueT = Split(settingsValue,",")
	end
    local newSettingsValue
	local allActivity = self:getAllActivity()
	local acValue
    local acType
    local acSt
    local acEt
    local acIsRead
    local had = false

	for k,v in pairs(allActivity) do
		if v ~= nil then
			had = false
			if valueT ~= nil and type(valueT)== "table" then
				for k1,v1 in pairs(valueT) do
					if v1 ~= nil then
			            acValue = Split(v1,"@")
			            if acValue ~= nil and type(acValue) == "table" and SizeOfTable(acValue) == 4 then
			                acType = tostring(acValue[1])
			                acSt = tonumber(acValue[2])
			                acEt = tonumber(acValue[3])
			                acIsRead = tonumber(acValue[4])
			                if v.type == acType  and v.st == acSt and v.et == acEt then
			               	    had = true
			               	    if newSettingsValue == nil then
			                       newSettingsValue = v1
			               	    else
			               	       newSettingsValue = newSettingsValue..","..v1
			               	    end
			                end
			            end
					end
				end
			end
			if had == false then
				local value = v.type.."@"..v.st.."@"..v.et.."@"..0
				if newSettingsValue == nil then
                   newSettingsValue = value
           	    else
           	       newSettingsValue = newSettingsValue..","..value
           	    end
			end
		end
	end
	if newSettingsValue ~= nil and newSettingsValue ~= settingsValue then
		CCUserDefault:sharedUserDefault():setStringForKey(settingsKey,newSettingsValue)
	    CCUserDefault:sharedUserDefault():flush()
	end
end

function activityVoApi:updateUserDefault()

	local zoneId=tostring(base.curZoneID)
    local gameUid=tostring(playerVoApi:getUid())
	local settingsKey = "activity@"..gameUid.."@"..zoneId
	local settingsValue = CCUserDefault:sharedUserDefault():getStringForKey(settingsKey)
	-- if settingsValue == "" then
	-- 	do
	-- 	  return
	-- 	end
	-- end

    local newSettingsValue
	local allActivity = self:getAllActivity()
    local had = false

	for k,v in pairs(allActivity) do
		if v ~= nil then
			if string.find(settingsValue, v.type.."@"..v.st.."@"..v.et) ~= nil then
				had = true
			else
				had = false
			end
			if had == false then
				local value = v.type.."@"..v.st.."@"..v.et.."@"..0
				if newSettingsValue == nil then
                   newSettingsValue = settingsValue..","..value
           	    else
           	       newSettingsValue = newSettingsValue..","..value
           	    end
			end
		end
	end
	if newSettingsValue ~= nil then
		CCUserDefault:sharedUserDefault():setStringForKey(settingsKey,newSettingsValue)
	    CCUserDefault:sharedUserDefault():flush()
	end
end

function activityVoApi:updateUserDefaultAfterRead(type)
	local newSettingsValue
	local vo = self:getActivityVo(type)
	if vo ~= nil and self:isStart(vo) == true then
		local zoneId=tostring(base.curZoneID)
	    local gameUid=tostring(playerVoApi:getUid())
		local settingsKey = "activity@"..gameUid.."@"..zoneId
		local settingsValue = CCUserDefault:sharedUserDefault():getStringForKey(settingsKey)
		newSettingsValue = string.gsub(settingsValue,vo.type.."@"..vo.st.."@"..vo.et.."@"..0,vo.type.."@"..vo.st.."@"..vo.et.."@"..1)
        if newSettingsValue ~= nil and newSettingsValue ~= settingsValue then
			CCUserDefault:sharedUserDefault():setStringForKey(settingsKey,newSettingsValue)
	        CCUserDefault:sharedUserDefault():flush()
	        settingsValue = CCUserDefault:sharedUserDefault():getStringForKey(settingsKey)
		end	
	end
	self.newNum = self:newAcNum()
	print("阅读后更新新活动个数：",self.newNum)
end

-- 新活动个数
function activityVoApi:newAcNum()
	local num = 0
	local allActivity = self:getAllActivity(false)
	for k,v in pairs(allActivity) do
		if v ~= nil and self:checkIfIsNew(v.type) == true then
			num = num + 1
		end
	end

	return num
end

-- 是否有新活动
function activityVoApi:hadNewActivity()
	if self.newNum > 0 then
		return true
	end
	return false
end

-- 根据type判断是否是新活动
function activityVoApi:checkIfIsNew(acT)
	local vo = self:getActivityVo(acT)
	if vo ~= nil and self:isStart(vo) == true then
		local zoneId=tostring(base.curZoneID)
	    local gameUid=tostring(playerVoApi:getUid())
		local settingsKey = "activity@"..gameUid.."@"..zoneId
		local settingsValue = CCUserDefault:sharedUserDefault():getStringForKey(settingsKey)
		local valueT
	    if settingsValue ~= nil and settingsValue~= "" then
		    valueT = Split(settingsValue,",")
		end
		if valueT ~= nil and type(valueT)== "table" then
			local acValue
		    local acType
		    local acSt
		    local acEt
		    local acIsRead
			for k,v in pairs(valueT) do
				if v ~= nil then
		           acValue = Split(v,"@")
		           if acValue ~= nil and type(acValue) == "table" and SizeOfTable(acValue) == 4 then
		               acType = tostring(acValue[1])
		               acSt = tonumber(acValue[2])
		               acEt = tonumber(acValue[3])
		               acIsRead = tonumber(acValue[4])
		               if acType == acT and vo.st == acSt and vo.et == acEt then
		               	    if acIsRead == 0 then
		               	    	return true
		               	    else
		               	    	return false
		               	    end 
		               end
		           end
				end
			end
		end
        return true
	end
	return false
end

-- 根据type获得活动vo
function activityVoApi:getActivityVo(type)
    if string.find(type, "jblb") ~= nil then
        if acJblbVoApi then
            return acJblbVoApi:getAcVo(tonumber(string.sub(type, 6)))
        end
    else
        for k,v in pairs(self.allActivity) do
            if v and v.type ~= nil and tostring(v.type)==tostring(type) then
                return v
            end
        end
    end
	return nil
end

-- 执行一些可能改变用户领奖状态的操作后调用刷新当前状态
function activityVoApi:updateShowState(vo)
	if vo == nil then
		do return end
	end
	local voApi = self:getVoApiByType(vo.type)
    if vo.et == nil or vo.et == 0 or vo.et <= base.serverTime then
        do return end
    end
    local canReward
    if vo.type and string.find(vo.type, "jblb") ~= nil then
        canReward = voApi:canReward(vo.acId)
    else
    	canReward = voApi:canReward()
    end
	if canReward ~= vo.canRewardFlag then
	   vo.canRewardFlag = canReward
       vo.stateChanged = true
	end
end
--
function activityVoApi:updateAllShowState()
    for k,v in pairs(self.allActivity) do
		if v then
			self:updateShowState(v)
		end
	end
end

-- main.ui里tick时通过调用该方法来判断是否有可以领取但还未领取的奖励，来显示按钮动画
function activityVoApi:oneCanReward()
	local voTb=self:getAllActivity()
	for k,v in pairs(voTb) do
        self:updateShowState(v)
		if v.canRewardFlag == true then
			return true
		end
	end
	return false
end

function activityVoApi:afterShowState(vo)
    vo.stateChanged = false
end

-- 有一个或多个活动改变了显示状态
function activityVoApi:getOneChangeState()
	local voTb=self:getAllActivity()
	for k,v in pairs(voTb) do
		if v and v.stateChanged == true then
			return true
		end
	end
	return false
end

-- 活动是否正在进行中
function activityVoApi:isStart(vo)
    if vo and tonumber(vo.st) <= tonumber(base.serverTime) and tonumber(base.serverTime) < tonumber(vo.et) then
    	return true
    end
    return false
end

function activityVoApi:getActivityTimeStr(st, et)
  --[[local acSt=os.date("*t",st)
  local acEt = os.date("*t",et)
  --获得time时间table，有year,month,day,hour,min,sec等元素。
  local function format(num)
    if num<10 then
      return "0" .. num
    else
      return num
    end
  end
  local sDay = getlocal("day_time",{format(acSt.month),format(acSt.day),format(acSt.hour),format(acSt.min)})
  local eDay = getlocal("day_time",{format(acEt.month),format(acEt.day),format(acEt.hour),format(acEt.min)})--]]
  local day = getlocal("activity_time",{G_getDataTimeStr(st), G_getDataTimeStr(et)})
  return day
end

function activityVoApi:getActivityRewardTimeStr(et,numSt,numEn)
    local day = getlocal("activity_time",{G_getRewardTime(et,numSt),G_getRewardTime(et,numEn)})
    return day
end

-- 根据条件来更改活动数据（一般没法手动执行，如时间到等）
function activityVoApi:tick()
	for k, v in pairs(self.allActivity) do
        if v ~= nil and v.type and (v.type == "leveling" or v.type == "leveling2") then
            self:getVoApiByType(v.type):tick()
        end

		if v ~= nil and  self:isStart(v) == true and v.needRefresh == true and v.refresh==false and tonumber(base.serverTime) >= tonumber(v.refreshTs)   then
			self:getVoApiByType(v.type):refresh()
		end
        if allianceVoApi:isHasAlliance()==true and v~=nil and self:isStart(v)==true and v.type and v.type=="fundsRecruit" then
            if v.ls==nil or (v.ls~=nil and (G_getWeeTs(base.serverTime)>v.ls["lg"][3])) then
                local function updateCallback(fn,data)
                        local ret,sData=base:checkServerData(data)
                        if ret==true then
                            acFundsRecruitVoApi:updateData(sData.data)
                        end
                    end 
                socketHelper:activeFundsRecruit("updateTime",updateCallback)
            end
        end
        if platCfg.platCfgBMImage[G_curPlatName()]~=nil then
            if v and v.type and v.type=="wheelFortune4" and self:isStart(v) and acRoulette4VoApi then
                -- print("self.callbackNum",self.callbackNum)
                if self.callbackNum<5 then
                    local isInFreeTime=acRoulette4VoApi:isInFreeTime()
                    -- print("isInFreeTime",isInFreeTime)
                    if isInFreeTime==true then
                        local function activeWheelfortuneCallback(fn,data)
                            local ret,sData=base:checkServerData(data)
                            if ret==true then
                                if sData and sData.data and sData.data.wheelFortune4 and sData.data.wheelFortune4.active then
                                    local updateData=sData.data.wheelFortune4.active
                                    acRoulette4VoApi:updateData(updateData)
                                    acRoulette4VoApi:setFlag(1,0)
                                end
                            end
                        end
                        socketHelper:activeWheelfortune4(2,nil,activeWheelfortuneCallback)
                        self.callbackNum=self.callbackNum+1
                    end
                end
            end
        end
        if v and v.type and v.type =="christmasfight" and self:isStart(v) and acChristmasFightVoApi and acChristmasFightVoApi.tick then
            acChristmasFightVoApi:tick()
        end
        if v and v.type and v.type =="zhenqinghuikui" and self:isStart(v) and acRoulette5VoApi then
            local isInFreeTime = acRoulette5VoApi:isInFreeTime()
            if isInFreeTime == true then
                local function activeZhenqinghuikuiRefreshTime( fn,data )
                    local ret,sData = base:checkServerData(data)
                    if ret==true then
                        if sData and sData.data and sData.data.zhenqinghuikui then
                            acRoulette5VoApi:addNum()
                            acRoulette5VoApi:tickFreeTime()
                            acRoulette5VoApi:updateDataShow()
                            acRoulette5VoApi:setFlag(1,0)
                        end
                    end
                end 
                socketHelper:activeZhenqinghuikuiRefreshTime("refresh",activeZhenqinghuikuiRefreshTime)
            end
        end

        if v and v.type and v.type =="yuedujiangling" and self:isStart(v) and acYueduHeroVoApi then
            -- 判断是否跨天
            local istoday = acYueduHeroVoApi:isToday()
            if istoday then
            else
                acYueduHeroVoApi:kuaTianRefresh()
            end

        end
        if v and v.type and v.type =="newyeareva" and self:isStart(v) and acNewYearsEveVoApi and acNewYearsEveVoApi.tick then
            acNewYearsEveVoApi:tick()
        end
    end
end

-- 数据发生改变，手动重新获取活动数据或更改活动ui
function activityVoApi:updateAc(type)
	local vo = self:getActivityVo(type)
	if vo ~= nil and self:isStart(vo) == true then
		local voApi = self:getVoApiByType(type)
		if voApi ~= nil and voApi.update ~= nil then
			voApi:update()
		end
	end
end

-- 下面两个方法是旧版activityVoApi给newyear用的
function activityVoApi:updateIsReward(data)
	if data==nil then
		if self.allActivity and self.allActivity["newyear"] then
			self.allActivity["newyear"].rewardTs=0
		end
	else
		for k,v in pairs(data) do
			if v and self.allActivity and self.allActivity[k] then
				self.allActivity[k].rewardTs=tonumber(v)
			end
		end
	end
end

function activityVoApi:canReward(type)
    local voTb=self:getAllActivity()
	if voTb then
		for k,v in pairs(voTb) do
			if v and k=="newyear" and tostring(v.type)==tostring(type) then
				if v.enable=="Y" and v.st<base.serverTime and base.serverTime<v.et and (v.rewardTs==nil or v.rewardTs==0) then
					return true
				end
			end
		end
	end
	return false
end

-- 玩家充值成功后，更改相关活动
function activityVoApi:updateByRecharge(addMoney,amount)
    --德国首充信息提交
    local firstRechargeVo = self:getActivityVo("firstRecharge")
    if firstRechargeVo ~= nil and self:isStart(firstRechargeVo) == true then
       local buyGem=playerVoApi:getBuygems()
       --如果玩家累积购买的钻石等于首充的金额
       if buyGem==addMoney then
            G_isFirstPay(amount)
       end
    end

	local vo = self:getActivityVo("dayRecharge")
	if vo ~= nil and self:isStart(vo) == true then
		acDayRechargeVoApi:addTodayMoney(addMoney)
    end
    
    local totalRecharge2 = self:getActivityVo("totalRecharge2")
    if totalRecharge2 ~= nil and self:isStart(totalRecharge2) == true then
        acTotalRecharge2VoApi:addTotalMoney(addMoney)
    end

	local vo1 = self:getActivityVo("dayRechargeForEquip")
	if vo1 ~= nil and self:isStart(vo1) == true then
		acDayRechargeForEquipVoApi:addTodayMoney(addMoney)
	end

    local vo3 = self:getActivityVo("rechargeDouble")
    if vo3 ~=nil and vo3.over==false and self:isStart(vo3) == true then
        vo3:onRechargeSuccess(addMoney)
    end

    local vo4 = self:getActivityVo("userFund")
    if vo4 ~=nil and self:isStart(vo4) == true then
        acUserFundVoApi:addMoney(addMoney)
    end

    local vipActionVo = self:getActivityVo("vipAction")
    if vipActionVo ~=nil and self:isStart(vipActionVo) == true then
        acVipActionVoApi:addTodayMoney(addMoney)
    end

    local vo5 = self:getActivityVo("investPlan")
    if vo5 ~=nil and self:isStart(vo5) == true then
        acInvestPlanVoApi:addMoney(addMoney)
    end

    local vo8 = self:getActivityVo("rechargeFight")
    if vo8 ~=nil and vo8.over==false and self:isStart(vo8) == true then
        vo8:onRechargeSuccess(addMoney)
    end

    local vo7 = self:getActivityVo("wheelFortune4")
    if vo7 ~=nil and self:isStart(vo7) == true then
        acRoulette4VoApi:addMoney(addMoney)
    end

    local dahuikuiVo = self:getActivityVo("rechargeFeedback")
    if dahuikuiVo ~=nil and self:isStart(dahuikuiVo) == true then
        acRechargeFeedbackVoApi:addMoney(addMoney)
    end
    
    local kuizengVo = self:getActivityVo("rechargebag")
    if kuizengVo ~=nil and self:isStart(kuizengVo) == true then
        local canDraw = base.serverTime <= acRechargeBagVoApi:getAcVo().acEt-86400
        if canDraw then
            acRechargeBagVoApi:addMoney(addMoney)
        end
    end
    
    local zqhk = self:getActivityVo("zhenqinghuikui")
    
    if zqhk ~=nil and self:isStart(zqhk) == true then
        acRoulette5VoApi:addMoney(addMoney)
    end

    local shareHappinessVo = self:getActivityVo("shareHappiness")
    if shareHappinessVo ~=nil and self:isStart(shareHappinessVo) == true then
       acShareHappinessVoApi:addGiftAfterRecharge(addMoney)
    end
    
    local rewardingbackVo = self:getActivityVo("rewardingBack")
    if rewardingbackVo ~=nil and self:isStart(rewardingbackVo) == true then
       acRewardingBackVoApi:updateRechargeGolds(addMoney)
    end

    local continueRechargeVo = self:getActivityVo("continueRecharge")
    if continueRechargeVo ~= nil and self:isStart(continueRechargeVo) == true then
        acContinueRechargeVoApi:updateAfterRecharge(addMoney)
    end

    local bindcontinueRechargeVo = self:getActivityVo("bindcontinueRecharge")
    if bindcontinueRechargeVo ~= nil and self:isStart(bindcontinueRechargeVo) == true then
        acBind_ContinueRechargeVoApi:updateAfterRecharge(addMoney)
    end

    local callsVo = self:getActivityVo("calls")
    if callsVo ~= nil and self:isStart(callsVo) == true then
        self:updateShowState(callsVo)
        callsVo.stateChanged = true -- 强制更新数据
    end

    local shengdankuanghuanVo = self:getActivityVo("shengdankuanghuan")
    if shengdankuanghuanVo ~= nil and self:isStart(shengdankuanghuanVo) == true then
        acShengdankuanghuanVoApi:updateAddGold(addMoney)
        acShengdankuanghuanVoApi:updateShow()
        shengdankuanghuanVo.stateChanged = true -- 强制更新数据
    end

    local zhenqinghuikuiVo = self:getActivityVo("zhenqinghuikui")
    if ZhenqinghuikuiVo ~= nil and self:isStart(zhenqinghuikuiVo) == true then
        --强制更新数据
        zhenqinghuikuiVo.stateChanged = true --强制更新数据
    end

    local YuanDanXianLiVo = self:getActivityVo("yuandanxianli")
    if YuanDanXianLiVo ~= nil and self:isStart(YuanDanXianLiVo) == true then
        acYuandanxianliVoApi:reFreAllday()
        --强制更新数据
        YuanDanXianLiVo.stateChanged =true --强制更新数据
    end
    
    
    local shuijinghuikuiVo = self:getActivityVo("shuijinghuikui")
    if shuijinghuikuiVo ~= nil and self:isStart(shuijinghuikuiVo) == true then
        acShuijinghuikuiVoApi:updateRecharge(addMoney)
        --强制更新数据
        shuijinghuikuiVo.stateChanged =true --强制更新数据
    end

    local chongzhiyouliVo = self:getActivityVo("chongzhiyouli")
    if chongzhiyouliVo ~=nil and self:isStart(chongzhiyouliVo) == true then
        acChongZhiYouLiVoApi:updateRecharge(addMoney)
        chongzhiyouliVo.stateChanged = true --强制更新数据
    end

    local sendGeneralVo =self:getActivityVo("songjiangling")
    if sendGeneralVo ~=nil and self:isStart(sendGeneralVo) == true then
        acSendGeneralVoApi:reFreAllday()
        sendGeneralVo.stateChanged = true
    end

    local mayDayVo = self:getActivityVo("xingyunzhuanpan")
    if mayDayVo ~=nil and self:isStart(mayDayVo) ==true then
        activityAndNoteDialog:closeAllDialog()
        --acMayDayVoApi:reFreMoneyShow()
        mayDayVo.stateChanged =true
    end

    local acYueduHeroVo = self:getActivityVo("yuedujiangling")
    if acYueduHeroVo ~=nil and self:isStart(acYueduHeroVo) == true then
        acYueduHeroVoApi:addGold(addMoney)
        acYueduHeroVo.stateChanged = true --强制更新数据
    end

    
    local totalRecharge3 = self:getActivityVo("kafkagift")
    if totalRecharge3 ~= nil and self:isStart(totalRecharge3) == true then
        acKafkaGiftVoApi:addTotalMoney(addMoney)
    end
    
    local eastergiftVo = self:getActivityVo("eastergift")
    if eastergiftVo ~= nil and self:isStart(eastergiftVo) == true then
        acEasterGiftVoApi:afterRecharge(addMoney)
    end

    local benfuqianxianVo  = self:getActivityVo("benfuqianxian")
    if benfuqianxianVo ~= nil and self:isStart(benfuqianxianVo) == true then
        acBenfuqianxianVoApi:setLastIntegral(addMoney)
    end

    local anniversaryVo  = self:getActivityVo("anniversary")
    if anniversaryVo ~= nil and self:isStart(anniversaryVo) == true then
        acAnniversaryVoApi:addMoney(addMoney)
        anniversaryVo.stateChanged = true --强制更新数据
    end

    local acHalloweenVo  = self:getActivityVo("halloween")
    if acHalloweenVo ~= nil and self:isStart(acHalloweenVo) == true then
        acSweetTroubleVoApi:updateRecharge(addMoney)
        acHalloweenVo.stateChanged = true
    end
    
    local acOpenyearVo = self:getActivityVo("openyear2024")
    if acOpenyearVo ~=nil and self:isStart(acOpenyearVo) == true then
        acOpenyearVoApi:setV(addMoney)
        acOpenyearVo.stateChanged = true
    end

    local acChunjiepanshegnVo = self:getActivityVo("chunjiepansheng")
    if acChunjiepanshegnVo ~=nil and self:isStart(acChunjiepanshegnVo) == true then
        -- acOpenyearVoApi:setV(addMoney)
        acChunjiepanshegnVo.stateChanged = true
    end

    local acChongZhiSonghbVo = self:getActivityVo("rechargeredbag")
    if acChongZhiSonghbVo ~=nil and self:isStart(acChongZhiSonghbVo) == true then
        acChongZhiSongHBVoApi:setV(addMoney)
        acChongZhiSongHBVo.stateChanged = true
    end

    local acBind_DayRechargeVo = self:getActivityVo("bindDayRecharge")
    if acBind_DayRechargeVo ~= nil and self:isStart(acBind_DayRechargeVo) == true then
        acBind_DayRechargeVoApi:addTodayMoney(addMoney)
    end
    
    local acBind_TotalRechargeVo = self:getActivityVo("bindTotalRecharge")
    if acBind_TotalRechargeVo ~= nil and self:isStart(acBind_TotalRechargeVo) == true then
        acBind_TotalRechargeVoApi:addTotalMoney(addMoney)
    end

    local acSilentHunterVo = self:getActivityVo("silentHunter")
    if acSilentHunterVo ~= nil and self:isStart(acSilentHunterVo) == true then
        acSilentHunterVoApi:addTotalMoney(addMoney)
    end

    local acDragonBFVo = self:getActivityVo("zongzizuozhan")
    if acDragonBFVo ~= nil and self:isStart(acDragonBFVo) == true then
        acDragonBFVoApi:afterRecharge(addMoney)
    end

    local acrewardTaskVo = self:getActivityVo("xuanshangtask")
    if acrewardTaskVo ~= nil and self:isStart(acrewardTaskVo) == true then
        acrewardTaskVo.stateChanged = true
    end

    local lighttowerVo = self:getActivityVo("lighttower")
    if lighttowerVo ~= nil and self:isStart(lighttowerVo) == true then
        lighttowerVo.stateChanged = true
    end

    local acBeerVo = self:getActivityVo("beerfestival")
    if acBeerVo ~= nil and self:isStart(acBeerVo) == true then
        acBeerfestivalVoApi:afterRecharge(addMoney)
    end

    local acAllianceshareVo = self:getActivityVo("allianceshare")
    if acAllianceshareVo ~= nil and self:isStart(acAllianceshareVo) == true then
        local function realSwitchSubTab(fn,data)
            local ret,sData=base:checkServerData(data)
            if ret==true and sData.data.allianceshare then
                acAllianceshareVoApi:updateData(sData.data.allianceshare)
                acAllianceshareVo.stateChanged = true
            end
        end
        socketHelper:allianceshare_clist(realSwitchSubTab)
    end

    local acCpkzVo = self:getActivityVo("cpkz")
    if acCpkzVo ~= nil and self:isStart(acCpkzVo) == true then
        local function realSwitchSubTab(fn,data)
            local ret,sData=base:checkServerData(data)
            if ret==true and sData.data.cpkz then
                acCpkzVo:updateData(sData.data.cpkz)
                acCpkzVo.stateChanged = true
            end
        end
        socketHelper:cpkz_refresh(realSwitchSubTab)
    end

    local acanniversary2Vo = self:getActivityVo("anniversary2")
    if acanniversary2Vo ~= nil and self:isStart(acanniversary2Vo) == true then
        local function realSwitchSubTab(fn,data)
            local ret,sData=base:checkServerData(data)
            if ret==true and sData.data.anniversary2 then
                acAnniversary2VoApi:updata(sData.data.anniversary2)
                acanniversary2Vo.stateChanged = true
            end
        end
        socketHelper:anniversary2_refresh(realSwitchSubTab)
    end

    local wsjkhVo = self:getActivityVo("wsjkh")
    if wsjkhVo ~= nil and self:isStart(wsjkhVo) == true then
        wsjkhVo.totalPayNum=wsjkhVo.totalPayNum+addMoney
        wsjkhVo.stateChanged = true
    end

    local sgshopVo = self:getActivityVo("sgshop")
    if sgshopVo ~= nil and self:isStart(sgshopVo) == true then
        sgshopVo.charge=sgshopVo.charge+addMoney
        sgshopVo.stateChanged = true
    end

    local double112019Vo = self:getActivityVo("double112019")
    if double112019Vo ~= nil and self:isStart(double112019Vo) == true then
        double112019Vo.charge=double112019Vo.charge+addMoney
        double112019Vo.stateChanged = true
    end

    local double112018Vo = self:getActivityVo("double112018")
    if double112018Vo ~= nil and self:isStart(double112018Vo) == true then
        double112018Vo.charge=double112018Vo.charge+addMoney
        double112018Vo.stateChanged = true
    end

    local thanksgivingVo = self:getActivityVo("thanksgiving")
    if thanksgivingVo ~= nil and self:isStart(thanksgivingVo) == true then
        thanksgivingVo.curRechargeNum=thanksgivingVo.curRechargeNum+addMoney
        thanksgivingVo.stateChanged = true
    end

    local dresstreeVo = self:getActivityVo("dresstree")
    if dresstreeVo ~= nil and self:isStart(dresstreeVo) == true then
        dresstreeVo.gem=dresstreeVo.gem+addMoney
        dresstreeVo.single=dresstreeVo.single+1
        dresstreeVo.stateChanged = true
    end

    local luckybagVo = self:getActivityVo("luckybag")
    if luckybagVo ~= nil and self:isStart(luckybagVo) == true then
        local function realSwitchSubTab(fn,data)
            local ret,sData=base:checkServerData(data)
            if ret==true and sData.data and sData.data.luckybag then
                acLuckybagVoApi:updateData(sData.data.luckybag)
                luckybagVo.stateChanged = true         
            end
        end
        socketHelper:luckybag_refresh(realSwitchSubTab)
    end

    local armorshopVo = self:getActivityVo("armorshop")
    if armorshopVo ~= nil and self:isStart(armorshopVo) == true then
        local function realSwitchSubTab(fn,data)
            local ret,sData=base:checkServerData(data)
            if ret==true and sData.data.armorshop then
                acArmorshopVoApi:updateData(sData.data.armorshop) 
                armorshopVo.stateChanged = true
            end
        end
        socketHelper:armorshop_refresh(realSwitchSubTab)
    end

    local redbagbackVo = self:getActivityVo("redbagback")
    if redbagbackVo ~= nil and self:isStart(redbagbackVo) == true then
        redbagbackVo.gem=redbagbackVo.gem+addMoney
        redbagbackVo.stateChanged = true
    end
    local hfdzVo = self:getActivityVo("hfdz")
    if hfdzVo ~= nil and self:isStart(hfdzVo) == true then
        local function realSwitchSubTab(fn,data)
            local ret,sData=base:checkServerData(data)
            if ret==true and sData.data.hfdz then
                acHfdzVoApi:updateData(sData.data.hfdz) 
                hfdzVo.stateChanged = true
            end
        end
        socketHelper:hfdz_refresh(realSwitchSubTab)
    end

    local germancardVo = self:getActivityVo("germancard")
    if germancardVo ~= nil and self:isStart(germancardVo) == true then
        local function realSwitchSubTab(fn,data)
            local ret,sData=base:checkServerData(data)
            if ret==true and sData.data.germancard then
                acGermancardVoApi:updateData(sData.data.germancard)
                germancardVo.stateChanged = true
            end
        end
        socketHelper:germancard_refresh(realSwitchSubTab)
    end

    local recallpayVo = self:getActivityVo("recallpay")
    if recallpayVo and mainUI and mainUI.btnBar3 and mainUI.btnBar3.zhffDialog  and mainUI.btnBar3.zhffDialog.updateUI then
        mainUI.btnBar3.zhffDialog:updateUI2()
    end

    local foolday2018Vo = self:getActivityVo("foolday2018")
    if foolday2018Vo ~= nil and self:isStart(foolday2018Vo) == true then
        local function realSwitchSubTab(fn,data)
            local ret,sData = base:checkServerData(data)
            if ret==true then
                local acData=sData.data.foolday2018
                if acData then
                    acyurenjieVoApi:updata(acData)
                end
                foolday2018Vo.stateChanged = true
            end
        end
        socketHelper:foolday2018_get(realSwitchSubTab)
    end

    local acLabordayVo = self:getActivityVo("laborday")
    if acLabordayVo ~= nil and self:isStart(acLabordayVo) == true then
        local function realSwitchSubTab(fn,data)
            local ret,sData=base:checkServerData(data)
            if ret==true and sData.data.laborday then
                acLabordayVoApi:updata(sData.data.laborday) 
                acLabordayVo.stateChanged = true
            end
        end
        socketHelper:laborday_refresh(realSwitchSubTab)    
    end

    --单次和累积充值可领取次数是服务器给的，需要从新获取
    local acZjdzVo = self:getActivityVo("zjdz")
    if acZjdzVo ~= nil and self:isStart(acZjdzVo) == true then
        local function realSwitchSubTab(fn,data)
            local ret,sData=base:checkServerData(data)
            if ret==true and sData.data.zjdz then
                acZjdzVoApi:updateData(sData.data.zjdz) 
                acZjdzVo.stateChanged = true
            end
        end
        socketHelper:zjdz_refresh(realSwitchSubTab)   
    end

    local unitepowerVo = self:getActivityVo("unitepower")
    if unitepowerVo ~= nil and self:isStart(unitepowerVo) == true then
        local function realSwitchSubTab(fn,data)
            local ret,sData=base:checkServerData(data)
            if ret==true and sData.data.unitepower then
                acUnitepowerVoApi:updata(sData.data.unitepower) 
                unitepowerVo.stateChanged = true
            end
        end
        socketHelper:unitepower_refresh(realSwitchSubTab)   
    end
    local gerrecallVo = activityVoApi:getActivityVo("gerrecall")
    if gerrecallVo ~= nil and self:isStart(gerrecallVo) == true then
        gerrecallVo.gem2=gerrecallVo.gem2+addMoney
        if mainUI.btnBar3 and mainUI.btnBar3.acGerrecall2Dialog then
            mainUI.btnBar3.acGerrecall2Dialog:update()
        end
    end

    local acJtzgVo = self:getActivityVo("jtzg")
    if acJtzgVo ~= nil and self:isStart(acJtzgVo) == true then
        local function realSwitchSubTab(fn,data)
            local ret,sData=base:checkServerData(data)
            if ret==true and sData.data.jtzg then
                acJtzgVoApi:updata(sData.data.jtzg) 
                acJtzgVo.stateChanged = true
            end
        end
        socketHelper:jtzg_refresh(realSwitchSubTab)   
    end

    local acJhxgVo = self:getActivityVo("jhxg")
    if acJhxgVo ~= nil and self:isStart(acJhxgVo) == true then
        acJhxgVo.ch[1]=acJhxgVo.ch[1]+addMoney
        acJhxgVo.stateChanged = true
    end

    local acJqqfVo = self:getActivityVo("jqqf")
    if acJqqfVo ~= nil and self:isStart(acJqqfVo) == true then
        local function realSwitchSubTab(fn,data)
            local ret,sData=base:checkServerData(data)
            if ret==true and sData.data.jqqf then
                acJqqfVoApi:updata(sData.data.jqqf) 
                acJqqfVo.stateChanged = true
            end
        end
        socketHelper:jqqf_refresh(realSwitchSubTab)   
    end

    local sznczflVo = self:getActivityVo("sznczfl")
    if sznczflVo ~= nil and self:isStart(sznczflVo) == true then
        local function realSwitchSubTab(fn,data)
            local ret,sData=base:checkServerData(data)
            if ret==true and sData.data.sznczfl then
                acSznczflVoApi:updata(sData.data.sznczfl)
                if acSznczflVoApi.openDialog and acSznczflVoApi.openDialog.update then
                    acSznczflVoApi.openDialog:update()
                end
            end
        end
        socketHelper:sznczfl_refresh(realSwitchSubTab)
    end

    local jrhdlVo = self:getActivityVo("jrhd")
    if jrhdlVo ~= nil and self:isStart(jrhdlVo) == true then
        local function realSwitchSubTab(fn,data)
            local ret,sData=base:checkServerData(data)
            if ret==true and sData.data.jrhd then
                acJrhdVoApi:updata(sData.data.jrhd)
                jrhdlVo.stateChanged = true
            end
        end
        socketHelper:jrhd_tasklist(realSwitchSubTab)
    end

    local acjtzksdVo = self:getActivityVo("jtzksd")
    if acjtzksdVo ~= nil and self:isStart(acjtzksdVo) == true then
        acjtzksdVo.legion=acjtzksdVo.legion+addMoney
        acjtzksdVo.stateChanged = true
    end

    local aczglbVo = self:getActivityVo("zglb")
    if aczglbVo ~= nil and self:isStart(aczglbVo) == true then
        local function realSwitchSubTab(fn,data)
            local ret,sData=base:checkServerData(data)
            if ret==true and sData.data.zglb then
                acZglbVoApi:updateData(sData.data.zglb)
                aczglbVo.stateChanged = true
            end
        end
        socketHelper:zglb_refresh(realSwitchSubTab)
    end
    if acQghdVoApi then
        acQghdVoApi:resetRefreshTs()
    end
    if acJblbVoApi then
        acJblbVoApi:setRefreshFlag()
    end
    local acNyxVo = self:getActivityVo("nyx")
    if acNyxVo ~= nil and self:isStart(acNyxVo) == true and acNyxVoApi then
        -- acNyxVoApi:getAcData(callback)
        acNyxVoApi:resetRefreshTs()
    end
    local acNszbVo = self:getActivityVo("nszb")
    if acNszbVo ~= nil and self:isStart(acNszbVo) == true and acNszbVoApi then
        -- acNyxVoApi:getAcData(callback)
        acNszbVoApi:resetRefreshTs()
    end
    local tzdhVo = self:getActivityVo("tzdh")
    if tzdhVo ~= nil and self:isStart(tzdhVo) == true and acTzdhVoApi then
        acTzdhVoApi:resetRefreshTs()
    end
    if acWnxpVoApi then
        acWnxpVoApi:updateTaskProgressByType(acWnxpVoApi.TASK_TYPE_LC,addMoney)
    end

    local acqhpdVo = self:getActivityVo("qhpd")
    if acqhpdVo ~= nil and self:isStart(acqhpdVo) == true then
        local function realSwitchSubTab(fn,data)
            local ret,sData=base:checkServerData(data)
            if ret==true and sData.data.qhpd then
                acQhpdVoApi:updateData(sData.data.qhpd)
                acqhpdVo.stateChanged = true
            end
        end
        socketHelper:qhpd_refresh(realSwitchSubTab)
    end

    local acJzzzVo = self:getActivityVo("jzzz")
    if acJzzzVo ~= nil and self:isStart(acJzzzVo) == true then
        local function realSwitchSubTab(fn,data)
            local ret,sData=base:checkServerData(data)
            if ret==true and sData.data.jzzz then
                acJzzzVoApi:updateData(sData.data.jzzz) 
                acJzzzVoApi.stateChanged = true
            end
        end
        socketHelper:jzzz_refresh(realSwitchSubTab)
    end

    local vo = self:getActivityVo("bjwz")
    if vo ~= nil and self:isStart(vo) == true then
        acBjwzVoApi:addTodayMoney(addMoney)
    end
end

-- 主基地升级成功后，更改相关活动
function activityVoApi:updateByBaseUpgradeSuccess()
	local vo = self:getActivityVo("baseLeveling")
	if vo ~= nil and self:isStart(vo) == true and base.serverTime < vo.acEt then
		acBaseLevelingVoApi:UpgradeSuccess()
	end

    local bind_baseLevelingVo = self:getActivityVo("bindbaseLeveling")
    if bind_baseLevelingVo ~= nil and self:isStart(bind_baseLevelingVo) == true and base.serverTime < bind_baseLevelingVo.acEt then
        acBind_BaseLevelingVoApi:UpgradeSuccess()
    end

    local levelingVo = self:getActivityVo("leveling")
    if levelingVo ~= nil and self:isStart(levelingVo) == true then
        activityVoApi:updateShowState(levelingVo) 
        levelingVo.stateChanged = true
    end

    local leveling2Vo = self:getActivityVo("leveling2")
    if leveling2Vo ~= nil and self:isStart(leveling2Vo) == true then
        activityVoApi:updateShowState(leveling2Vo) 
        leveling2Vo.stateChanged = true
    end
end

--根据活动名称判断某个活动是否生效
--param actName: 活动的名称
function activityVoApi:checkActivityEffective(actName, actCfg)
    if actName == "warLand" then
        return warLandVoApi:checkOpen()
    end
    if actName == "kingBattle" then
        -- 王者之争3v3荣誉对决 新增的礼包
        if actCfg and actCfg.aOpen ~= nil and actCfg.aTime ~= nil then
            local dayIdx = kingBattleVoApi:getCurDayIdx()
            if dayIdx >= actCfg.aOpen and dayIdx < (actCfg.aOpen + actCfg.aTime) then
                return true, kingBattleVoApi:getMatchSt() + (actCfg.aOpen + actCfg.aTime - 1) * kingBattleVoApi:getOneDayTimes()
            end
        elseif kingBattleVoApi:getStatus() > 0 then
            return true
        end
        return false
    end
    local vo=activityVoApi:getActivityVo(actName)
    if(vo==nil)then
        return false
    end
    if tonumber(vo.st) <= tonumber(base.serverTime) and tonumber(base.serverTime) < tonumber(vo.acEt) then
        -- 星外来客领奖期不显示星穹礼包
        if actName == "xwlk" and acXwlkVoApi and acXwlkVoApi:checkIsDisplayStatus() == true then
            return false
        end
        if actCfg and actCfg.ver ~= nil then
            if (type(vo.cfg) == "number" and self:checkVersion(vo.cfg, actCfg.ver)) then
                return true
            else
                return false
            end
        else
            return true
        end
    else
        return false
    end
end

function activityVoApi:checkVersion(acVer, compareTb)
	local isCompare = false
	if acVer and compareTb and type(compareTb) == "table" then
		for k, v in pairs(compareTb) do
			if acVer == v then
				isCompare = true
				do break end
			end
		end
	end
	return isCompare
end


--判断抽奖活动是否使用道具 返回true使用道具 false直接使用金币  updateTime为更新时间戳
function activityVoApi:getLotteryIsUseProp(vo)
    local isUserProp = false
    local updateTime = 1409500800
    if platCfg.platLotteryVersion[G_curPlatName()] and platCfg.platLotteryVersion[G_curPlatName()]==2 and vo and vo.st>updateTime then
        isUserProp=true
    end
    return isUserProp
end

-- 主界面活动按钮是否显示小红点与数量
function activityVoApi:getRedPointNum()
    local num = activityVoApi:newAcNum() + noteVoApi:newNoteNum() + dailyActivityVoApi:getCanRewardNum()
    if num<0 then
        num = 0
    end
    return num
end

-- 主界面活动按钮是否显示转圈动画
function activityVoApi:checkActivityFlicker()
    if self:oneCanReward()==true then
        do return true end
    end
    if dailyActivityVoApi:oneCanReward()==true then
        do return true end
    end
    if specialActivityVoApi:checkFlicker()==true then
        do return true end
    end
    do return false end
end

-- 判断活动中是否有超时空补给舰的配方
function activityVoApi:checkTenderSpecialPropCanCreate(propKey)
    for k,v in pairs(self.allActivity) do
        if v._ModelTenderCompose~=nil then
            for kk,vv in pairs(v._ModelTenderCompose) do
                if propKey==vv then
                    return true,v.type,v.et,v.st
                end
            end
        end
    end
    return false
end

function activityVoApi:showTthqDialog(layerNum,parent)
    local function callback(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true then
            require "luascript/script/game/scene/gamedialog/activityAndNote/acTthqDialog"
            local td = acTthqDialog:new(sData.data.tthq)
            td:init(layerNum,parent)
        end
    end 
    socketHelper:ac_tthq_refresh(callback)
end

function activityVoApi:showJnbsdDialog(layerNum)
    require "luascript/script/game/scene/gamedialog/activityAndNote/acJnbsdDialog"
    local openDialog = acJnbsdDialog:new()
    local vd = openDialog:init("panelBg.png", true, CCSizeMake(768, 800), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), {}, nil, nil, getlocal("activity_jnbsd_title"), true, layerNum + 1)
    sceneGame:addChild(vd, layerNum + 1)
end

function activityVoApi:showWwyfDialog(layerNum)
    local acVo = acWwyfVoApi:getAcVo()
    local openDialog
    if acVo and acVo.version and (acVo.version == 5 or acVo.version == 6 )then
        openDialog = acWwyfDialogFullSrc:new()
    else
        openDialog = acWwyfDialog:new()
    end
    local vd = openDialog:init("panelBg.png", true, CCSizeMake(768, 800), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), {}, nil, nil, getlocal("activity_wwyf_title"), true, layerNum + 1)
    sceneGame:addChild(vd, layerNum + 1)
end

-- 打开活动主界面
-- openAcType:需要打开的活动模块名缩写  例如: "pjjl"  "nzcx"
function activityVoApi:showAcitveMainDialog(layerNum,openAcType)
    activityVoApi:updateAllShowState()
    require "luascript/script/game/scene/gamedialog/activityAndNote/activityAndNoteDialog"
    local td = activityAndNoteDialog:new()
    local vd = td:init("panelBg.png",true,CCSizeMake(768,800),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,nil,nil,getlocal("activityAndNote_title"),true,layerNum)
    if activityVoApi:hadNewActivity() == false and noteVoApi:hadNewNote() == true then
        td:tabClick(3)
    end
    sceneGame:addChild(vd,layerNum)

    if openAcType then
        td:openDialogByType(openAcType,layerNum+1)
    end
end
