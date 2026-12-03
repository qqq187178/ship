activityAndNoteDialog=commonDialog:new()
function activityAndNoteDialog:new()
	local nc={}
	setmetatable(nc,self)
	self.__index=self
	self.acNum = nil -- 已经开始的活动的个数
	self.noteNum = nil
	self.openDialog = nil -- 当前开着的活动面板
	self.noAcTip = nil
	self.noNoteTip = nil
	self.loadingLb = nil --数据加载中，请稍后...
	self.countNum = -1
	-- self.drewNum1 = false
	-- self.drewNum2 = false
	-- self.menuItemDesc1=nil
	-- self.menuItemDesc2=nil
	-- self.menuItemFlag1 = false
	-- self.menuItemFlag2 = false

	self.drewNum = false
	self.menuItemDesc=nil
	self.menuItemFlag = false

	self.pngAddTb = {}--加载的png + plist路径
	self.pvrAddTb = {}--加载的pvr.ccz + plist路径

	self.specialActivityFlickerNum = 0

	G_ap("public/activityEnterIcon/activityEnterIcon3")
	G_ap("public/activityEnterIcon/activityEnterIcon",1)
	G_ap("public/activityEnterIcon/activityEnterIcon2")

	G_ap("public/acNewUI")

	if G_isPressedPkg()==false then
		CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/accessoryImage.plist")
	else
	end
   -- CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("boatImage/icon/activityNewImage.plist")
	CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/iconGoldImage.plist")
	
	CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
	CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
	CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/slotMachine2.plist")
	CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
	CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
	CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/slotMachine.plist")
	
	
	--CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/feeImage.plist")
    --if base.boss == 1 then
     CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("boatImage/mainUi/activity/acKafkaGift.plist")
    --end
	local DoorGhostVo = activityVoApi:getActivityVo("doorGhost")
	local ghostWarsVo = activityVoApi:getActivityVo("ghostWars")
	local JidongbuduiVo = activityVoApi:getActivityVo("jidongbudui")
	-- if JidongbuduiVo or DoorGhostVo then
	-- 	if G_curPlatName()=="13" or G_curPlatName()=="androidzhongshouyouko" or G_curPlatName()=="androidzsykonaver" or G_curPlatName()=="androidzsykoolleh" or G_curPlatName()=="androidzsykotstore" then
	-- 		CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("koImage/koAcIconImage.plist")
	-- 	end
	-- end
	if DoorGhostVo or ghostWarsVo  then
        -- if DoorGhostVo then
        --     if G_curPlatName()=="0" or G_curPlatName()=="21" or G_curPlatName()=="androidarab" then
        --         CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("boatImage/mainUi/activity/arabDoorGhost.plist")
        --     end
        -- end
		CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("boatImage/mainUi/activity/acDoorGhost.plist")
	end
	local SinglesVo = activityVoApi:getActivityVo("singles")
	if SinglesVo  then
		CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("boatImage/mainUi/activity/acSingles.plist")
	end

	if JidongbuduiVo  then
		if G_curPlatName()=="21" or G_curPlatName()=="androidarab" then
			CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/arabTurkeyImage.plist")
		end
		if G_isKakao() == true then
			CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/acJiDongBuDuiForKo.plist")
		else
			CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/acJidongbudui.plist")
		end
	end
	local hundredactiveVo = activityVoApi:getActivityVo("hundredactive")
	if hundredactiveVo then
		CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/acBaifudali.plist")
	end
	if hundredactiveVo then
		CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("boatImage/mainUi/activity/acHundredactive.plist")
	end
	
	local KuangnuVo = activityVoApi:getActivityVo("kuangnuzhishi")
	if KuangnuVo  then
		CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("boatImage/mainUi/activity/acKuangnuzhishi.plist")
	end
	
	local zhenqinghuikuiVo = activityVoApi:getActivityVo("zhenqinghuikui")
	if zhenqinghuikuiVo then
		CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/acZhenqinghuikui.plist")
		CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/jingDongCard.plist")
	end
	
	local ShengdanbaozangVo = activityVoApi:getActivityVo("shengdanbaozang")
	if ShengdanbaozangVo then
		if G_isArab() == true then
            CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("ar/acShengdanbaozang_ar.plist")
		else
			if ShengdanbaozangVo.version and (ShengdanbaozangVo.version==3 or ShengdanbaozangVo.version==4) then
				CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("boatImage/mainUi/activity/acMysteriousArms.plist")
			else
				CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("boatImage/mainUi/activity/acShengdanbaozang.plist")
			end
	    end
	end
    
	local ShengdankuanghuanVo = activityVoApi:getActivityVo("shengdankuanghuan")
	if ShengdankuanghuanVo then
		CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/acShengdankuanghuan.plist")
	end
	local yuandanxianliVo = activityVoApi:getActivityVo("yuandanxianli")
	local sendGeneralVo = activityVoApi:getActivityVo("songjiangling")
	if yuandanxianliVo  or zhenqinghuikuiVo or sendGeneralVo then
		--CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/acYuanDanXianLi.plist")
	end
	
	local tankjianianhuaVo = activityVoApi:getActivityVo("tankjianianhua")
	if tankjianianhuaVo then
		CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("boatImage/mainUi/activity/acTankjianianhua.plist")
	end
	
	local xinchunhongbaoVo = activityVoApi:getActivityVo("xinchunhongbao")
	if xinchunhongbaoVo then
        if G_curPlatName()=="0" or G_curPlatName()=="21" or G_curPlatName()=="androidarab" then
          CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/arabXinchunhongbao.plist")
        end
		CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/acXinchunhongbao.plist")
	end

	local equipSearchIIVo = activityVoApi:getActivityVo("equipSearchII")   
	if equipSearchIIVo then   
		if equipSearchIIVo.version and (equipSearchIIVo.version==4 or equipSearchIIVo.version==5) then    
			CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("boatImage/mainUi/activity/acKafukabaozang.plist")   
		end   
	end
	require "luascript/script/game/scene/gamedialog/activityAndNote/noteDetailDialog"
	require "luascript/script/game/scene/gamedialog/portbuilding/tankTuningDialog"
	local mayDayVo = activityVoApi:getActivityVo("xingyunzhuanpan")
	if mayDayVo then
		CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("boatImage/mainUi/activity/acMayDayImage.plist")
	end
    
    local kafkaGiftVo = activityVoApi:getActivityVo("kafkagift")
	if kafkaGiftVo then
		CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("boatImage/mainUi/activity/acKafkaGift.plist")
    end

    
	G_ap("boatImage/mainUi/activity/speedupDiscImage")


    if searchEasterEggVo or easterGiftVo then
        if G_isArab() == true then
            CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("ar/acSearchEasterEgg_ar.plist")
        else
            CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("boatImage/mainUi/activity/acSearchEasterEgg.plist")
        end
    end
	
	if anniversaryVo then
    	CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
		CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
		spriteController:addPlist("boatImage/mainUi/activity/acsuperEquipOff.plist")
        spriteController:addTexture("boatImage/mainUi/activity/acsuperEquipOff.png")
        spriteController:addPlist("boatImage/mainUi/activity/acAnniversary.plist")
        spriteController:addTexture("boatImage/mainUi/activity/acAnniversary.png")
		CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
		CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    end

	local monthlysignVo =  activityVoApi:getActivityVo("monthlysign")
    if monthlysignVo then
        CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("boatImage/mainUi/activity/acMonthlysign.plist")
    end

	local acWanshengjiedazuozhanVo = activityVoApi:getActivityVo("wanshengjiedazuozhan")
	if acWanshengjiedazuozhanVo then
		local version=acWanshengjiedazuozhanVo.version
		if version and version==3 then
			CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("boatImage/mainUi/activity/acWanshengjiedazuozhan_v3.plist")
		else
			CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("boatImage/mainUi/activity/acWanshengjiedazuozhan_ja.plist")
		end
	end


	local ZhanshuyantaoVo = activityVoApi:getActivityVo("zhanshuyantao")
    if ZhanshuyantaoVo then
    	CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("boatImage/mainUi/activity/acZhanshuyantao.plist")
    end

    local rechargeFeedbackVo = activityVoApi:getActivityVo("rechargeFeedback")
    if rechargeFeedbackVo then
    	CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
	    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
	    CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("boatImage/mainUi/activity/acRechargeFeedback.plist")
	    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
	    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    end

    local acRechargeBagVo = activityVoApi:getActivityVo("rechargebag")
    if acRechargeBagVo then
	    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
	    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
      	spriteController:addPlist("boatImage/mainUi/activity/acRechargeBag/acRechargeBag.plist")
        spriteController:addTexture("boatImage/mainUi/activity/acRechargeBag/acRechargeBag.png")
	    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    	CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    end

    local acBenfuqianxianVo = activityVoApi:getActivityVo("benfuqianxian")
    if acBenfuqianxianVo then
	    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
	    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
  --     	spriteController:addPlist("public/acChunjiepansheng.plist")
		-- spriteController:addTexture("public/acChunjiepansheng.png")
		-- spriteController:addPlist("public/acNewYearsEva.plist")
  --   	spriteController:addTexture("public/acNewYearsEva.png")
	    spriteController:addPlist("public/acBenfuqianxian.plist")
	    spriteController:addTexture("public/acBenfuqianxian.png")
	    -- CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/acFirstRechargenew.plist")
	    -- CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/acChrisEveImage.plist")
	    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    	CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    end

 --    local acPjjnhVo = activityVoApi:getActivityVo("pjjnh")
 --    if acPjjnhVo then
 --    	CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile(G_AccessoryCommonImage)    
	-- end

	local acOlympicVo = activityVoApi:getActivityVo("olympic")
    if acOlympicVo then
		CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
		CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
	    spriteController:addPlist("public/olympicImage/olympicImage.plist")
    	spriteController:addTexture("public/olympicImage/olympicImage.png")
		CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
		CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    end
    -- local superEquipEventVo = activityVoApi:getActivityVo("superEquipEvent")
    -- if superEquipEventVo then
    --     CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/acSuperEquipEvent.plist")
    -- end
    G_ap("public/acSuperEquipEvent", 1)

    local acMidAutumnVo=activityVoApi:getActivityVo("midautumn")
    if acMidAutumnVo then
	    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
	    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
	    spriteController:addPlist("public/acmidautumn_images.plist")
	    spriteController:addTexture("public/acmidautumn_images.png")
	    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
	    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    end

   	local superEquipOffVo = activityVoApi:getActivityVo("superEquipOff")
    if superEquipOffVo then
    	CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
		CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
		spriteController:addPlist("boatImage/mainUi/activity/acsuperEquipOff.plist")
        spriteController:addTexture("boatImage/mainUi/activity/acsuperEquipOff.png")
		CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
		CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    end

    local acNationalDayVo = activityVoApi:getActivityVo("nationalDay")
    local superEquipLimitVo = activityVoApi:getActivityVo("limitsequip")
    if acNationalDayVo or superEquipLimitVo then
    	CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
		CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    	-- CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/acSuperEquipEvent.plist")
    	CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("boatImage/mainUi/activity/acNationalDay.plist")
		CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
		CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    end

    local acChristmasFightVo = activityVoApi:getActivityVo("christmasfight")
    if acChristmasFightVo then
        CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
        CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
		-- CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/snowIcon.plist")
		CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/acChirstmas/acChristmas.plist")
        -- CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/platWar/platWarImage.plist")
        CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
        CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
	end
    if acSweetTroubleVo then
    	CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
		CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    	CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/acHalloweenImage.plist")
        CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
		CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    end
    local double11Vo = activityVoApi:getActivityVo("double11")
    if double11Vo then
	    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
	    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888) 
	    CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/acDouble11.plist")
	    CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/acTopBkg.plist")
	    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
	    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    end

    local limitsequipVo = activityVoApi:getActivityVo("limitsequip")
    if limitsequipVo then
	    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
	    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
	    -- CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/acSuperEquipEvent.plist")
	    CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/acSuperEquipLimit.plist")
	    spriteController:addPlist("boatImage/mainUi/activity/acAnniversary.plist")
	    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
	    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    end

    local acChrisEvVo = activityVoApi:getActivityVo("shengdanqianxi")
    if acChrisEvVo then
	    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
	    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888) 
    	CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/acChrisEve.plist")
    	-- CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/chrisBgImage.plist")
	    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
	    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    end

    local acOpenyearVo = activityVoApi:getActivityVo("openyear2024")
	if acOpenyearVo then
		CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
	    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
	    CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/acOpenYear.plist")
	    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
	    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
	end
    
    local acPreparingPeakVo = activityVoApi:getActivityVo("preparingPeak")
	if acPreparingPeakVo then
	    CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("boatImage/mainUi/activity/acPreparingPeak.plist")
	    self.pngAddTb["preparingPeak"] = "boatImage/mainUi/activity/acPreparingPeak"
	end

	local refitPlanVo = activityVoApi:getActivityVo("refitPlanT99")
	if refitPlanVo then
		CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
	    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
	    CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/acRefitPlan.plist")
	    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
	    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
	end

	local acChunjiepanshengVo = activityVoApi:getActivityVo("chunjiepansheng")
	if acChunjiepanshengVo then
		CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
	    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    	spriteController:addPlist("public/acChunjiepansheng.plist")
		spriteController:addTexture("public/acChunjiepansheng.png")
		CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
	    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
		spriteController:addPlist("public/achqwy.plist")
		spriteController:addTexture("public/achqwy.png")
    end

    local acYsylVo = activityVoApi:getActivityVo("yunshiyelian")
	if acYsylVo then
    	spriteController:addPlist("public/acyunshiyelian/acYunshiyelian.plist")
		spriteController:addTexture("public/acyunshiyelian/acYunshiyelian.png")
		CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/acTopBkg.plist")
    end
	local acNewYearsEveVo = activityVoApi:getActivityVo("newyeareva")
	if acNewYearsEveVo then
		CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
	    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
        spriteController:addPlist("public/acNewYearsEva.plist")
    	spriteController:addTexture("public/acNewYearsEva.png")
    	spriteController:addPlist("public/acNewYearsEve.plist")
    	spriteController:addTexture("public/acNewYearsEve.png")
	    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
	    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
	end

	local qunfenglaixiVo = activityVoApi:getActivityVo("qunfenglaixi")
	if qunfenglaixiVo then
		CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
	    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
	    CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/acFengniaolaixi.plist")
	    CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/acOpenYear.plist")
	    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
	    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
	end

	local rechargeredbagVo = activityVoApi:getActivityVo("rechargeredbag")
    if rechargeredbagVo then
    	G_addFlickerPlist()


	    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
	    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
	    -- CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/acSuperEquipEvent.plist")
        CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/acChongZhiSongHB.plist")
         -- 引力失常的plist
	    G_ap("boatImage/mainUi/activity/speedupDiscImage")
	    -- 新军团战的plist
	    CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/allianceWar2/allianceWar2.plist")
	    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
	    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
        
    end

    local bindbaseLevelingVo = activityVoApi:getActivityVo("bindbaseLeveling")
    local bindDayRechargeVo = activityVoApi:getActivityVo("bindDayRecharge")
    if bindbaseLevelingVo or bindDayRechargeVo then
    	G_ap("public/acBindBaseLeveling", 1, true)
    	G_ap("public/acPersonnalCzheckPoint", 1, true)
    end

	local stormRocketVo = activityVoApi:getActivityVo("stormrocket")
	if stormRocketVo then
		local version = acStormRocketVoApi:getVersion()
		if version>1 then
			CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/acStormrocket_v"..version..".plist")
		else
			CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/acStormRocket.plist")
		end
	end

	local acRechargerebateVo=activityVoApi:getActivityVo("rechargeRebate")
    if acRechargerebateVo and acRechargerebateVo.version and acRechargerebateVo.version==4 then
	    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
	    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
	    spriteController:addPlist("public/acrr2.plist")
	    spriteController:addTexture("public/acrr2.png")
	    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
	    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    end

    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/acTopBkg.plist")
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)

    if fleetgoVo then
	    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
	    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
	    CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/fleetgo.plist")
	    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
	    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
	end
	
	if greatRouteVoApi:checkOpen()==true then
		CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/greatRoute/greatRouteImage.plist")
	end

	if resourcesWarVoApi:isOpen()==true then
	    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
	    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
	    spriteController:addPlist("public/resourcesWar/resourceWar.plist")
    	spriteController:addTexture("public/resourcesWar/resourceWar.png")
	    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
	    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
	end

	dailyActivityVoApi:addOrRemvoeIcon(1)
	activityAndNoteDialog2:initPlist()

	return nc
end

function activityAndNoteDialog:getTabBtnPic(idx)
    local btnPic="ac_newTabBtn"..idx..".png"
    local btnPic2="ac_newTabBtn"..idx..idx..".png"
    return btnPic2, btnPic
end

function activityAndNoteDialog:resetTab()

	-- self.panelLineBg:setAnchorPoint(ccp(0.5,0))
	-- self.panelLineBg:setContentSize(CCSizeMake(600,G_VisibleSize.height-162))
	-- self.panelLineBg:setPosition(ccp(G_VisibleSizeWidth/2,25))

	local index=0
	local tbArr={getlocal("activity"),getlocal("mutiplayer_activity_tab"),getlocal("dailyActivity_title"),getlocal("note")}
	local function tabClick(idx)
       	self.oldSelectedTabIndex=self.selectedTabIndex
       	self:tabClickColor(idx)
       	return self:tabClick(idx)
    end
    local menu = CCMenu:create()
	for k,v in pairs(tbArr) do
		local picName,picNameDown = self:getTabBtnPic(k)
		local tabBtnItem=CCMenuItemImage:create(picName,picNameDown,picNameDown)
		tabBtnItem:registerScriptTapHandler(tabClick)

		local lb=GetTTFLabelWrap(v,G_getLS(23,18),CCSizeMake(tabBtnItem:getContentSize().width,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
       	lb:setPosition(getCenterPoint(tabBtnItem).x, 35)
       	tabBtnItem:addChild(lb,1)
       	lb:setTag(31)
       	if k~=1 then
          	lb:setColor(ccc3(160,140,105))
        else
          	lb:setColor(G_ColorWhite)
       	end
        
        local numHeight=20
      	local iconWidth=25
      	local iconHeight=25
        local newsNumLabel = GetTTFLabel("0",numHeight)
        newsNumLabel:setPosition(ccp(newsNumLabel:getContentSize().width/2+2,iconHeight/2))
        newsNumLabel:setTag(11)
        local newsIcon =LuaCCScale9Sprite:createWithSpriteFrameName("NumBg.png",CCRect(17,17,1,1),function()end)
      	if newsNumLabel:getContentSize().width+10>iconWidth then
        	iconWidth=newsNumLabel:getContentSize().width+10
      	end
        newsIcon:setContentSize(CCSizeMake(iconWidth,iconHeight))
        newsIcon:ignoreAnchorPointForPosition(false)
        newsIcon:setAnchorPoint(CCPointMake(1,0.5))
		newsIcon:setPosition(ccp(tabBtnItem:getContentSize().width+2,tabBtnItem:getContentSize().height-10))
		newsIcon:addChild(newsNumLabel,1)
		newsNumLabel:setColor(G_ColorWhite)
      	newsIcon:setTag(10)
        newsIcon:setVisible(false)
        tabBtnItem:addChild(newsIcon)
		-- tabBtnItem:setScale(1.05)
		if index==self.selectedTabIndex then
			tabBtnItem:setEnabled(false)
		end 
		menu:addChild(tabBtnItem)
		tabBtnItem:setTag(index)
		
		self.allTabs[k]=tabBtnItem

		local btnSx=12+74
		local mid=(G_SW-30)*0.25+3
		if index==0 then
			if activityVoApi.newNum >0 then
				self:setTipsVisibleByIdx(true,1,activityVoApi.newNum)
			else
				self:setTipsVisibleByIdx(false,1)
			end 
			tabBtnItem:setPosition(btnSx,G_VisibleSizeHeight - tabBtnItem:getContentSize().height/2-90)
		elseif index==1 then
			tabBtnItem:setPosition(btnSx+mid,G_VisibleSizeHeight - tabBtnItem:getContentSize().height/2-90)
		elseif index==2 then
			local newNum = dailyActivityVoApi:getCanRewardNum()
			if newNum > 0 then
				dailyActivityVoApi:setNewAcNum(newNum)
				self:setTipsVisibleByIdx(true,3,newNum)
			else
				self:setTipsVisibleByIdx(false,3)
			end
			tabBtnItem:setPosition(btnSx+mid*2,G_VisibleSizeHeight-tabBtnItem:getContentSize().height/2-90)
		elseif index==3 then
			if platCfg.platLanguageNote[G_curPlatName()]~=nil then
				if self.newsIcon==nil then
					local capInSet1 = CCRect(17, 17, 1, 1)
					local function touchClick()
					end
					self.newsIcon =LuaCCScale9Sprite:createWithSpriteFrameName("NumBg.png",capInSet1,touchClick)
					self.newsIcon:ignoreAnchorPointForPosition(false)
					self.newsIcon:setAnchorPoint(CCPointMake(0.5,0.5))
					self.newsIcon:setPosition(ccp(G_VisibleSizeWidth-35,G_VisibleSizeHeight-95))
					self.bgLayer:addChild(self.newsIcon,6)
					self.newsIcon:setScale(0.7)
				end
				if noteVoApi.newNum >0 then
					self.newsIcon:setVisible(true)
				else
					self.newsIcon:setVisible(false)
				end 
			else
				if noteVoApi.newNum >0 then
					self:setTipsVisibleByIdx(true,4,noteVoApi.newNum)
				else
					self:setTipsVisibleByIdx(false,4)
				end 
			end
			btnX=5+(G_SW-10)*0.75
			tabBtnItem:setPosition(btnSx+mid*3,G_VisibleSizeHeight-tabBtnItem:getContentSize().height/2-90)
		end
		index=index+1
	end
	menu:setPosition(0,0)
	menu:setTouchPriority(-(self.layerNum-1)*20-4)
	self.bgLayer:addChild(menu)
end

-- 更新显示新活动和新公告的个数
function activityAndNoteDialog:updateNewNum()
	if self.selectedTabIndex == 0 then -- 活动
		if activityVoApi.newNum and activityVoApi.newNum >0 then
			self:setTipsVisibleByIdx(true,1,activityVoApi.newNum)
		else
			self:setTipsVisibleByIdx(false,1)
		end
	elseif self.selectedTabIndex ==1 then
	elseif self.selectedTabIndex ==2 then
		local newNum = dailyActivityVoApi:getCanRewardNum()
		if newNum > 0 then
			dailyActivityVoApi:setNewAcNum(newNum)
			self:setTipsVisibleByIdx(true,3,newNum)
		else
			self:setTipsVisibleByIdx(false,3)
		end
	elseif self.selectedTabIndex == 3 then -- 公告
		if platCfg.platLanguageNote[G_curPlatName()]~=nil then
			if self.newsIcon==nil then
				local capInSet1 = CCRect(17, 17, 1, 1)
				local function touchClick()
				end
				self.newsIcon =LuaCCScale9Sprite:createWithSpriteFrameName("NumBg.png",capInSet1,touchClick)
				self.newsIcon:ignoreAnchorPointForPosition(false)
				self.newsIcon:setAnchorPoint(CCPointMake(0.5,0.5))
				self.newsIcon:setPosition(ccp(G_VisibleSizeWidth-40,G_VisibleSizeHeight-100))
				self.bgLayer:addChild(self.newsIcon,6)
				self.newsIcon:setScale(0.5)
			end
			if noteVoApi.newNum >0 then
				self.newsIcon:setVisible(true)
			else
				self.newsIcon:setVisible(false)
			end
		else
			if noteVoApi.newNum >0 then
				self:setTipsVisibleByIdx(true,4,noteVoApi.newNum)
			else
				self:setTipsVisibleByIdx(false,4)
			end
		end
	end
end

function activityAndNoteDialog:getDataByType(type)
	if self.tv then
		self.tv:setPosition(ccp(10000,0))
	end
	if type==nil then
		type=1
	end
	if type==1 then
		if activityVoApi.init == false then
			if self.loadingLb then
				self.loadingLb:setString(getlocal("loadingDesc"))
				self.loadingLb:setVisible(true)
			end
			self.countNum=0
			local function getList(fn,data)
				local ret,sData=base:checkServerData(data)
				if ret==true then
					PlayEffect(audioCfg.mouseClick)
					if sData.data.jblb then
		                activityVoApi:requireByType("jblb")
		                acJblbVoApi:updateData(sData.data.jblb)
		            end
					if sData.data.activelist ~= nil then
						activityVoApi:formatActivityListData(sData.data.activelist)
						if self and self.loadingLb then
							self.loadingLb:setVisible(false)
						end
						self.countNum=-1
						self:updateTv()
					end
				end
			end
			socketHelper:getActivityList(getList)
		else
			if self.loadingLb then
				self.loadingLb:setVisible(false)
			end
			self.countNum=-1
			self:updateTv()
		end
	elseif type==2 then
		self:updateTv()
	elseif type==3 then
		dailyActivityVoApi:formatData()
		self:updateTv()
	elseif type==4 then
		if noteVoApi.init == true then
			if self.loadingLb then
				self.loadingLb:setVisible(false)
			end
			self.countNum=-1
			self:updateTv()
		else
			if self.loadingLb then
				self.loadingLb:setString(getlocal("loadingDesc"))
				self.loadingLb:setVisible(true)
			end
			self.countNum=0
			local  function initNoteData(fn,data)
				local ret,sData=base:checkServerData(data)
				if ret==true then
					if sData.data.notices ~= nil then
						noteVoApi:formatData(sData.data.notices)
						if G_checkCanRrefreshAfterRequest(self) then
							if self.loadingLb then
								self.loadingLb:setVisible(false)
							end
							self.countNum=-1
							self:updateTv()
						end
					end
				end
			end
			socketHelper:getNoteList(initNoteData,statisticsHelper.appid)
		end
	end
end

function activityAndNoteDialog:updateTv()
	if G_checkCanRrefreshAfterRequest(self) then
		self.tv:setPosition(ccp(10,8))
		self.tv:reloadData()
		self:doUserHandler()
	end
end
--点击tab页签 idx:索引
function activityAndNoteDialog:initTableView()
	self.panelLineBg:setAnchorPoint(ccp(0,0))
	self.panelLineBg:setContentSize(CCSizeMake(G_SW,G_SH-162))
	self.panelLineBg:setPosition(ccp(0,0))
	self.panelLineBg:setOpacity(0)

	G_addSp(self.panelLineBg, ccp(0,0), "ac_newBkg.jpg", {anchorCcp=ccp(0,0), childNum=1})

	self.acData = activityVoApi:getAllActivity()
	self.acNum = SizeOfTable(self.acData or {})

	local function callBack(...)
		return self:eventHandler(...)
	end
	local hd= LuaEventHandler:createHandler(callBack)
	self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(G_VisibleSizeWidth - 20,G_VisibleSizeHeight-260-128+160),nil)
	self.tv:setAnchorPoint(ccp(0,0))
	self.bgLayer:setTouchPriority(-(self.layerNum-1)*20-1)
	self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-4)
	self.bgLayer:addChild(self.tv,5)
	self.tv:setPosition(ccp(10,8))
	self.tv:setMaxDisToBottomOrTop(120)
  
	self.loadingLb=GetTTFLabelWrap(getlocal("loadingDesc"),30,CCSizeMake(self.bgLayer:getContentSize().width-100,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
	self.loadingLb:setAnchorPoint(ccp(0.5,1.5))
	self.loadingLb:setPosition(ccp(self.bgLayer:getContentSize().width/2,self.bgLayer:getContentSize().height/2-30))
	self.loadingLb:setColor(G_ColorWhite)
	self.bgLayer:addChild(self.loadingLb)
	self.loadingLb:setVisible(false)

	G_addScale9Sp(self.bgLayer, ccp(0, G_SH-80), "BlackAlphaBg.png", CCRect(9, 9, 2, 2), CCSizeMake(G_SW, 160), {anchorCcp=ccp(0,1), childNum=6, layerNum=self.layerNum, touchNum=3, opacity=0} )
    
    
    if littleHelperGuide and littleHelperGuide:isNewGuiding() then
        littleHelperGuide:toNextStep()
    end
end

function activityAndNoteDialog:eventHandler(handler,fn,idx,cel)
	if fn=="numberOfCellsInTableView" then
		if self.selectedTabIndex == 0 then
			if activityVoApi.init == true and self.acNum and self.acNum > 0 then
				return self.acNum
			end
			return 0
		elseif self.selectedTabIndex == 1 then
			return specialActivityVoApi:getSpecialActivityNum()
		elseif self.selectedTabIndex == 2 then
			return dailyActivityVoApi:getActivityNum()
		elseif self.selectedTabIndex == 3 then
			if noteVoApi.init == true then
				local noteLen = SizeOfTable(noteVoApi:getAllNote())
				if noteLen > 0 then
					return noteLen
				end
			end
			return 0
		end
	elseif fn=="tableCellSizeForIndex" then
		local tmpSize=CCSizeMake(G_VisibleSizeWidth - 60,150)
		return  tmpSize
	elseif fn=="tableCellAtIndex" then
		local cell=CCTableViewCell:new()
		cell:autorelease()
		local bgH = 146 -- 背景框的高度
		local labelX = 120 --文本的X坐标
		-- 信息条背景
		local function cellClick(hd,fn,index)
			self:openInfo(idx)
		end

		local backSprie  
		local backSpriteCenterY
		local function touch(tag,object)
			-- self:openInfo(tag,true)
		end
		local menuItemDesc=GetButtonItem("ac_newArrow.png","ac_newArrow.png","ac_newArrow.png",touch,idx,nil,0)
		local menuDesc=CCMenu:createWithItem(menuItemDesc)
		menuDesc:setTouchPriority(-(self.layerNum-1)*20-1)
		menuItemDesc:setAnchorPoint(ccp(1,0.5))
		local acIconUrl -- todo 获取活动和新闻的图标
		local acIconBgPic = nil
		local addIcon = nil
		local isNew = false
		local isNewNum = 0
		local addFlicker = false
		if self.selectedTabIndex==0 then -- 活动
			G_addScale9Sp(cell, ccp(0,0), "ac_newCellBkg2.png", CCRect(15, 15, 1, 1), CCSizeMake(G_SW-20, bgH), {anchorCcp=ccp(0,0), childNum=1} )
			backSprie = LuaCCScale9Sprite:createWithSpriteFrameName("ac_newCellBkg.png",CCRect(340, 15, 1, 1),cellClick)
			backSprie:setContentSize(CCSizeMake(G_VisibleSizeWidth - 20, bgH))
			backSprie:setAnchorPoint(ccp(0,0))
			backSprie:setTouchPriority(-(self.layerNum-1)*20-2)
			cell:addChild(backSprie,1)
			backSpriteCenterY = backSprie:getContentSize().height/2
			menuDesc:setPosition(ccp(backSprie:getContentSize().width - 35, backSpriteCenterY))

			local acVo=nil
			if self.acData and self.acData[idx + 1] then
				acVo = self.acData[idx + 1]
			end
			if acVo == nil then
				return cell
			end
			local acName
			if acVo.type == "firstRecharge" then
				acName = getlocal("firstRechargeReward")
			elseif acVo.type == "crystalHarvest" then
				acName = getlocal("crystalYield")
			elseif acVo.type == "leveling2" then
				acName = getlocal("activity_leveling_title")
			elseif acVo.type == "autumnCarnival" then
				if acAutumnCarnivalVoApi:isAutumn()==true then
					acName = getlocal("activity_autumnCarnival_title")
				else
					acName = getlocal("activity_supplyIntercept_title")
				end
			elseif acVo.type == "slotMachine2" then
				acName = getlocal("activity_slotMachine_title")
			elseif acVo.type == "slotMachineCommon" then
				if G_isKakao() == true then
					acName = getlocal("activity_slotMachine_titleForKo")
				else
					acName = getlocal("activity_slotMachine_title")
				end
			elseif acVo.type == "equipSearchII" then
				if acVo.version and (acVo.version==2 or acVo.version==4 or acVo.version==5) then
					acName = getlocal("activity_equipSearchIII_title")
				elseif acVo.version ==3 or acVo.version == 1 then
					acName = getlocal("activity_"..acVo.type.."_title")
				end
			elseif acVo.type == "discount" then
				if acVo.version ~=nil and (acVo.version==2 or acVo.version==3) then
					acName = getlocal("activity_BlackFriday_title")
				elseif acVo.version ~=nil and acVo.version==4  then
					acName = getlocal("activity_discount_title3_new")
				elseif acVo.version ~=nil and (acVo.version==5 or acVo.version==6) then
					acName = getlocal("activity_discount_title6")
				else
					acName = getlocal("activity_discount_title")
				end            
			elseif acVo.type == "holdGround" then
				if acVo.version ==nil  or acVo.version==1 then
					acName = getlocal("activity_holdGround_title")
				elseif acVo.version ==2 then
					acName = getlocal("activity_holdGround_title_2")
				elseif acVo.version ==3 then
					acName = getlocal("activity_holdGround_title_3")
				elseif acVo.version ==4 then
					acName = getlocal("activity_holdGround_title_4")
				end
			elseif acVo.type == "feixutansuo" then
				if acVo.version ==nil or acVo.version ==1 then
					acName = getlocal("activity_feixutansuo_title1")
				elseif acVo.version ==2 then
					acName = getlocal("activity_feixutansuo_title2")
				elseif acVo.version ==3 then
					acName = getlocal("activity_feixutansuo_title3")
				elseif acVo.version ==4 then
					acName = getlocal("activity_feixutansuo_title4")
				elseif acVo.version ==5 then
					acName = getlocal("activity_feixutansuo_title5")
				elseif acVo.version ==6 then
					acName = getlocal("activity_feixutansuo_title6")
				elseif acVo.version ==7 then
					acName = getlocal("activity_feixutansuo_title7")
				elseif acVo.version ==8 then
					acName = getlocal("activity_feixutansuo_title8")
				end
			elseif acVo.type == "junshijiangtan" then 
				acName = getlocal("activity_junshijiangtan_title")
			elseif acVo.type == "huoxianmingjianggai" then 
				acName = getlocal("activity_huoxianmingjiang_title1")
			elseif acVo.type == "taibumperweek" then 
				acName = acTitaniumOfharvestVoApi:getTitleName()
			elseif acVo.type =="zhenqinghuikui" then
				if acVo.version ==3 then
					acName = getlocal("activity_zhenqinghuikui_title3")
				elseif acVo.version ==4 or acVo.version==5 or acVo.version==6 then
					acName = acRoulette5VoApi:getAcName()
				else
					acName = getlocal("activity_zhenqinghuikui_title")
				end
			elseif acVo.type =="moscowGamblingGai" then
				if acVo.version ==nil or acVo.version ==1 or acVo.version ==4 then
                    if acVo.st >1439481599 then  --2015年08月13日23时59分59秒
                        acName =getlocal("activity_moscowGamblingNew_title")
                    else
                        acName =getlocal("activity_moscowGambling_title")
                    end
					--acName =getlocal("activity_moscowGambling_title")
				elseif acVo.version ==2 or acVo.version ==5 then
					acName = getlocal("activity_monsterComeback_title")
				elseif acVo.version ==3 or acVo.version ==6 then
					acName = getlocal("activity_kuangnuzhishi_title")
				end
			elseif acVo.type =="chongzhiyouli" then
				acName = acChongZhiYouLiVoApi:getAcName()
			elseif acVo.type =="songjiangling" then
				acName = getlocal("activity_SendGeneral_title")
			-- elseif acVo.type =="baifudali" then
			-- 	if acVo.version == 3 then
			-- 		acName = getlocal("activity_baifudali_titleTW")
			-- 	else
			-- 		acName = getlocal("activity_baifudali_title")
			-- 	end
			elseif acVo.type =="shengdanbaozang" then
				if G_isArab() == true or acVo.version ==1 or acVo.version ==2 or acVo.version ==nil then
					acName = getlocal("activity_shengdanbaozang_title")
				elseif acVo.version ==3 or acVo.version == 4 then
					acName = getlocal("activity_mysteriousArms_title")
				end
			elseif acVo.type =="xingyunzhuanpan" then
				 acName =getlocal("activity_mayDay_title")
				 --acIconUrl = "Icon_BG.png"
				 --addIcon = CCSprite:createWithSpriteFrameName("acMayDayBgGold.png")
            elseif acVo.type =="kafkagift" then
				local version =  acKafkaGiftVoApi:getVersion()
				if version==nil or version==1 or version==2 then
					acName =getlocal("activity_kafkagift_title")
				else
					acName =getlocal("activity_kafkagift_title" .. version)
				end
			elseif acVo.type =="wanshengjiedazuozhan" then
				-- local version=acWanshengjiedazuozhanVoApi:getVersion()
				acName = getlocal("activity_"..acVo.type.."_title_ja")
				-- if version and version>1 then
				-- 	acName =getlocal("activity_wanshengjiedazuozhan_title_"..version)
				-- end
			elseif acVo.type == "eastergift" then
				acName = getlocal("activity_eastergift_title_ja_v2")
				-- if (version and version == 1) then
				-- 	acName = getlocal("activity_eastergift_title")
				-- end
			elseif acVo.type == "wheelFortune2" and G_isKakao() == true then
				acName = getlocal("activity_wheelFortune2_titleForKo")
			elseif acVo.type == "equipSearch" then
				local version = acEquipSearchVoApi:getVersion()
				if (version and version > 1) or G_isKakao() == true then
					acName = getlocal("activity_equipSearch_titleForKo")
				else
					acName = getlocal("activity_equipSearch_title")
				end
			elseif acVo.type =="rechargeFeedback" then
				 acName =getlocal("activity_rechargeFeedback_title")
			elseif acVo.type=="rechargebag" then
				acName =getlocal("activity_rechargebag_title")
			elseif acVo.type=="pjjnh" then
				acName =getlocal("activity_pjjnh_title")
				if acVo.cfg and acVo.cfg>=4 then
					acName =getlocal("activity_pjjnh_title_v2")
				end
			elseif acVo.type =="twohero" then  --将领礼包
				acName =getlocal("activity_heroGift_title")
			elseif acVo.type == "diancitanke" then 
				acName = getlocal("activity_diancitanke_title1")
			elseif acVo.type =="double11" then
				acName = getlocal("activity_double11_title_v1")
				if acVo.version and acVo.version~=1 then
					acName = getlocal("activity_double11_title_v2")
				end
			elseif acVo.type =="limitsequip" then
				local equipId = acSuperEquipLimitVoApi:getTargetAward()
				local nameStr = superEquipVoApi:getEquipName(equipId)
				acName = getlocal("superEquipLimit_title",{nameStr})
			elseif acVo.type =="shengdanqianxi" then
				acName = getlocal("activity_chrisEve_title")
			elseif acVo.type =="chunjiepansheng" then
				local version=acChunjiepanshengVoApi:getVersion()
				if version and version==1 then
					acName=getlocal("activity_chunjiepansheng_title_ver1")
				elseif version and (version==6 or version==7) then
					acName=getlocal("activity_chunjiepansheng_title_ver3")
				else
					acName=getlocal("activity_chunjiepansheng_title_ver2")
				end
			elseif acVo.type =="monthlysign" then
				if acVo.version ==1 or acVo.version ==2 or acVo.version ==nil then
					acName = getlocal("activity_monthlysign_title")
				else
					acName = getlocal("activity_monthlysign_title_2")
				end
			else
				local acData=activityAndNoteDialog2:getAcData(acVo.type)
				acName = getlocal(acData.acTitle)
			end
			if acVo.type == "firstRecharge" then
				acIconUrl = "Icon_first_recharge.png"
			elseif acVo.type =="xingyunzhuanpan" then
				 acIconUrl = "Icon_BG.png"
				 addIcon = CCSprite:createWithSpriteFrameName("acMayDayBgGold.png")
				 addIcon:setScale(0.8)
			elseif acVo.type == "discount" then
				acIconUrl = "acDiscountIcon.png"       
			elseif acVo.type == "moscowGambling" then
				acIconUrl = "wukelanLv3.png"
			elseif acVo.type == "moscowGamblingGai" then
				local idstr = acMoscowGamblingGaiVoApi:getTanks()
				if idstr then
					local ship1=tonumber(RemoveFirstChar(idstr[1]))
					acIconUrl = tankCfg[ship1].icon
				end
				
				-- acIconUrl = "Icon_BG.png"

				if addIconStr ~= nil then
					addIcon = LuaCCSprite:createWithSpriteFrameName(addIconStr,function()end)
					addIcon:setScale(0.5) 
				end   
			elseif acVo.type == "fbReward" then
				acIconUrl = "TankLv5.png"
			elseif acVo.type == "baseLeveling" or acVo.type == "leveling" or acVo.type == "leveling2" then
				acIconUrl = "Icon_zhu_ji_di.png"
			elseif acVo.type == "bindbaseLeveling"then
				acIconUrl = "Icon_BG.png"
				addIcon = CCSprite:createWithSpriteFrameName("Icon_zhu_ji_di.png")
				addIcon:setScale(0.2)
			elseif acVo.type == "dayRechargeForEquip" then
				acIconUrl = "Icon_BG.png"
				local function touch( ... )
				end
				addIcon = accessoryVoApi:getAccessoryIcon("a16",80,80,touch)
			elseif acVo.type == "fightRank" then
				acIconUrl = "Icon_BG.png"
				local function firstIconClick( ... )
				end
				addIcon = LuaCCSprite:createWithSpriteFrameName("top1.png",firstIconClick)
			elseif acVo.type == "wheelFortune" then
				acIconUrl = "Icon_Turntable.png"
			elseif acVo.type == "allianceLevel" then
				acIconUrl = "alliance_icon.png"
			elseif acVo.type == "allianceFight" then
				acIconUrl = "blueBg.png"
				addIcon = CCSprite:createWithSpriteFrameName("tech_fight_exp_up.png")
				addIcon:setScale(0.85)
			elseif acVo.type == "personalHonor" then
				acIconUrl = "item_xunzhang_02.png"
			elseif acVo.type == "personalCheckPoint" then
				acIconUrl = "Icon_BG.png"
				local function goldIconClick( ... )
				end
				addIcon = LuaCCSprite:createWithSpriteFrameName("mainBtnCheckpoint.png",goldIconClick)
			elseif acVo.type == "crystalHarvest" then
				acIconUrl = "resourse_normal_gold.png"
			elseif acVo.type == "equipSearch" then
				acIconUrl = "blueBg.png"
				addIcon = CCSprite:createWithSpriteFrameName("item_developmentBox.png")
			elseif acVo.type == "rechargeRebate" then
			    if acVo.version and acVo.version==4 then
			        acIconUrl = "acrr2_icon.png"
			    else
			    	acIconUrl = "Icon_BG.png"
					local function goldIconClick( ... )
					end
					addIcon = LuaCCSprite:createWithSpriteFrameName("GoldImage.png",goldIconClick)
			    end
			elseif acVo.type == "customRechargeRebate" then
				acIconUrl = "Icon_BG.png"
				local function goldIconClick( ... )
				end
				addIcon = LuaCCSprite:createWithSpriteFrameName("GoldImage.png",goldIconClick)
			elseif acVo.type == "monsterComeback" then
				acIconUrl = "SturmtigerLv3.png"
			elseif acVo.type=="growingPlan" then
				acIconUrl = "Icon_grown.png"
			elseif acVo.type=="harvestDay" then
				acIconUrl = "Icon_novicePacks.png"
			elseif acVo.type=="accessoryEvolution" then
				acIconUrl = "accessoryP6.png"
			elseif acVo.type=="accessoryFight" then
				acIconUrl = "Icon_BG.png"
				local function goldIconClick( ... )
				end
				addIcon = LuaCCSprite:createWithSpriteFrameName("mainBtnAccessory.png",goldIconClick)
			elseif acVo.type=="allianceDonate" then
				acIconUrl = "tech_fight_exp_up.png"
			elseif acVo.type == "equipSearchII" then
				if acVo.version and (acVo.version==4 or acVo.version==5) then
					acIconUrl = "Icon_BG.png"
					local function IconClick( ... )
					end
					addIcon = LuaCCSprite:createWithSpriteFrameName("acbaozangIcon.png",IconClick)
				else
					acIconUrl = "item_developmentBox.png"
				end
			elseif acVo.type=="vipRight" then
				acIconUrl = "Icon_novicePacks.png"
			elseif acVo.type=="heartOfIron" then
				acIconUrl = "item_buff_peace2.png"
			elseif acVo.type=="userFund" then
				acIconUrl = "Icon_grown.png"
			elseif acVo.type=="vipAction" then
				acIconUrl = "Icon_prompt_3.png"
			elseif acVo.type=="investPlan" then
				acIconUrl = "Icon_grown.png"
			elseif acVo.type == "hardGetRich" then
				acIconUrl = "item_buff_uranium_up2.png"
			elseif acVo.type == "wheelFortune4" then
				acIconUrl = "Icon_Turntable.png"
			elseif acVo.type == "openGift" then
				acIconUrl = "item_warBox.png"
			elseif acVo.type == "wheelFortune2" then
				acIconUrl = "Icon_Turntable.png"
			elseif acVo.type == "wheelFortune3" then
				acIconUrl = "Icon_Turntable.png"
			elseif acVo.type == "stormrocket" then
				local tankId = acStormRocketVoApi:getTankId()
				local iconUrl = tankCfg[tankId].icon
				acIconUrl = iconUrl or "StormRocket.png"

				local version = acStormRocketVoApi:getVersion()
				acName = getlocal("activity_stormrocket_title")
				if acVo.version>1 then
					acName = getlocal("activity_stormrocket_title_v"..acVo.version)
				end
			elseif acVo.type == "grabRed" then
				acIconUrl = "Icon_activity_grabred.png"
			elseif acVo.type == "armsRace" then
				acIconUrl = "ac_jbjs_icon.png"
			elseif acVo.type == "slotMachine" or acVo.type == "slotMachine2" or acVo.type == "slotMachineCommon" then
				acIconUrl = "hangmu.png"
			elseif acVo.type == "customLottery" then
				acIconUrl = "hangmu.png"
			elseif acVo.type == "shareHappiness" then
				acIconUrl = "item_luckyCoinsBig.png"
			elseif acVo.type == "holdGround" then
				acIconUrl = "Icon_BG.png"
				local function timeIconClick( ... )
				end
				local addIconStr=""
				if acVo.version == 1 or acVo.version ==nil or acVo.version ==2 then
					addIconStr="main_ui_7day.png"
				elseif acVo.version == 3 then
					addIconStr="360LOGO.png"
				elseif acVo.version ==4 then
					addIconStr="yuandanIcon.png"
				end
				addIcon = LuaCCSprite:createWithSpriteFrameName(addIconStr,timeIconClick)
				if acVo.version ==3 then
					addIcon:setScale(0.4)
				else
					addIcon:setScale(0.8)
				end
			elseif acVo.type == "holdGround1" then
				acIconUrl = "main_ui_7day.png"
			elseif acVo.type == "fundsRecruit" then
				acIconUrl = "acFundsRecruitIcon.png"
			elseif acVo.type == "continueRecharge" then
				acIconUrl = "item_productionBox.png"
		elseif acVo.type == "rewardingBack" then
				acIconUrl = "Icon_BG.png"
				local function goldIconClick( ... )
				end
				addIcon = LuaCCSprite:createWithSpriteFrameName("iconGold3.png",goldIconClick)
				addIcon:setScale(0.8)
			elseif acVo.type == "miBao" then
				acIconUrl = "item_luckyCoinsBig.png"
			elseif acVo.type == "autumnCarnival" then
				acIconUrl = "Icon_novicePacks.png"
			elseif acVo.type == "refitPlanT99" then
				local tankIdStr = acRefitPlanVoApi:getTankId()
				local tankId=(tonumber(tankIdStr) or tonumber(RemoveFirstChar(tankIdStr)))
				local iconUrl = tankCfg[tankId].icon
				acIconUrl = iconUrl or "IconT99.png"

				acName = getlocal("activity_refitplan_title_v1")
				if acVo.version then
					acName = getlocal("activity_refitplan_title_v"..acVo.version)
				end
			elseif acVo.type == "qunfenglaixi" then
				local tankIdStr = acQunfenglaixiVoApi:getTankId()
				local tankId=(tonumber(tankIdStr) or tonumber(RemoveFirstChar(tankIdStr)))
				local iconUrl = tankCfg[tankId].icon
				acIconUrl = iconUrl or "IconT99.png"

				local version=acQunfenglaixiVoApi:getVersion()
				acName = getlocal("activity_qunfenglaixi_title")
				if version>1 then
					acName = getlocal("activity_qunfenglaixi_title_"..version)
				end
			elseif acVo.type == "calls" then
				acIconUrl = "k100.png"
			elseif acVo.type == "newTech" then
				acIconUrl = "Icon_rapidProduction.png"
			elseif acVo.type == "luckUp" then
				acIconUrl = "item_buff_all_up.png"
			elseif acVo.type == "republicHui" then
				if G_isKakao() == true then
					CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/acRepublicHuiForKo.plist")
				else
					CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/acRepublicHui.plist")
				end
				acIconUrl = "republicHuiIcon.png"--"IconTank59.png"  republicHuiIcon
			elseif acVo.type == "nationalCampaign" then
				acIconUrl = "item_buff_damage_plus.png"
			elseif acVo.type == "ghostWars" then
                 if G_curPlatName()=="13" or G_curPlatName()=="androidzhongshouyouko" or G_curPlatName()=="androidzsykonaver" or G_curPlatName()=="androidzsykoolleh" or G_curPlatName()=="androidzsykotstore" then
                    acIconUrl = "item_buff_speed_up.png"
                else
                    acIconUrl = "Icon_BG.png"
                    local function timeIconClick( ... )
                    end
                    addIcon = LuaCCSprite:createWithSpriteFrameName("ghost.png",timeIconClick)
                    addIcon:setScale(0.5)
                end
			elseif acVo.type == "doorGhost" then
				acIconUrl = "Icon_BG.png"
				local function timeIconClick( ... )
				end
				addIcon = LuaCCSprite:createWithSpriteFrameName("door.png",timeIconClick)
				addIcon:setScale(0.25)
			elseif acVo.type == "preparingPeak" then
				acIconUrl = "Icon_BG.png"
				local function timeIconClick( ... )
				end
				addIcon = LuaCCSprite:createWithSpriteFrameName("acPreparingPeakIcon.png",timeIconClick)
				addIcon:setScale(0.8)
				-- acIconUrl = "acPreparingPeakIcon.png"
			elseif acVo.type == "singles" then
				acIconUrl = "guanggun.png"
			elseif acVo.type == "cuikulaxiu" then
				acIconUrl = "Icon_BG.png"
				local function timeIconClick( ... )
				end
				addIcon = LuaCCSprite:createWithSpriteFrameName("military_rank_20.png",timeIconClick)
			elseif acVo.type == "jidongbudui" then
				acIconUrl = "Icon_BG.png"
				local function timeIconClick( ... )
				end
				addIcon = LuaCCSprite:createWithSpriteFrameName("Turkey.png",timeIconClick)
			-- elseif acVo.type == "baifudali" then
			-- 	acIconUrl = "Icon_BG.png"
			-- 	local function timeIconClick( ... )
			-- 	end
			-- 	local addIconStr=""
			-- 	if acVo.version == 1 then
			-- 		addIconStr="360LOGO.png"
			-- 	elseif acVo.version == 2 then
			-- 		addIconStr="3KLOGO.png"
			-- 	elseif acVo.version == 3 then
			-- 		addIcon =LuaCCSprite:createWithFileName("public/caidan.png",timeIconClick)
			-- 		addIcon:setScale(0.8)
			-- 	end
			-- 	if G_curPlatName() =="11" or G_curPlatName() =="androidsevenga" then
			-- 		addIconStr = "sevenga.png"
			-- 	end
			-- 	if acVo.version ~=3 then
			-- 		addIcon = LuaCCSprite:createWithSpriteFrameName(addIconStr,timeIconClick)
			-- 		addIcon:setScale(0.4)
			-- 		if G_curPlatName() =="11" or G_curPlatName() =="androidsevenga" then
			-- 			addIcon:setScale(0.7)
			-- 		end
			-- 	end
			elseif acVo.type == "feixutansuo" then
				acIconUrl = "Icon_BG.png"
				local function timeIconClick( ... )
				end
				local addIconStr = ""
				if acVo.version ==1 then
					addIconStr="IconTujiu.png"
				elseif acVo.version ==2 then
					addIconStr="IconT99.png"
				elseif acVo.version == 3 then
					addIconStr="fightingElephantTank.png"
				elseif acVo.version ==4 then
					addIconStr="largeMouseTank.png"
				elseif acVo.version ==5 then
					addIconStr="SandstormIcon.png"
				elseif acVo.version ==6 then
					addIconStr="IconTank_10094.png"
				elseif acVo.version ==7 then
					addIconStr="IconTank_10114.png"
				elseif acVo.version ==8 then
					addIconStr="IconTank_10124.png"
				end
				addIcon = LuaCCSprite:createWithSpriteFrameName(addIconStr,timeIconClick)
				addIcon:setScale(0.5) -- 适图而定
			elseif acVo.type == "kuangnuzhishi" then
				acIconUrl = "Icon_BG.png"
				local function timeIconClick( ... )
				end
				addIcon = LuaCCSprite:createWithSpriteFrameName("kuangnuTikect.png",timeIconClick)
				addIcon:setScale(0.7)
			elseif acVo.type == "zhenqinghuikui" then
				acIconUrl = "Icon_BG.png"
				local function timeIconClick( ... )
				end
				local addIconStr=""
				if acVo.version == 1 then
					addIconStr="huikui_reward1.png"
				elseif acVo.version == 2 then
					addIconStr="kuangnuTikect.png"
				elseif acVo.version ==3 then
					addIconStr ="yuandanIcon.png"
				elseif acVo.version ==4 then 
					addIconStr ="jingDongCard.png"
				elseif acVo.version ==5 then
					addIconStr ="kuangnuTikect.png"
				elseif acVo.version ==6 then
					addIconStr ="jingDongCard.png"
				end
				addIcon = LuaCCSprite:createWithSpriteFrameName(addIconStr,timeIconClick)
				addIcon:setScale(0.8)
			elseif acVo.type == "shengdanbaozang" then
				acIconUrl = "Icon_BG.png"
				local function timeIconClick( ... )
				end
				local changeIcon = "CandyBar.png"
				if G_isArab() == false and (acVo.version ==3 or acVo.version ==4) then
					changeIcon ="mysteriousArmsIcon.png"
				end
				addIcon = LuaCCSprite:createWithSpriteFrameName(changeIcon,timeIconClick)
				addIcon:setScale(0.4)
				if acVo.version ==3 or acVo.version ==4 then
					addIcon:setScale(0.8)
				end
			elseif acVo.type == "shengdankuanghuan" then
				acIconUrl = "ChristmasTreeIcon.png"
			elseif acVo.type == "yuandanxianli" then
				if G_getCurChoseLanguage() =="cn" or G_getCurChoseLanguage() =="tw" then
					acIconUrl = "yuandanIcon.png"
				else
					acIconUrl = "Icon_BG.png"
					local function timeIconClick( ... )
					end
					addIcon = LuaCCSprite:createWithSpriteFrameName("mainBtnGift.png",timeIconClick)
				end
			elseif acVo.type == "onlineReward" then
				acIconUrl = "Icon_novicePacks.png"
			elseif acVo.type == "tankjianianhua" then
				acIconUrl = "iconJianianhua.png"--"Icon_novicePacks.png"
			elseif acVo.type == "shuijinghuikui" then
				acIconUrl = "resourse_normal_gold.png"
			elseif acVo.type == "xinchunhongbao" then
				acIconUrl = "Icon_BG.png"
				local function timeIconClick( ... )
				end
                addIcon = LuaCCSprite:createWithSpriteFrameName("acBigGift.png",timeIconClick)
                if G_curPlatName()=="0" or G_curPlatName()=="21" or G_curPlatName()=="androidarab" then
                    addIcon = LuaCCSprite:createWithSpriteFrameName("acSmallGift.png",timeIconClick)
                end

				addIcon:setScale(0.5)
			elseif acVo.type == "taibumperweek" then
				acIconUrl = "resourse_normal_uranium.png"
			elseif acVo.type == "junshijiangtan" then
				acIconUrl = "serverWarPIcon.png"
			elseif acVo.type == "huoxianmingjianggai" then
				acIconUrl = "Icon_novicePacks.png"
				local award4 = acMingjiangVoApi:getAward(4)
				addIcon=heroVoApi:getHeroIcon(award4.key)
				addIcon:setScale(0.65)
			elseif acVo.type == "junzipaisong" then
				acIconUrl = "item_baoxiang_03.png"
			elseif acVo.type == "chongzhiyouli" then
				acIconUrl = "Icon_BG.png"
				local function timeIconClick( ... )
				end
				addIcon = LuaCCSprite:createWithSpriteFrameName("GoldImage.png",timeIconClick)
			elseif acVo.type == "songjiangling" then
				acIconUrl ="Icon_BG.png"
				local function timeIconClick( ... )
				end
				addIcon = LuaCCSprite:createWithSpriteFrameName("mainBtnGift.png",timeIconClick)	
				addIcon:setScale(0.8)
			elseif acVo.type == "battleRoad" then
			    acIconUrl = "TankLv3.png"			
			elseif acVo.type == "qixi" then
			    acIconUrl = "qixiIcon.png"
			elseif acVo.type =="yuedujiangling" then
                acIconUrl = "Icon_novicePacks.png"
				local award = acYueduHeroVoApi:getIconReward()
				addIcon=heroVoApi:getHeroIcon(award.key)
				addIcon:setScale(0.65)
			elseif acVo.type =="kafkagift" then
				acIconUrl ="Icon_BG.png"
				local function timeIconClick( ... )
				end
				local addIconStr="unKnowIcon.png"
				addIcon = LuaCCSprite:createWithSpriteFrameName(addIconStr,timeIconClick)
				addIcon:setScale(0.8)
			elseif acVo.type == "speedupdisc" then
				acIconUrl = "speedupDiscIcon.png"
			elseif acVo.type == "monthlysign" then
				acIconUrl = "monthlysignIcon.png"
			elseif acVo.type == "wanshengjiedazuozhan" then
				acIconUrl = "Icon_BG.png"
				addIcon = CCSprite:createWithSpriteFrameName("pumpkinC1.png")
				-- local version=acWanshengjiedazuozhanVoApi:getVersion()
				-- if version and version>1 then
				-- 	addIcon = CCSprite:createWithSpriteFrameName("pumpkinC1"..version..".png")
				-- end
				addIcon:setScale(0.6)
			elseif acVo.type =="zhanshuyantao" then
				acIconUrl = "Icon_BG.png"
				addIcon = CCSprite:createWithSpriteFrameName("serverWarTopMedal1.png")
				addIcon:setScale(0.8)
			elseif acVo.type == "searchEasterEgg" then
				acIconUrl = "searchEasterEggIcon.png"
			elseif acVo.type == "eastergift" then
				acIconUrl = "blueBg.png"
				if acVo.version and acVo.version ==1 then
					addIcon = CCSprite:createWithSpriteFrameName("easterGiftIcon_new.png")
				else
					addIcon = CCSprite:createWithSpriteFrameName("Icon_novicePacks.png")
				end
			elseif acVo.type == "hundredactive" then
				acIconUrl = "Icon_BG.png"
				local addIconStr="3KLOGO.png"
				addIcon = CCSprite:createWithSpriteFrameName(addIconStr)
				addIcon:setScale(0.35)
			elseif acVo.type =="rechargeFeedback" then
				acIconUrl = "Icon_BG.png"
				addIcon = CCSprite:createWithSpriteFrameName("rechargeFeedback_icon.png")
				addIcon:setScale(0.8)
			elseif acVo.type=="rechargebag" then
				acIconUrl ="can_gift_red_packets.png"
			elseif acVo.type=="benfuqianxian" then
				acIconUrl ="satellite.png"
			elseif acVo.type=="pjjnh" then
				acIconUrl = "Icon_BG.png"
				addIcon =CCSprite:createWithSpriteFrameName("icon_build.png")
				addIcon:setScale(0.78)
			elseif acVo.type=="yunshiyelian" then
				acIconUrl = "Icon_BG.png"
				addIcon =CCSprite:createWithSpriteFrameName("acysyl_img4.png")
				addIcon:setScale(0.3)
			elseif acVo.type == "twohero" then
				acIconUrl = "Icon_novicePacks.png"
				addIcon=heroVoApi:getHeroIcon(tostring(acHeroGiftVoApi:getFirstIcon( )))
				addIcon:setScale(0.65) 
			elseif acVo.type == "diancitanke" then 
				local aid,tankId = acDiancitankeVoApi:getTankID()
				local iconUrl = tankCfg[tankId].icon
				acIconUrl = iconUrl or "StormRocket.png"
			elseif acVo.type =="olympic" then
				acIconUrl = "olympicIcon.png"
			elseif acVo.type =="superEquipEvent" then
				acIconUrl = "superEquipEventIcon.png"
			elseif acVo.type=="mingjiangpeiyang" then
				acIconUrl="Icon_novicePacks.png"
				local mustgetHero=acMingjiangpeiyangVoApi:mustGetHero()
                local hid,heroProductOrder=acMingjiangpeiyangVoApi:getHidandheroProductOrder(mustgetHero)
                if hid and heroProductOrder then
					addIcon=heroVoApi:getHeroIcon(hid)
					addIcon:setScale(0.65)
                end
            elseif acVo.type=="midautumn" then
            	acIconUrl="blueBg.png"
				addIcon=CCSprite:createWithSpriteFrameName("acMidAutumn_icon.png")
			elseif acVo.type =="superEquipOff" then
				acIconUrl = "acsuperEquipOff_icon.png"
			elseif acVo.type =="double11" then
				acIconUrl ="Icon_BG.png"
				if acVo.version and acVo.version ==1 then
					addIcon=CCSprite:createWithSpriteFrameName("double11_icon_v1.png")
				else
					addIcon=CCSprite:createWithSpriteFrameName("double11_icon.png")
				end
				addIcon:setScale(0.8)
			elseif acVo.type =="anniversary" then
				acIconUrl = "Icon_BG.png"
				local addIconStr="anniversary_noOpenAward.png"
				addIcon = CCSprite:createWithSpriteFrameName(addIconStr)
				addIcon:setScale(0.7)
			elseif acVo.type == "halloween" then
				acIconUrl = "orangeBg.png"
				local function firstIconClick( ... )
				end
				addIcon = LuaCCSprite:createWithSpriteFrameName("sweet_4.png",firstIconClick)
			elseif acVo.type =="christmasfight" then
				acIconUrl ="Icon_BG.png"
				addIcon = CCSprite:createWithSpriteFrameName("hero_icon_133.png")
				addIcon:setScale(0.45)
			elseif acVo.type =="limitsequip" then
				acIconUrl = "orangeBg.png"
				local equipId = acSuperEquipLimitVoApi:getTargetAward()
				local addIconStr="superEquip_icon_"..equipId..".png"
				addIcon = CCSprite:createWithSpriteFrameName(addIconStr)
				addIcon:setScale(0.7)
			elseif acVo.type == "shengdanqianxi" then
				acIconUrl = "Icon_BG.png"
				addIcon=CCSprite:createWithSpriteFrameName("acChrisEve_award_icon.png")
				addIcon:setScale(0.5)
			elseif acVo.type=="openyear2024" then
				acIconUrl = "Icon_BG.png"
				local addIconStr="ac_kndj_icon.png"
				addIcon = CCSprite:createWithSpriteFrameName(addIconStr)
				addIcon:setScale(0.8)
			elseif acVo.type =="chunjiepansheng" then
				if acVo.version ~=nil and acVo.version==1 then
					acIconUrl ="acChunjiepansheng_icon.png"
				elseif acVo.version ~=nil and (acVo.version==6 or acVo.version==7) then
					acIconUrl = "Icon_BG.png"
					addIcon = CCSprite:createWithSpriteFrameName("acChunjiepansheng_icon2.png")
					addIcon:setScale(0.5)
				else
					acIconUrl = "Icon_BG.png"
					local addIconStr="giftBox.png"
					addIcon = CCSprite:createWithSpriteFrameName(addIconStr)
					addIcon:setScale(0.5)
				end
			elseif acVo.type == "newyeareva" then
				if acVo.version ~=nil and acVo.version==1 then
					acName = getlocal("activity_newyeareva_title")
					acIconUrl = "Icon_BG.png"
					addIcon = CCSprite:createWithSpriteFrameName("acNewYearsEve_icon.png")
					addIcon:setScale(0.8)
				else
					acName = getlocal("activity_newyeareva_title_v2")
					acIconUrl = "Icon_BG.png"
					addIcon = CCSprite:createWithSpriteFrameName("acNewYearsEve_icon_v2.png")
					addIcon:setScale(0.8)
				end
            elseif acVo.type=="leijixiaofei" then
				acIconUrl = "Icon_novicePacks.png"
            elseif acVo.type == "qxtw" then
            	acIconUrl = "orangeBg.png"
				local key=acQxtwVoApi:getGetKey(acVo.type)
				local equipCfg = superEquipVoApi:getEquipCfgById(key)
				local addIconStr="superEquip_icon_"..key..".png"
				addIcon = CCSprite:createWithSpriteFrameName(addIconStr)
				addIcon:setScale(0.6)
				if equipCfg.color==1 then
	                acIconUrl="greenBg.png"
	            elseif starNum ==2 then
	                acIconUrl="greenBg.png"
	            elseif starNum ==3 then
	                acIconUrl="blueBg.png"
	            elseif starNum ==4 then
	                acIconUrl="purpleBg.png"
	            elseif starNum ==5 then
	                acIconUrl="orangeBg.png"
	            end
			elseif acVo.type=="rechargeredbag" then
				acIconUrl = "Icon_BG.png"
				addIcon = CCSprite:createWithSpriteFrameName("icon_send_red_bag.png")
				addIcon:setScale(0.8)
			elseif acVo.type=="limitdiscount" then
				addIcon = CCSprite:createWithSpriteFrameName("tank1accessory_1.png")
				local addIcon2 = CCSprite:createWithSpriteFrameName("fragmentsuperscript.png")
				addIcon:addChild(addIcon2)
				addIcon2:setScale(1.2)
				addIcon2:setPosition(ccp(10,addIcon:getContentSize().height-10))
				acIconUrl="orangeBg.png"
				addIcon:setScale(0.8)
			elseif acVo.type=="seikoStoneShop" then
				local name,pic,desc,id,noUseIdx,eType,equipId,bgname=acSeikoStoneShopVoApi:getBuyItemInfo()
				acIconUrl =bgname
				addIcon=CCSprite:createWithSpriteFrameName(pic)
				-- addIcon:setScale(0.85)
			else
				local acData=activityAndNoteDialog2:getAcData(acVo.type)
				acIconUrl = acData.acIconUrl
				if acData.addIconStr then
					addIcon = CCSprite:createWithSpriteFrameName(acData.addIconStr)
					addIcon:setScale(acData.addIconScale)
				end
				if acData.addIcon then
					addIcon = acData.addIcon
					addIcon:setScale(acData.addIconScale)
				end
			end
			local acNameLabel=GetTTFLabelWrap(acName,24,CCSizeMake(backSprie:getContentSize().width - 200, 0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
			acNameLabel:setAnchorPoint(ccp(0,1))
			acNameLabel:setPosition(ccp(labelX+10, bgH - 20))
			acNameLabel:setColor(ccc3(240, 194, 33))
			backSprie:addChild(acNameLabel,5)
			local timeStr=""
            local textSize=24
			if acVo.type == "firstRecharge" then
				timeStr=getlocal("getRewardAnyRecharge")
                if G_getCurChoseLanguage()=="ru" or G_getCurChoseLanguage()=="de" then
                    textSize=20
                end
			elseif acVo.type == "growingPlan" then
				timeStr=getlocal("growingPlanTime")
            elseif acVo.type =="junshijiangtan" or acVo.type=="huoxianmingjianggai" then
                timeStr =activityVoApi:getActivityTimeStr(acVo.st,acVo.acEt-86400)
			elseif acVo.type =="germancard" then
				timeStr=getlocal("growingPlanTime")
			elseif acVo.type =="double112018" then
				timeStr =activityVoApi:getActivityTimeStr(acVo.st,acVo.acEt-24*3600)
			elseif acVo.type == "qcbs" then
				timeStr=activityVoApi:getActivityTimeStr(acVo.st,acVo.acEt)
				if acVo.appear == 2 then
					timeStr=activityVoApi:getActivityTimeStr(acVo.st,acVo.acEt - 86400)
				end
			else
				timeStr=activityVoApi:getActivityTimeStr(acVo.st,acVo.acEt)
			end
			local acTime=GetTTFLabelWrap(timeStr,textSize,CCSizeMake(350,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
			acTime:setAnchorPoint(ccp(0,0.5))
			acTime:setPosition(ccp(labelX+10, 40))
			backSprie:addChild(acTime,6)

			if acVo.type=="growingPlan" then
				addFlicker = true
			end
			if acVo and acVo.canRewardFlag == true then
				local flicker = self:getIconFlicker(menuItemDesc,0.8,0.8)
				flicker:setVisible(true)
			end
			isNew = activityVoApi:checkIfIsNew(acVo.type)
			activityVoApi:afterShowState(acVo)
		elseif self.selectedTabIndex==1 then
			local acVo=specialActivityVoApi:getSpecialTb()[idx + 1]
			local timeStr=""
            local timeSize=24
            local addFlickerFlag = false
            acIconUrl = acVo.iconPic
            acIconBgPic = acVo.iconBg
			if(acVo.key=="allianceDomainWar")then
				if allianceDomainVoApi:checkPromptForSign()==true then
	            	addFlickerFlag = true
	            end
				if allianceDomainVoApi:checkIsDomainWarStart()==true then
					addFlickerFlag = true
				elseif allianceDomainVoApi:getDomainWarStatus()==4 then
					if allianceDomainVoApi:checkDomainWarAllianceReward()==true then
						isNew = true
						isNewNum = isNewNum + 1
					end
					if allianceDomainVoApi:checkDomainWarPersonReward()==true then
						isNew = true
						isNewNum = isNewNum + 1
					end
				end
			elseif (acVo.key=="resourceWar") then
				if resourcesWarVoApi and resourcesWarVoApi:isShowTips()==true then
					addFlickerFlag = true
					self.specialActivityFlickerNum = self.specialActivityFlickerNum + 1
				end
			elseif (acVo.key=="serverCompetition") then
				if serverCompetitionVoApi:checkFlicker()==true then
					addFlickerFlag = true
					self.specialActivityFlickerNum = self.specialActivityFlickerNum + 1
				end
			elseif (acVo.key=="peakArena") then
				if peakArenaVoApi:checkFlicker()==true then
					addFlickerFlag = true
					self.specialActivityFlickerNum = self.specialActivityFlickerNum + 1
				end
				isNewNum = isNewNum + peakArenaVoApi:getRedPointNum()
				if isNewNum>0 then
					isNew = true
				end
			elseif (acVo.key=="ybtz") then
				if ybtzVoApi:checkHasMR() == true then
					addFlickerFlag = true
					self.specialActivityFlickerNum = self.specialActivityFlickerNum + 1
				end
			end
			if addFlickerFlag then
				local flicker = self:getIconFlicker(menuItemDesc,0.8,0.8)
				flicker:setVisible(true)
			end
			G_addScale9Sp(cell, ccp(0,0), "ac_newCellBkg2.png", CCRect(15, 15, 1, 1), CCSizeMake(G_SW-20, bgH), {anchorCcp=ccp(0,0), childNum=1} )
			backSprie = LuaCCScale9Sprite:createWithSpriteFrameName("ac_newCellBkg.png",CCRect(340, 15, 1, 1),cellClick)
			backSprie:setContentSize(CCSizeMake(G_VisibleSizeWidth - 20, bgH))
			backSprie:setAnchorPoint(ccp(0,0))
			backSprie:setTouchPriority(-(self.layerNum-1)*20-2)
			cell:addChild(backSprie,1)
			backSpriteCenterY = backSprie:getContentSize().height/2
			menuDesc:setPosition(ccp(backSprie:getContentSize().width - 35, backSpriteCenterY))
			local addWs=200
			local addWs2=400
			local acNameLabel=GetTTFLabelWrap(acVo.name,24,CCSizeMake(backSprie:getContentSize().width - addWs, 0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
			acNameLabel:setAnchorPoint(ccp(0,1))
			acNameLabel:setPosition(ccp(labelX+5, bgH - 20))
			acNameLabel:setColor(ccc3(240, 194, 33))
			backSprie:addChild(acNameLabel,5)
			if timeStr then
				local acTime=GetTTFLabelWrap(acVo.time,timeSize,CCSizeMake(addWs2,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
				acTime:setAnchorPoint(ccp(0,0.5))
				acTime:setPosition(ccp(labelX+5, 40))
				backSprie:addChild(acTime,6)
			end
		elseif self.selectedTabIndex==2 then
			local acVo=dailyActivityVoApi:getAllActivity()[idx + 1]
			local timeStr=""
            local timeSize=24
            local addFlickerFlag = acVo:canReward()
            print(acVo.type,".......a..x..x.xx.x.")
			if(acVo.type=="rpShop")then
				acName=getlocal("rpshop_title")
				acIconUrl = "Icon_BG.png"
				addIcon = CCSprite:createWithSpriteFrameName("rpCoin.png")
				addIcon:setScale(0.5)
				timeStr=getlocal("serverwar_opentime",{getlocal("rpshop_openTime")})
                if G_getCurChoseLanguage()=="ru" then
                    timeSize=20
                end
			-- elseif acVo.type=="drew1" then
			-- 	acName=getlocal("receivereward_title")
			-- 	acIconUrl = "Icon_BG.png"
			-- 	addIcon = CCSprite:createWithSpriteFrameName("energyIcon.png")
			-- 	addIcon:setScale(2)
			-- 	timeStr=receivereward1VoApi:getTimeStr()
				
			-- elseif (acVo.type=="drew2") then
			-- 	acName=getlocal("receivereward_title")
			-- 	acIconUrl = "Icon_BG.png"
			-- 	addIcon = CCSprite:createWithSpriteFrameName("energyIcon.png")
			-- 	addIcon:setScale(2)
			-- 	timeStr=receivereward2VoApi:getTimeStr()
			elseif (acVo.type=="drew") then
				acName=getlocal("receivereward_title")
				acIconUrl = "Icon_BG.png"
				addIcon = CCSprite:createWithSpriteFrameName("energyIcon.png")
				addIcon:setScale(2)
				timeStr=receiverewardVoApi:getTimeStr()
				addFlickerFlag = false
			elseif(acVo.type=="dailychoice")then
				acName=getlocal("dailyAnswer_title")
				acIconUrl = "mainBtnHelp.png"
				local time1 = string.format("%02d:%02d",acVo.st[1],acVo.st[2])
				local time2 = string.format("%02d:%02d",acVo.et[1],acVo.et[2])
				timeStr = string.format("%s~%s",time1,time2)
			elseif(acVo.type=="dnews")then
				CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/activeCommonImage1.plist")
				acName=getlocal("dailyNews_title")
				acIconUrl = "dailyNews_icon.png"
				timeStr=dailyActivityVoApi:getTimeStr()
			elseif(acVo.type=="pFreeGift")then
				acName=getlocal("publicNumber_freeGift")
				acIconUrl = "Icon_BG.png"
				addIcon = CCSprite:createWithSpriteFrameName("serverWarTopMedal1.png")
				addIcon:setScale(0.8)
				timeStr=nil
			elseif(acVo.type=="allianceDomainWar")then
				acName=getlocal("allianceDomain_war")
				acIconUrl = "Icon_BG.png"
				addIcon = CCSprite:createWithSpriteFrameName("allianceDomainIcon.png")
				addIcon:setScale(0.8)
				timeStr=allianceDomainVoApi:getOpenTimeStr()
				if allianceDomainVoApi:checkPromptForSign()==true then
					addFlickerFlag = true
				end
				if allianceDomainVoApi:checkIsDomainWarStart()==true then
					addFlickerFlag = true
				elseif allianceDomainVoApi:getDomainWarStatus()==4 then
					if allianceDomainVoApi:checkDomainWarAllianceReward()==true then
						isNew = true
						isNewNum = isNewNum + 1
					end
					if allianceDomainVoApi:checkDomainWarPersonReward()==true then
						isNew = true
						isNewNum = isNewNum + 1
					end
				end
			elseif acVo.type == "repairShipDis" then
				acName = getlocal("repairShipDis_title")
				acIconUrl = "repairShipDisIcon.png"
				timeStr = repairShipDisVoApi:getTimeStr()
			elseif acVo.type == "ttjj" then
				acName = getlocal("activity_ttjj_title")
				acIconUrl = "ac_ttjj_icon.png"
				timeStr = acTtjjVoApi:getTimeStr()
			elseif(acVo.type=="fleetgo")then
				acName=getlocal("fleet_go_title")
				acIconUrl = "Icon_BG.png"
				addIcon = CCSprite:createWithSpriteFrameName("fleetgo_icon.png")
				addIcon:setScale(0.8)
				timeStr=nil
			elseif(acVo.type=="xxl")then
				CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
		        CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
		        spriteController:addPlist("public/xxl/xxlPublic.plist")
			    spriteController:addTexture("public/xxl/xxlPublic.png")
		        CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
		        CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
				acName=getlocal("xxl_name")
				acIconUrl = "Icon_BG.png"
				addIcon = CCSprite:createWithSpriteFrameName("xxl_icon.png")
				addIcon:setScale(0.8)
				timeStr = xxlVoApi:getTime()
			elseif(acVo.type=="miniGame")then
				acName=getlocal("miniGame_title")
				acIconUrl = "blueBg.png"
				addIcon = CCSprite:createWithSpriteFrameName("miniGame_icon.png")
				timeStr=nil
			elseif(acVo.type=="weChatPublic")then
				acName=getlocal("acWeChatPublic_title")
				acIconUrl = "blueBg.png"
				addIcon = CCSprite:createWithSpriteFrameName("acWeChatPublic_icon.png")
				timeStr=nil
			elseif(acVo.type=="nhsc")then
				-- dailyActivityVoApi:addOrRemvoeIcon(1)
				acIconUrl = "acNhsc_icon.png"
				acName=getlocal("activity_v".. acVo.appear .. "_nhsc_title")
				timeStr=nil
			elseif(acVo.type=="vipshop2")then
				acIconUrl = "Icon_BG.png"
				addIcon = CCSprite:createWithSpriteFrameName("vipshop2_enterIcon.png")
				if addIcon == nil then
					addIcon = CCSprite:createWithSpriteFrameName("BlackBg.png")
				end
				addIcon:setScale(0.8)
				-- acIconUrl = "vipshop2_enterIcon.png"
				acName=getlocal("vipShop2_title")
				timeStr=nil
			elseif(acVo.type=="recruit")then
				-- dailyActivityVoApi:addOrRemvoeIcon(1)
				acIconUrl = "blueBg.png"
				addIcon = CCSprite:createWithSpriteFrameName("ac_recruit_icon.png")
				acName=getlocal("activity_recruit_title")
				timeStr=nil
			elseif(acVo.type=="dybjj")then
				dailyActivityVoApi:addOrRemvoeIcon(1)
				acIconUrl = "blueBg.png"
				addIcon = CCSprite:createWithSpriteFrameName("ac_dybjj_icon.png")
				acName=getlocal("activity_dybjj_title")
				timeStr=nil
			elseif(acVo.type=="gpsj")then
				dailyActivityVoApi:addOrRemvoeIcon(1)
				acIconUrl = "blueBg.png"
				addIcon = CCSprite:createWithSpriteFrameName("ac_gpsj_icon.png")
				acName=getlocal("activity_gpsj_title")
				timeStr=nil
			elseif (acVo.type=="signTotal") then
				dailyActivityVoApi:addOrRemvoeIcon(1)
				acIconUrl = "orangeBg.png" 
				addIcon = CCSprite:createWithSpriteFrameName("signTotal_icon.png")
				acName=getlocal("signBtn")
				timeStr=nil
			end
            if(acVo.type=="boss")then
				acName=getlocal("BossBattle_title")
				acIconUrl = "bossIcon.png"
                if acVo.st and acVo.et then
                    --local startTime,endTime =BossBattleVoApi:getBossOpenTime()
                  timeStr=getlocal("activity_time",{G_getTimeStr(acVo.st-G_getWeeTs(acVo.st)), G_getTimeStr(acVo.et-G_getWeeTs(acVo.et))})
                else
                    timeStr=""
                end
                if BossBattleVoApi:checkShopOpen()==true then
                	addFlickerFlag = true
                end
			end
			if addFlickerFlag then
				local flicker = self:getIconFlicker(menuItemDesc,0.8,0.8)
				flicker:setVisible(true)
			end
			G_addScale9Sp(cell, ccp(0,0), "ac_newCellBkg2.png", CCRect(15, 15, 1, 1), CCSizeMake(G_SW-20, bgH), {anchorCcp=ccp(0,0), childNum=1} )
			backSprie = LuaCCScale9Sprite:createWithSpriteFrameName("ac_newCellBkg.png",CCRect(340, 15, 1, 1),cellClick)
			backSprie:setContentSize(CCSizeMake(G_VisibleSizeWidth - 20, bgH))
			backSprie:setAnchorPoint(ccp(0,0))
			backSprie:setTouchPriority(-(self.layerNum-1)*20-2)
			cell:addChild(backSprie,1)
			backSpriteCenterY = backSprie:getContentSize().height/2
			menuDesc:setPosition(ccp(backSprie:getContentSize().width - 35, backSpriteCenterY))

			local addWs=200
			local addWs2=400
			-- if (acVo.type=="drew1" or acVo.type=="drew2") and G_getCurChoseLanguage()=="ar" then
			-- 	addWs=350
			-- 	addWs2=250
			-- end

			if acVo.type=="drew" and G_getCurChoseLanguage()=="ar" then
				addWs=350
				addWs2=250
			end

			local acNameLabel=GetTTFLabelWrap(acName,24,CCSizeMake(backSprie:getContentSize().width - addWs, 0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
			acNameLabel:setAnchorPoint(ccp(0,1))
			acNameLabel:setPosition(ccp(labelX+5, bgH - 20))
			acNameLabel:setColor(ccc3(240, 194, 33))
			backSprie:addChild(acNameLabel,5)
			if timeStr then
				local acTime=GetTTFLabelWrap(timeStr,timeSize,CCSizeMake(addWs2,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
				acTime:setAnchorPoint(ccp(0,0.5))
				acTime:setPosition(ccp(labelX+5, 40))
				backSprie:addChild(acTime,6)
			end

			-- if acVo.type=="drew1" then
			-- 	self.menuItemDesc1=menuItemDesc
			-- end

			-- if acVo.type=="drew2" then
			-- 	self.menuItemDesc2=menuItemDesc
			-- end

			if acVo.type=="drew" then
				self.menuItemDesc=menuItemDesc
				self.drewRectFlicker = G_addRectFlicker(backSprie,2.2,0.95,nil,2,{pos=ccp(G_getW(backSprie) - 35 - 81, backSpriteCenterY)})
				self.drewRectFlicker:setVisible(false)
			end

			acVo.stateChanged = false
		elseif self.selectedTabIndex==3 then
			-- 新闻
			local note = noteVoApi:getAllNote()[idx + 1]
			acIconUrl = "acAndNote.png"
			-- if note.read == true then
			-- 	isNew = false
			-- 	backSprie = LuaCCScale9Sprite:createWithSpriteFrameName("panelItemBg.png",CCRect(20, 20, 10, 10),cellClick)
			-- else
			-- 	isNew = true
			-- 	backSprie = LuaCCScale9Sprite:createWithSpriteFrameName("letterBgNoRead.png",CCRect(20, 20, 10, 10),cellClick)
			-- end
			G_addScale9Sp(cell, ccp(0,0), "ac_newCellBkg2.png", CCRect(15, 15, 1, 1), CCSizeMake(G_SW-20, bgH), {anchorCcp=ccp(0,0), childNum=1} )
			backSprie = LuaCCScale9Sprite:createWithSpriteFrameName("ac_newCellBkg.png",CCRect(340, 15, 1, 1),cellClick)
			backSprie:setContentSize(CCSizeMake(G_VisibleSizeWidth - 20, bgH))
			backSprie:setAnchorPoint(ccp(0,0))
			backSprie:setTouchPriority(-(self.layerNum-1)*20-2)
			cell:addChild(backSprie,1)
			backSpriteCenterY = backSprie:getContentSize().height/2
			menuDesc:setPosition(ccp(backSprie:getContentSize().width - 35, backSpriteCenterY))

			local titleStr = G_getMsgByLanguage(note.title)
			local noteTitle = GetTTFLabelWrap(titleStr,24,CCSizeMake(backSprie:getContentSize().width - 180, 60),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
			noteTitle:setAnchorPoint(ccp(0,1))
			noteTitle:setColor(ccc3(240, 194, 33))
			noteTitle:setPosition(ccp(labelX, bgH - 20))
			backSprie:addChild(noteTitle,5)

			local dateLabel = GetTTFLabel(G_getDataTimeStr(note.st,true),24)
			dateLabel:setAnchorPoint(ccp(0,0))
			dateLabel:setPosition(ccp(labelX, 30))
			backSprie:addChild(dateLabel,6)
		end

		local acIcon = CCSprite:createWithSpriteFrameName(acIconUrl)
		acIcon:setScale(100 / acIcon:getContentSize().width)
		if addFlicker == true then
			local rectFlicker=G_addRectFlicker(acIcon, 1.3, 1.3)
			rectFlicker:setVisible(true)
		end
		if addIcon ~= nil then
			addIcon:setPosition(getCenterPoint(acIcon))
			acIcon:addChild(addIcon,1)
		end
		acIcon:setPosition(ccp(70, backSpriteCenterY))
		backSprie:addChild(acIcon,4)
    	
		if acIconBgPic then
			local acIconBgPicSp = CCSprite:createWithSpriteFrameName(acIconBgPic)
			acIconBgPicSp:setPosition(acIcon:getPositionX(),acIcon:getPositionY())
			backSprie:addChild(acIconBgPicSp,3)
		end

    	if isNew == true then
			local numHeight=25
			local iconWidth=36
			local iconHeight=36
			local newsNumStr = "1"
			if isNewNum>0 then 
				newsNumStr = isNewNum
			end
			local newsNumLabel = GetTTFLabel(newsNumStr,numHeight)
			local capInSet1 = CCRect(17, 17, 1, 1)
			local function touchClick()
			end
			local newsIcon =LuaCCScale9Sprite:createWithSpriteFrameName("NumBg.png",capInSet1,touchClick)
			if newsNumLabel:getContentSize().width+10>iconWidth then
				iconWidth=newsNumLabel:getContentSize().width+10
			end
			newsIcon:setContentSize(CCSizeMake(iconWidth,iconHeight))
			newsIcon:ignoreAnchorPointForPosition(false)
			newsIcon:setAnchorPoint(CCPointMake(0.5,0.5))
			newsIcon:setPosition(ccp(20,bgH - iconHeight/2 - 10))
			newsIcon:addChild(newsNumLabel,1)
			newsNumLabel:setPosition(getCenterPoint(newsIcon))
            newsNumLabel:setColor(G_ColorWhite)
			backSprie:addChild(newsIcon,6)
		end

		backSprie:addChild(menuDesc,1)
		return cell
	elseif fn=="ccTouchBegan" then
		self.isMoved=false
		return true
	elseif fn=="ccTouchMoved" then
		self.isMoved=true
	elseif fn=="ccTouchEnded" then
	end
end

--点击tab页签 idx:索引
function activityAndNoteDialog:tabClick(idx)
    if newGuidMgr:isNewGuiding()==true then
        do
          return
        end
    end
    PlayEffect(audioCfg.mouseClick)
    if idx~=1 then
    	self.menuItemFlag1=false
    	self.menuItemFlag2=false
		self.menuItemFlag=false

    end
    for k,v in pairs(self.allTabs) do
    	local tabBtnLabel=tolua.cast(v:getChildByTag(31),"CCLabelTTF")
      if v:getTag()==idx then
        v:setEnabled(false)
        self.selectedTabIndex=idx

        self:getDataByType(idx+1)

        if tabBtnLabel then
        	tabBtnLabel:setColor(G_ColorWhite)
        end
      else
        v:setEnabled(true)
        if tabBtnLabel then
        	tabBtnLabel:setColor(ccc3(160,140,105))
        end
      end
    end
end

function activityAndNoteDialog:openDialogByType(type,layerNum)
	local acVo = activityVoApi:getActivityVo(type)
	if acVo == nil then
		print("openDialogByType怎么会是空的呢？")
		do
		 return
		end
	end

	-- 加载活动所需图片资源
	activityAndNoteDialog2:loadPlist(acVo.type)

	local tabTb = {} -- 切换页签
	local acTitle -- 活动标题
	local tabInitIndex = nil -- 初始标签
				if acVo.type == "firstRecharge" then
				self.openDialog = acFirstRechargeDialog:new()
				self.openDialog:initVo(acVo)
				acTitle = getlocal("firstRechargeReward")
			elseif acVo.type == "discount" then
				if acVo.version ~=nil and (acVo.version==2 or acVo.version==3) then
					acTitle = getlocal("activity_BlackFriday_title")
				elseif acVo.version ~=nil and acVo.version==4 then
					acTitle = getlocal("activity_discount_title3_new")
				elseif acVo.version ~=nil and (acVo.version==5 or acVo.version==6) then
					acTitle = getlocal("activity_discount_title6")
				else
					acTitle = getlocal("activity_discount_title")
				end
				self.openDialog =  acDiscountDialog:new()
				self.openDialog:initVo(acVo)

			elseif acVo.type == "moscowGambling" then
				self.openDialog =  lotteryDialog:new()
				acTitle = getlocal("activity")
			elseif acVo.type =="moscowGamblingGai" then
				if acVo.version ==nil or acVo.version ==1 or acVo.version ==4 then
                    if acVo.st >1439481599 then
                        acTitle =getlocal("activity_moscowGamblingNew_title")
                    else
                        acTitle =getlocal("activity_moscowGambling_title")
                    end

				elseif acVo.version ==2 or acVo.version ==5 then
					acTitle = getlocal("activity_monsterComeback_title")
				elseif acVo.version ==3 or acVo.version ==6 then
					acTitle = getlocal("activity_kuangnuzhishi_title")
				end
				self.openDialog = moscowGamblingGaiDialog:new()

			elseif acVo.type == "fbReward" then
				tabTb = {getlocal("activity_des_title"), getlocal("mainRank")}
				self.openDialog = acFbRewardDialog:new(layerNum)
				local dialog=self.openDialog:init("panelBg.png",true,CCSizeMake(600,900),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),tabTb,nil,nil,getlocal("activity"),true,layerNum)
				self.openDialog:tabClick(0)
				sceneGame:addChild(dialog,layerNum)
				do return end
			elseif acVo.type == "dayRechargeForEquip" then
				self.openDialog = acDayRechargeForEquipDialog:new(layerNum)
				local dayReDialog = self.openDialog:init("panelBg.png",true,CCSizeMake(600,900),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,nil,nil,getlocal("activity_dayRechargeForEquip_title"),true,layerNum)
				sceneGame:addChild(dayReDialog,layerNum)
				do return end
			elseif acVo.type == "fightRank" then
				tabTb = {getlocal("activity_des_title"), getlocal("mainRank")}
				self.openDialog = acFightRankDialog:new(layerNum)
				local fightRDialog = self.openDialog:init("panelBg.png",true,CCSizeMake(600,900),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),tabTb,nil,nil,getlocal("activity_fightRank_title"),true,layerNum)
				self.openDialog:tabClick(0)
				sceneGame:addChild(fightRDialog,layerNum)
				do return end
			elseif acVo.type == "baseLeveling" then
				self.openDialog = acBaseLevelingDialog:new(layerNum)
				local levelDialog = self.openDialog:init("panelBg.png",true,CCSizeMake(600,900),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,nil,nil,getlocal("activity_baseLeveling_title"),true,layerNum)
				sceneGame:addChild(levelDialog,layerNum)
				do return end
			elseif acVo.type == "bindbaseLeveling" then
				self.openDialog = acBind_BaseLevelingDialog:new(layerNum)
				local levelDialog = self.openDialog:init("panelBg.png",true,CCSizeMake(600,900),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,nil,nil,getlocal("activity_bindbaseLeveling_title"),true,layerNum)
				sceneGame:addChild(levelDialog,layerNum)
				do return end
			elseif acVo.type == "wheelFortune" then
				--tabTb = {getlocal("activity_wheelFortune_subTitle_1"),getlocal("activity_wheelFortune_subTitle_2"),getlocal("activity_wheelFortune_subTitle_3")}
				tabTb = {getlocal("activity_wheelFortune_subTitle_1"),getlocal("activity_wheelFortune_subTitle_2")}
				local td=acRouletteDialog:new(layerNum)
				self.openDialog = td
				local dialog=td:init("panelBg.png",true,CCSizeMake(600,900),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),tabTb,nil,nil,getlocal("activity_wheelFortune_title"),true,layerNum)
				-- td:tabClick(0)
				sceneGame:addChild(dialog,layerNum)
				do return end
			elseif acVo.type == "allianceLevel" then
				tabTb = {getlocal("activity_des_title"), getlocal("mainRank")}
				self.openDialog = acAllianceLevelDialog:new(layerNum)
				local allianceLevelDialog = self.openDialog:init("panelBg.png",true,CCSizeMake(600,900),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),tabTb,nil,nil,getlocal("activity_allianceLevel_title"),true,layerNum)
				self.openDialog:tabClick(0)
				sceneGame:addChild(allianceLevelDialog,layerNum)
				do return end
			elseif acVo.type == "allianceFight" then
				tabTb = {getlocal("activity_des_title"), getlocal("mainRank")}
				self.openDialog = acAllianceFightDialog:new(layerNum)
				local allianceFightDialog = self.openDialog:init("panelBg.png",true,CCSizeMake(600,900),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),tabTb,nil,nil,getlocal("activity_allianceFight_title"),true,layerNum)
				self.openDialog:tabClick(0)
				sceneGame:addChild(allianceFightDialog,layerNum)
				do return end
			elseif acVo.type == "personalHonor" then
				tabTb = {getlocal("activity_des_title"), getlocal("mainRank")}
				self.openDialog = acPersonalHonorDialog:new(layerNum)
				local personalHonorDialog = self.openDialog:init("panelBg.png",true,CCSizeMake(600,900),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),tabTb,nil,nil,getlocal("activity_personalHonor_title"),true,layerNum)
				self.openDialog:tabClick(0)
				sceneGame:addChild(personalHonorDialog,layerNum)
				do return end
			elseif acVo.type == "personalCheckPoint" then
				tabTb = {getlocal("activity_des_title"), getlocal("mainRank")}
				self.openDialog = acPersonalCheckPointDialog:new(layerNum)
				local personalCheckPointDialog = self.openDialog:init("panelBg.png",true,CCSizeMake(600,900),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),tabTb,nil,nil,getlocal("activity_personalCheckPoint_title"),true,layerNum)
				self.openDialog:tabClick(0)
				sceneGame:addChild(personalCheckPointDialog,layerNum)
				do return end
			elseif acVo.type == "crystalHarvest" then
				local vrd=acCrystalYieldDialog:new()
				local vd = vrd:init(layerNum)
				do return end
			elseif acVo.type == "equipSearch" then
				acEquipSearchVoApi:setFlag(2,-1)
				local version = acEquipSearchVoApi:getVersion()
				if (version and version > 1) or G_isKakao() == true then
					acTitle = getlocal("activity_equipSearch_titleForKo")
                    tabTb = {getlocal("activity_equipSearch_subTitle_1"),getlocal("mainRank")}
				    self.openDialog = acEquipSearchDialogForKo:new(layerNum)
				else
					tabTb = {getlocal("activity_equipSearch_subTitle_1"), getlocal("mainRank")}
					self.openDialog = acEquipSearchDialog:new(layerNum)
			    end
				
				-- local equipSearchDialog = self.openDialog:init("panelBg.png",true,CCSizeMake(600,900),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),tabTb,nil,nil,getlocal("activity_equipSearch_title"),true,layerNum)
				-- self.openDialog:tabClick(0)
				-- sceneGame:addChild(equipSearchDialog,layerNum)
				-- do return end
			elseif acVo.type == "rechargeRebate" then
				tabTb = {}
				self.openDialog = acRechargeRebateDialog:new(layerNum)
				local dialog=self.openDialog:init("panelBg.png",true,CCSizeMake(600,900),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),tabTb,nil,nil,getlocal("activity_rechargeRebate_title"),true,layerNum)
				sceneGame:addChild(dialog,layerNum)
				do return end
            elseif acVo.type == "customRechargeRebate" then
				self.openDialog = acCustomRechargeRebateDialog:new(layerNum)
			elseif acVo.type == "monsterComeback" then
				self.openDialog = acMonsterComebackDialog:new(layerNum)
				local monsterComebackDialog = self.openDialog:init("panelBg.png",true,CCSizeMake(600,900),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,nil,nil,getlocal("activity_monsterComeback_title"),true,layerNum)
				sceneGame:addChild(monsterComebackDialog,layerNum)
				do return end
			elseif acVo.type=="growingPlan" then
				self.openDialog = acGrowingPlanDialog:new()
				local vd = self.openDialog:init("panelBg.png",true,CCSizeMake(768,800),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),{},nil,nil,getlocal("activity_growingPlan_title"),true,layerNum);
				sceneGame:addChild(vd,layerNum)
				do return end
			elseif acVo.type=="harvestDay" then
				self.openDialog = acHarvestDayDialog:new()
				local vd = self.openDialog:init("panelBg.png",true,CCSizeMake(768,800),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),{},nil,nil,getlocal("activity_harvestDay_title"),true,layerNum);
				sceneGame:addChild(vd,layerNum)
				do return end
			elseif acVo.type=="oldUserReturn" then
				self.openDialog = acReturnDialog:new()
				local vd = self.openDialog:init("panelBg.png",true,CCSizeMake(768,800),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),{getlocal("activity_oldUserReturn_tab1"),getlocal("activity_oldUserReturn_stay"),""},nil,nil,getlocal("activity_oldUserReturn_title"),true,layerNum);
				sceneGame:addChild(vd,layerNum)
				do return end
			elseif acVo.type=="accessoryEvolution" then
				self.openDialog = acAccessoryUpgradeDialog:new(self,layerNum)
				local vd = self.openDialog:init("panelBg.png",true,CCSizeMake(768,800),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),{},nil,nil,getlocal("activity_accessoryEvolution_title"),true,layerNum);
				sceneGame:addChild(vd,layerNum)
				do return end
			elseif acVo.type=="accessoryFight" then
				self.openDialog = acAccessoryFightDialog:new(self,layerNum)
				local vd = self.openDialog:init("panelBg.png",true,CCSizeMake(768,800),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),{},nil,nil,getlocal("activity_accessoryFight_title"),true,layerNum);
				sceneGame:addChild(vd,layerNum)
				do return end
			elseif acVo.type=="allianceDonate" then
				self.openDialog = acAllianceDonateDialog:new()
				local vd = self.openDialog:init("panelBg.png",true,CCSizeMake(768,800),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),{getlocal("alliance_info_Introduction"),getlocal("mainRank")},nil,nil,getlocal("activity_allianceDonate_title"),true,layerNum);
				sceneGame:addChild(vd,layerNum)
				do return end
			elseif acVo.type == "equipSearchII" then
				acEquipSearchIIVoApi:setFlag(2,-1)
				tabTb = {getlocal("activity_equipSearch_subTitle_1"), getlocal("mainRank")}
				if acVo.version and (acVo.version ==4 or acVo.version ==2 or acVo.version==5) then
					acTitle = getlocal("activity_equipSearchIII_title")
				elseif acVo.version and ( acVo.version ==3 or acVo.version ==1) then
					acTitle = getlocal("activity_"..acVo.type.."_title")
				end
				if acVo.version ==3 then
					self.openDialog = acTreasureOfKafukaDialog:new(layerNum)
				elseif acVo.version ==4 then
					self.openDialog = acKafukabaozangDialog:new(layerNum)
				else
					--self.openDialog = acEquipSearchIIDialog:new(layerNum)
					if G_isKakao() == true then
	                    tabTb = {getlocal("activity_equipSearch_subTitle_1"),getlocal("mainRank"),getlocal("award")}
					    self.openDialog = acEquipSearchDialogIIForKo:new(layerNum)
					else
						tabTb = {getlocal("activity_equipSearch_subTitle_1"), getlocal("mainRank")}
						self.openDialog = acEquipSearchIIDialog:new(layerNum)
				    end
				end
				local equipSearchDialog = self.openDialog:init("panelBg.png",true,CCSizeMake(600,900),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),tabTb,nil,nil,acTitle,true,layerNum)
				self.openDialog:tabClick(0)
				sceneGame:addChild(equipSearchDialog,layerNum)
				do return end
			elseif acVo.type=="rechargeDouble" then
				self.openDialog = acRechargeDoubleDialog:new()
				local vd = self.openDialog:init("panelBg.png",true,CCSizeMake(768,800),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),{},nil,nil,getlocal("activity_rechargeDouble_title"),true,layerNum);
				sceneGame:addChild(vd,layerNum)
				do return end
			elseif acVo.type=="rechargeFight" then
				self.openDialog = acRechargeFightDialog:new()
				local vd = self.openDialog:init("panelBg.png",true,CCSizeMake(768,800),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),{},nil,nil,getlocal("activity_rechargeFight_title"),true,layerNum);
				sceneGame:addChild(vd,layerNum)
				do return end
			elseif acVo.type=="vipRight" then
				self.openDialog = acVipRightDialog:new()
				local vd = self.openDialog:init("panelBg.png",true,CCSizeMake(768,800),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),{},nil,nil,getlocal("activity_vipRight_title"),true,layerNum);
				sceneGame:addChild(vd,layerNum)
				do return end
			elseif acVo.type=="heartOfIron" then
				self.openDialog = acHeartOfIronDialog:new()
				local vd = self.openDialog:init("panelBg.png",true,CCSizeMake(768,800),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),{},nil,nil,getlocal("activity_heartOfIron_title"),true,layerNum);
				sceneGame:addChild(vd,layerNum)
				do return end    
			elseif acVo.type=="userFund" then
				self.openDialog = acUserFundDialog:new(layerNum)
				tabTb = {getlocal("activity_userFund_subTitle_1"), getlocal("activity_userFund_subTitle_2")}
				local vd = self.openDialog:init("panelBg.png",true,CCSizeMake(768,800),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),tabTb,nil,nil,getlocal("activity_userFund_title"),true,layerNum);
				sceneGame:addChild(vd,layerNum)
				do return end
			elseif acVo.type=="tendayslogin" then
				self.openDialog = acTenDaysLoginDialog:new(layerNum)
				tabTb = {}
				local vd = self.openDialog:init("panelBg.png",true,CCSizeMake(768,800),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),tabTb,nil,nil,getlocal("activity_tendayslogin_title"),true,layerNum);
				sceneGame:addChild(vd,layerNum)
				do return end
			elseif acVo.type=="vipAction" then
				self.openDialog = acVipActionDialog:new(layerNum)
				tabTb = {}
				local vd = self.openDialog:init("panelBg.png",true,CCSizeMake(768,800),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),tabTb,nil,nil,getlocal("activity_vipAction_title"),true,layerNum);
				sceneGame:addChild(vd,layerNum)
				do return end
			elseif acVo.type=="investPlan" then
				self.openDialog = acInvestPlanDialog:new(layerNum)
				tabTb = {}
				local vd = self.openDialog:init("panelBg.png",true,CCSizeMake(768,800),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),tabTb,nil,nil,getlocal("activity_investPlan_title"),true,layerNum);
				sceneGame:addChild(vd,layerNum)
				do return end      
			elseif acVo.type == "hardGetRich" then
				local dd = acHardGetRichDialog:new(self,layerNum)
				local tbArr={getlocal("activity_getRich_title1"),getlocal("activity_getRich_title2")}
				local vd = dd:init("panelBg.png",true,CCSizeMake(768,800),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),tbArr,nil,nil,getlocal("activity_hardGetRich_title"),true,layerNum);
				sceneGame:addChild(vd,layerNum)
				do return end
			elseif acVo.type == "wheelFortune4" then
				tabTb = {getlocal("activity_wheelFortune4_subTitle_1"),getlocal("activity_wheelFortune4_subTitle_2")}
				self.openDialog=acRoulette4Dialog:new(layerNum)
			elseif acVo.type == "wheelFortune2" then
				if G_isKakao() == true then
					acTitle = getlocal("activity_wheelFortune2_titleForKo")
				end
				self.openDialog = acRoulette2Dialog:new(self,layerNum)
				tabTb={getlocal("activity_wheelFortune_subTitle_1"),getlocal("activity_wheelFortune2_subTitle_3"),getlocal("activity_wheelFortune_subTitle_2")}
			elseif acVo.type == "wheelFortune3" then
				self.openDialog = acRoulette3Dialog:new(self,layerNum)
				tabTb={getlocal("activity_wheelFortune_subTitle_1"),getlocal("activity_wheelFortune_subTitle_2")}
			elseif acVo.type == "armsRace" then
				self.openDialog = acArmsRaceDialog:new(layerNum)
			elseif acVo.type == "stormrocket" then
				local version = acStormRocketVoApi:getVersion()
				acTitle = getlocal("activity_stormrocket_title")
				if acVo.version>1 then
					acTitle = getlocal("activity_stormrocket_title_v"..acVo.version)
				end
				self.openDialog = acStormRocketDialog:new()
				if acVo.version==3 then
					self.openDialog = acStormRocketV3Dialog:new()
				end
			elseif acVo.type == "openGift" then
				local function showOpenGift()
					self.openDialog = acOpenGiftDialog:new(layerNum)
					local openGiftDialog = self.openDialog:init("panelBg.png",true,CCSizeMake(600,900),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,nil,nil,getlocal("activity_openGift_title"),true,layerNum)
					sceneGame:addChild(openGiftDialog,layerNum)
				end
				if acVo.discountData == nil or SizeOfTable(acVo.discountData) < 2 then
					acOpenGiftVoApi:updateDiscountData(showOpenGift)
				else
					showOpenGift()
				end
				do return end
			elseif acVo.type == "grabRed" then
				self.openDialog = acGrabRedDialog:new()
			elseif acVo.type == "slotMachine" then
				self.openDialog = acSlotMachineDialog:new()
			elseif acVo.type == "slotMachine2" then
				self.openDialog = acSlotMachine2Dialog:new()
				acTitle = getlocal("activity_slotMachine_title")
            elseif acVo.type == "slotMachineCommon" then
            	if G_isKakao() == true then
            		self.openDialog = acSlotMachineCommonDialogForKo:new()
					acTitle = getlocal("activity_slotMachine_titleForKo")
				else
					self.openDialog = acSlotMachineCommonDialog:new()
					acTitle = getlocal("activity_slotMachine_title")
				end
            elseif acVo.type == "customLottery" then
				self.openDialog = acCustomLotteryDialog:new()
			elseif acVo.type == "shareHappiness" then
				local function showShareHappiness()
					tabTb={getlocal("activityDescription"),getlocal("activity_shareHappiness_sub2")}
					self.openDialog = acShareHappinessDialog:new(self,layerNum)
					local openGiftDialog = self.openDialog:init("panelBg.png",true,CCSizeMake(600,900),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),tabTb,nil,nil,getlocal("activity_shareHappiness_title"),true,layerNum)
					self.openDialog:tabClick(0)
					sceneGame:addChild(openGiftDialog,layerNum)
				end
				acShareHappinessVoApi:getGiftListFromServer(showShareHappiness)
				do return end
			elseif acVo.type == "holdGround" then
				acIconUrl = "Icon_BG.png"
				local function timeIconClick( ... )
				end
				local addIconStr=""
				if acVo.version == 1 or acVo.version ==nil or acVo.version ==2 then
					addIconStr="main_ui_7day.png"
				elseif acVo.version == 3 then
					addIconStr="360LOGO.png"
				elseif acVo.version ==4 then
					addIconStr="yuandanIcon.png"
					acTitle=getlocal("activity_holdGround_title_4")
				end
				addIcon = LuaCCSprite:createWithSpriteFrameName(addIconStr,timeIconClick)
				if acVo.version ==3 then
					addIcon:setScale(0.4)
				else
					addIcon:setScale(0.8)
				end
				self.openDialog = acHoldGroundDialog:new()
			elseif acVo.type == "holdGround1" then
				self.openDialog = acHoldGround1Dialog:new()  
			elseif acVo.type == "continueRecharge" then
				self.openDialog = acContinueRechargeDialog:new()
			elseif acVo.type == "miBao" then
				self.openDialog = acMiBaoDialog:new()
			elseif acVo.type == "fundsRecruit" then
				self.openDialog = acFundsRecruitDialog:new(layerNum)
			elseif acVo.type == "lhljBox" then
				acLhljBoxVoApi:main(layerNum)
			elseif acVo.type == "rewardingBack" then
				self.openDialog = acRewardingBackDialog:new()
			elseif acVo.type == "leveling" then
				self.openDialog = acLevelingDialog:new()
			elseif acVo.type == "leveling2" then
				self.openDialog = acLeveling2Dialog:new()
				acTitle = getlocal("activity_leveling_title")
            elseif acVo.type == "autumnCarnival" then
				if acAutumnCarnivalVoApi:isAutumn() == false then
					acTitle = getlocal("activity_supplyIntercept_title")
				end
				self.openDialog = acAutumnCarnivalDialog:new()
			elseif acVo.type == "calls" then
				self.openDialog = acCallsDialog:new()
			elseif acVo.type == "newTech" then
				tabTb={getlocal("activity_newTech_tab1"),getlocal("activity_newTech_tab2")}
				self.openDialog = acNewTechDialog:new()
				tabInitIndex = 0
			elseif acVo.type == "luckUp" then
				self.openDialog = acLuckUpDialog:new()
			elseif acVo.type == "republicHui" then
				if G_isKakao() == true then
					self.openDialog = acRepublicHuiDialogForKo:new()
				else
					self.openDialog = acRepublicHuiDialog:new()
				end
			elseif acVo.type == "nationalCampaign" then
				self.openDialog = acNationalCampaignDialog:new()
			elseif acVo.type == "ghostWars" then
				self.openDialog = acGhostWarsDialog:new()
			elseif acVo.type == "doorGhost" then
				self.openDialog = acDoorGhostDialog:new(layerNum)
				tabTb={getlocal("activity_doorGhost_openDoorTitle"),getlocal("activity_doorGhost_ghostRewardTitle")}
			elseif acVo.type == "refitPlanT99" then
				acTitle = getlocal("activity_refitplan_title_v"..acVo.version)
				tabTb = {getlocal("activity_refitplan_tab1_v"..acVo.version), getlocal("activity_refitplan_tab2_v"..acVo.version)}
				self.openDialog = acRefitPlanDialog:new()
			elseif acVo.type == "qunfenglaixi" then
				acTitle = getlocal("activity_qunfenglaixi_title")
				local version = acQunfenglaixiVoApi:getVersion()
				if version>1 then
					acTitle = getlocal("activity_qunfenglaixi_title_"..version)
				end
				tabTb = {getlocal("activity_qunfenglaixi_tab1"), getlocal("activity_qunfenglaixi_tab2")}
				self.openDialog = acQunfenglaixiDialog:new()
			elseif acVo.type == "preparingPeak" then
				self.openDialog = acPreparingPeakDialog:new()
			elseif acVo.type == "singles" then
				tabTb = {getlocal("activity_singles_title"), getlocal("activity_singles_shoptitle")}
				self.openDialog = acSinglesDialog:new()
			elseif acVo.type == "cuikulaxiu" then
				tabTb = {getlocal("activity_getRich_title2"), getlocal("mainRank")}
				self.openDialog = acCuikulaxiuDialog:new()
			elseif acVo.type == "jidongbudui" then
				tabTb = {getlocal("activity_wheelFortune_subTitle_1"), getlocal("code_gift")}
				if G_isKakao() == true then
					self.openDialog = acJidongbuduiDialogForKo:new()
				else
					self.openDialog = acJidongbuduiDialog:new()
				end
			elseif acVo.type == "kuangnuzhishi" then
				tabTb = {getlocal("activity_wheelFortune_subTitle_1"), getlocal("mainRank")}
				self.openDialog = acKuangnuzhishiDialog:new()
			-- elseif acVo.type == "baifudali" then
			-- 	if acVo.version == 3 then
			-- 		acTitle = getlocal("activity_baifudali_titleTW")
			-- 	else
			-- 		acTitle = getlocal("activity_baifudali_title")
			-- 	end
			-- 	self.openDialog =acBaifudaliDialog:new()
			elseif acVo.type == "feixutansuo" then
				if acVo.version ==nil or acVo.version ==1 then
					acTitle = getlocal("activity_feixutansuo_title1")
				elseif acVo.version ==2 then
					acTitle = getlocal("activity_feixutansuo_title2")
				elseif acVo.version ==3 then
					acTitle = getlocal("activity_feixutansuo_title3")
				elseif acVo.version ==4 then
					acTitle = getlocal("activity_feixutansuo_title4")
				elseif acVo.version ==5 then
					acTitle = getlocal("activity_feixutansuo_title5")
				elseif acVo.version ==6 then
					acTitle = getlocal("activity_feixutansuo_title6")
				elseif acVo.version ==7 then
					acTitle = getlocal("activity_feixutansuo_title7")
				elseif acVo.version ==8 then
					acTitle = getlocal("activity_feixutansuo_title8")
				end
				tabTb = {getlocal("activity_feixutansuo_tansuoTitle"), getlocal("sample_build_name_14")}
				self.openDialog = acFeixutansuoDialog:new()
			elseif acVo.type == "zhenqinghuikui" then
				if acVo.version ==3 then
					acTitle = getlocal("activity_zhenqinghuikui_title3")
				elseif acVo.version ==4 or acVo.version==5 or acVo.version==6 then
					acTitle = acRoulette5VoApi:getAcName()
				else
					acTitle = getlocal("activity_zhenqinghuikui_title")
				end
				self.openDialog =acRoulette5Dialog:new()
			elseif acVo.type == "shengdanbaozang" then
				if G_isArab() == true or acVo.version ==1 or acVo.version ==2 or acVo.version ==nil then
					acTitle = getlocal("activity_shengdanbaozang_title")
					tabTb = {getlocal("activity_shengdanbaozang_lotteryTitle"), getlocal("activity_shengdanbaozang_shopTitle")}
				elseif acVo.version ==3 or acVo.version ==4 then
					acTitle = getlocal("activity_mysteriousArms_title")
					tabTb = {getlocal("activity_mysteriousArms_business"), getlocal("activity_mysteriousArms_shop")}
				end
				self.openDialog = acShengdanbaozangDialog:new()
			elseif acVo.type == "shengdankuanghuan" then
				tabTb = {getlocal("activity_shengdankuanghuan_RebatesTitle"), getlocal("activity_shengdankuanghuan_ChristmasTree")}
				self.openDialog = acShengdankuanghuanDialog:new()
			elseif acVo.type == "yuandanxianli" then
				tabTb ={getlocal("activity_wheelFortune_subTitle_1"),getlocal("activity_yuandanxianli_subTitle2"),getlocal("activity_yuandanxianli_subTitle3")}
				self.openDialog = acYuandanxianliDialog:new()
			elseif acVo.type == "onlineReward" then
				self.openDialog =acOnlineRewardDialog:new()
			elseif acVo.type == "tankjianianhua" then
				self.openDialog = acTankjianianhuaDialog:new()
			elseif acVo.type == "shuijinghuikui" then
				self.openDialog = acShuijinghuikuiDialog:new()
			elseif acVo.type == "xinchunhongbao" then
				self.openDialog = acXinchunhongbaoDialog:new()
			elseif acVo.type == "junshijiangtan" then				
				acTitle = getlocal("activity_junshijiangtan_title")
				tabTb ={getlocal("activity_junshijiangtan_tab1_title"),getlocal("mainRank")}
				self.openDialog = acJunshijiangtanDialog:new()
			elseif acVo.type == "huoxianmingjianggai" then
				acTitle = getlocal("activity_huoxianmingjiang_title1")
				tabTb ={getlocal("recruit"),getlocal("mainRank")}
				self.openDialog = acMingjiangDialog:new()
			elseif acVo.type == "taibumperweek" then
				acTitle = acTitaniumOfharvestVoApi:getTitleName()
				if base.alien==1 then
					tabTb ={getlocal("activity_rechargeRebate_title"),getlocal("activity_TitaniumOfharvest_tab2"),getlocal("activity_TitaniumOfharvest_tab3")}
				else
					tabTb ={getlocal("activity_rechargeRebate_title"),getlocal("activity_TitaniumOfharvest_tab2")}
				end
				self.openDialog = acTitaniumOfharvestDialog:new()
			elseif acVo.type == "junzipaisong" then
				if G_isKakao() == true then
					self.openDialog = acJunzipaisongForKoDialog:new()
				else
					self.openDialog = acJunzipaisongDialog:new()
				end
			elseif acVo.type == "chongzhiyouli" then
				acTitle=acChongZhiYouLiVoApi:getAcName()
				self.openDialog = acChongZhiYouLiDialog:new()
			elseif acVo.type =="songjiangling" then
				acTitle = getlocal("activity_SendGeneral_title")
				self.openDialog = acSendGeneralDialog:new()
			elseif acVo.type =="xingyunzhuanpan" then
				acTitle =getlocal("activity_mayDay_title")
				tabTb ={getlocal("acMayDay_tab1_title"),getlocal("acMayDay_tab2_title")}
				self.openDialog =acMayDayDialog:new()
				-- local acMayDayDialog = self.openDialog:init("panelBg.png",true,CCSizeMake(600,900),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),tabTb,nil,nil,acTitle,true,layerNum)
				-- self.openDialog:tabClick(0)
				-- sceneGame:addChild(acMayDayDialog,layerNum)
			elseif acVo.type == "battleRoad" then
				self.openDialog = acBattleRoadDialog:new()
			elseif acVo.type == "qixi" then
				self.openDialog = acQiXiDialog:new()
			elseif acVo.type =="yuedujiangling" then
				self.openDialog =acYueduHeroDialog:new()
			elseif acVo.type == "kafkagift" then
				local version =  acKafkaGiftVoApi:getVersion()
				if version==nil or version==1 or version==2 then
				acTitle =getlocal("activity_kafkagift_title")
				else
				acTitle =getlocal("activity_kafkagift_title" .. version)
				end
				self.openDialog = acKafkaGiftDialog:new()
			elseif acVo.type == "speedupdisc" then
				self.openDialog = acSpeedUpDiscDialog:new()
			elseif acVo.type == "monthlysign" then
				if acVo.version ==1 or acVo.version ==2 or acVo.version ==nil then
					acTitle =getlocal("activity_monthlysign_title")
					tabTb ={getlocal("activity_monthlysign_free"),getlocal("activity_monthlysign_pay")}
				else
					acTitle =getlocal("activity_monthlysign_title_2")
					tabTb ={getlocal("activity_monthlysign_free_2"),getlocal("activity_monthlysign_pay_2")}
				end
				self.openDialog = acMonthlysignDialog:new()
			elseif acVo.type == "wanshengjiedazuozhan" then
				-- local version=acWanshengjiedazuozhanVoApi:getVersion()
				acTitle = getlocal("activity_wanshengjiedazuozhan_title_ja")
				-- if version and version>1 then
				-- 	acTitle = getlocal("activity_wanshengjiedazuozhan_title_"..version)
				-- end
				tabTb ={getlocal("activity_wanshengjiedazuozhan_fire_ja"),getlocal("task")}
				self.openDialog = acWanshengjiedazuozhanDialog:new()
				tabInitIndex=0
			elseif acVo.type =="zhanshuyantao" then
				self.openDialog = acTacticalDiscussDialog:new(self.layerNum + 1)
			elseif acVo.type == "yongwangzhiqian" then
				self.openDialog = acMoveForwardDialog:new()
			elseif acVo.type == "searchEasterEgg" then
				self.openDialog = acSearchEasterEggDialog:new()
			elseif acVo.type == "eastergift" then
				acTitle = getlocal("activity_eastergift_title_ja_v2")
				self.openDialog = acEasterGiftDialog:new()
			elseif acVo.type == "hundredactive" then
				self.openDialog = acHundredactiveDialog:new()
			elseif acVo.type == "rechargeFeedback" then
				self.openDialog = acRechargeFeedbackDialog:new()
			elseif acVo.type=="rechargebag" then
				acTitle = getlocal("activity_rechargebag_title")
				tabTb ={getlocal("recharge"),getlocal("generosity_rank")}
				self.openDialog = acRechargeBagDialog:new()
			elseif acVo.type=="benfuqianxian" then
				acTitle=getlocal("activity_benfuqianxian_title")
				self.openDialog=acBenfuqianxianDialog:new()
				tabTb={getlocal("award"), getlocal("task")}
			elseif acVo.type=="yunshiyelian" then
				-- acYunShiYeLianVoApi:setActiveName(acVo.type)
		    	-- acTitle =getlocal("activity_pjjnh_title")
				tabTb ={getlocal("activity_yunshiyelian_tab1"),getlocal("activity_yunshiyelian_tab2")}
				self.openDialog=acYunShiYeLianDialog:new()
			elseif acVo.type=="pjjnh" then
				acPjjnhVoApi:setActiveName(acVo.type)
		    	acTitle =getlocal("activity_pjjnh_title")
		    	if acVo.cfg and acVo.cfg>=4 then
					acTitle =getlocal("activity_pjjnh_title_v2")
				end
				tabTb ={}
				self.openDialog=acPjjnhDialog:new()
			elseif acVo.type =="twohero" then 
				acTitle =getlocal("activity_heroGift_title")
				tabTb ={getlocal("recruit"),getlocal("mainRank")}
				self.openDialog = acHeroGiftDialog:new()
			elseif acVo.type == "diancitanke" then
				acTitle = getlocal("activity_diancitanke_title1")
				tabTb ={getlocal("activity_diancitanke_tab1_title"),getlocal("smelt")}
				self.openDialog = acDiancitankeDialog:new()
			elseif acVo.type =="olympic" then
				acOlympicVoApi:setActiveName(acVo.type)
				acTitle = getlocal("activity_olympic_title")
				tabTb ={}
				self.openDialog=acOlympicDialog:new()
			elseif acVo.type =="superEquipEvent" then
				acTitle = getlocal("activity_superEquipEvent_title")
				tabTb ={}
				self.openDialog=acSuperEquipEventDialog:new()
			elseif acVo.type=="mingjiangpeiyang" then
				acTitle=getlocal("activity_mingjiangpeiyang_title")
				self.openDialog=acMingjiangpeiyangDialog:new()
			elseif acVo.type=="midautumn" then
				acTitle=getlocal("activity_midautumn_title")
				self.openDialog=acMidAutumnDialog:new()
				tabTb={getlocal("activity_midautumn_tabName1"),getlocal("activity_midautumn_tabName2")}
			elseif acVo.type =="superEquipOff" then
				acTitle = getlocal("activity_superEquipOff_title")
				tabTb ={}
				self.openDialog=acSuperEquipOffDialog:new()
			elseif acVo.type=="nationalDay" then
				acTitle = getlocal("activity_nationalDay_title")
				tabTb={getlocal("activity_nationalDay_tab1"),getlocal("activity_nationalDay_tab2"),getlocal("activity_nationalDay_tab3")}
				self.openDialog=acNationalDayDialog:new()
			elseif acVo.type=="anniversary" then
				acTitle=getlocal("activity_anniversary_title")
				self.openDialog=acAnniversaryDialog:new()
				tabTb={getlocal("activity_anniversary_tab1"),getlocal("activity_anniversary_tab2")}
			elseif acVo.type == "halloween" then
				tabInitIndex = 0
				acTitle = getlocal("activity_halloween_title")
				tabTb = {getlocal("activity_halloween_tab_1"), getlocal("activity_halloween_tab_2")}
				self.openDialog = acSweetTroubleDialog:new(self.layerNum + 1)
			elseif acVo.type == "double11" then
				local tabTb = {}
				local vStr=1
				if acVo.version and acVo.version~=1 then
					vStr=2
				end
				acTitle = getlocal("activity_double11_title_v"..vStr)
				tabTb = {getlocal("activity_double11_tab1_v"..vStr), getlocal("activity_double11_tab2_v"..vStr)}
				self.openDialog = acDouble11Dialog:new(self.layerNum + 1)
				local double11Dialog = self.openDialog:init("panelBg.png",true,CCSizeMake(600,900),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),tabTb,nil,nil,acTitle,true,self.layerNum + 1)
				self.openDialog:tabClick(0)
				sceneGame:addChild(double11Dialog,self.layerNum + 1)
				do return end
			elseif acVo.type == "christmasfight" then
				acTitle = getlocal("activity_christmasfight_title")
				tabTb ={getlocal("activity_christmasfight_tab1"),getlocal("activity_christmasfight_tab2"),getlocal("activity_christmasfight_tab3")}
				self.openDialog = acChristmasFightDialog:new()
            elseif acVo.type=="limitsequip" then
                local equipId = acSuperEquipLimitVoApi:getTargetAward()
                local nameStr = superEquipVoApi:getEquipName(equipId)
                acTitle=getlocal("superEquipLimit_title",{nameStr})
                self.openDialog=acSuperEquipLimitDialog:new()
                tabTb={getlocal("superEquipLimit_tab1"),getlocal("superEquipLimit_tab2")}
			elseif acVo.type =="shengdanqianxi" then
				acTitle =getlocal("activity_chrisEve_title")
				tabTb ={getlocal("activity_chrisEve_tab1"),getlocal("activity_chrisEve_tab2"),getlocal("activity_chrisEve_tab3")}
				self.openDialog =acChrisEveDialog:new(self.layerNum + 1)
            elseif acVo.type=="openyear2024" then
            	acOpenyearVoApi:setActiveName(acVo.type)
				acTitle = getlocal("activity_openyear2024_title")
				tabTb ={getlocal("activity_openyear_tab1"),getlocal("recharge"),getlocal("task")}
				self.openDialog = acOpenyearDialog:new()
				tabInitIndex=0
			elseif acVo.type =="chunjiepansheng" then
				local version=acChunjiepanshengVoApi:getVersion()
				if version and version==1 then
					acTitle=getlocal("activity_chunjiepansheng_title_ver1")
					tabTb = {getlocal("activity_chunjiepansheng_tab1"), getlocal("activity_chunjiepansheng_tab2")}
					self.openDialog = acChunjiepanshengDialog:new()
				elseif version and (version==6 or version==7) then
					tabInitIndex=0
					acTitle=getlocal("activity_chunjiepansheng_title_ver3")
					self.openDialog = acChunjiepanshengDialog_v2:new()

				else
					acTitle=getlocal("activity_chunjiepansheng_title_ver2")
					tabTb = {getlocal("activity_chunjiepansheng_tab1_ver2"), getlocal("activity_chunjiepansheng_tab2_ver2")}
					self.openDialog = acChunjiepanshengDialog:new()
				end
				
			elseif acVo.type == "newyeareva" then
				--判断玩家等级是否可以参加年兽活动
				local isEnable,level = acNewYearsEveVoApi:isCanJoinActivity()
				if isEnable == false then
					--弹出等级不足的提示
					smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("activity_newyearseve_lvllack",{level}),30)
				else
					if acVo.version ~=nil and acVo.version==1 then
						acTitle = getlocal("activity_newyeareva_title")
						tabTb ={getlocal("activity_newyearseve_name"),getlocal("BossBattle_damageRank"),getlocal("fleetCard")}
					else
						acTitle = getlocal("activity_newyeareva_title_v2")
						tabTb ={getlocal("activity_newyearseve_name_v2"),getlocal("BossBattle_damageRank"),getlocal("fleetCard")}
					end
					self.openDialog = acNewYearsEveDialog:new()
				end
			elseif acVo.type=="leijixiaofei" then
				acTitle=getlocal("activity_leijixiaofei_title")
				tabTb ={getlocal("activity_leijixiaofei_tab1"),getlocal("activity_leijixiaofei_tab2")}
				self.openDialog=acLeijixiaofeiDialog:new()
			elseif acVo.type == "qxtw" then
				acTitle = getlocal("activity_qxtw_title")
				tabTb ={getlocal("activity_zhanshuyantao_ljAward1"),getlocal("activity_ganenjiehuikui_eveTask")}
				self.openDialog = acQxtwDialog:new()
				tabInitIndex=0
            elseif acVo.type=="rechargeredbag" then
                self.openDialog=acChongZhiSongHBDialog:new()
            elseif acVo.type=="limitdiscount" then
                self.openDialog=acLimitDiscountDialog:new()
            elseif acVo.type=="seikoStoneShop" then
				local isEnable,level = acSeikoStoneShopVoApi:isCanJoinActivity()
				if isEnable == false then
					--弹出等级不足的提示
					smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("activity_newyearseve_lvllack",{level}),30)
				else
					acTitle=getlocal("activity_seikoStoneShop_title")
					self.openDialog=acSeikoStoneShopDialog:new()
				end
			elseif acVo.type=="xygj" then
				acXygjVoApi:showMainDialog(layerNum+1)
				do return end
			else
				local function enterActivityDialog()
					local acData = activityAndNoteDialog2:getAcData(acVo.type)
					if string.find(acVo.type, "jblb") ~= nil then
						local acId = tonumber(string.sub(type,6))
						self.openDialog = acData.openDialog:new(acId)
						acTitle = acData.acTitle
				    else
						self.openDialog = acData.openDialog:new()
						acTitle = getlocal(acData.acTitle)
					end
					tabTb = acData.tabTb
				end

				if(acVo.type=="feedback")then
	                if playerVoApi:getPlayerLevel()>acVo.level then
	                    enterActivityDialog()
					else
						smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("activity_newyearseve_lvllack",{acVo.level+1}),30)
	                end
	            elseif(acVo.type=="dresshat" or acVo.type=="sdrl" or acVo.type=="zbxljj" or acVo.type=="zlhk")then
	                if playerVoApi:getPlayerLevel()>=acVo.levelLimit then
	                    enterActivityDialog()
					else
						smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("activity_newyearseve_lvllack",{acVo.levelLimit}),30)
	                end
				else
					enterActivityDialog()
				end
			end

			if self.openDialog ~= nil then
				if acVo.type=="siren" then
					G_closeAllCommonDialog()
					medalVoApi:showMedalFuBenDialog(layerNum,1)
					do return end
				-- elseif acVo.type == "gjwf" and tankAdventureVoApi then
				-- 	tankAdventureVoApi:main(layerNum)
				-- 	do return end
				end
				if acTitle == nil then
					acTitle = getlocal("activity_"..acVo.type.."_title")
				end
				local vd = self.openDialog:init("panelBg.png",true,CCSizeMake(768,800),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),tabTb,nil,nil,acTitle,true,layerNum);
				if tabInitIndex ~= nil then
					self.openDialog:tabClick(tabInitIndex)
				end
				sceneGame:addChild(vd,layerNum)
			end
end
-- 点击打开活动按钮，弹出活动面板
-- isInfoBtn是否为信息按钮
function activityAndNoteDialog:openInfo(tag,isInfoBtn)
	if self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then
		if newGuidMgr:isNewGuiding()==true or G_checkClickEnable()==false then
			do return end
		end
		PlayEffect(audioCfg.mouseClick)
		if self.selectedTabIndex==0 then
			local acVo=nil
			if self.acData and self.acData[tag + 1] then
				acVo = self.acData[tag + 1]
			end
			if acVo == nil then
				do return end
			end
			self.openDialog=nil
			if(acVo)then
			    activityVoApi:updateUserDefaultAfterRead(acVo.type)
			end
			self:updateNewNum() -- 更新
			local recordPoint = self.tv:getRecordPoint()
			self.tv:reloadData()
			self.tv:recoverToRecordPoint(recordPoint)
            self:openDialogByType(acVo.type,self.layerNum + 1)
            -- 标记为活动面板
			if self.openDialog and self.openDialog.setActivityKey then
				self.openDialog:setActivityKey(acVo.type)
			end
        elseif self.selectedTabIndex==1 then
        	local acVo=specialActivityVoApi:getSpecialTb()[tag+1]
        	if acVo then
	        	specialActivityVoApi:showDialog(self.layerNum+1,acVo.key)
	        else
	        	smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("activity_over"),30)
	        end
		elseif self.selectedTabIndex==2 then
			local function callFunc()
				if self.tv then
					local recordPoint = self.tv:getRecordPoint()
					self.tv:reloadData()
					self.tv:recoverToRecordPoint(recordPoint)
				end
			end
			dailyActivityVoApi:showDialog(tag + 1,self.layerNum + 1,isInfoBtn, callFunc)
		elseif self.selectedTabIndex==3 then
			local noteVo = noteVoApi:getAllNote()[tag + 1]
			if noteVo ~= nil then
				local function openNoteDialog(fn,data)
					local ret,sData=base:checkServerData(data)
					if ret==true then
						if sData.data.nmsg ~= nil then
							noteVo:setDes(sData.data.nmsg)
							self:openNoteDialog(noteVo)
						end
					end
				end

				if noteVo.des == nil then
					socketHelper:noteRead(noteVo.id,openNoteDialog)
				else
					self:openNoteDialog(noteVo)
				end
			end
		end
	end
end

function activityAndNoteDialog:openNoteDialog(noteVo)
	if noteVo == nil then
		do return end
	end
	noteVo.read = true
	local dd = noteDetailDialog:new(noteVo)
	local vd = dd:init("panelBg.png",true,CCSizeMake(768,800),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,nil,nil,getlocal("note"),false,self.layerNum+1);
	sceneGame:addChild(vd,self.layerNum+1)
	noteVoApi:updateUserDefaultAfterRead(noteVo)
	self:updateNewNum() -- 更新
	local recordPoint = self.tv:getRecordPoint()
	self.tv:reloadData()
	self.tv:recoverToRecordPoint(recordPoint)
end


function activityAndNoteDialog:tick()
  if self == nil then
    return
  end
  	if G_checkCanRrefreshAfterRequest(self) == false then
        do return end
    end
  if self.countNum and self.countNum>-1 then
      self.countNum=self.countNum+1
      if self.countNum>10 then
          if self.loadingLb then
              self.loadingLb:setString(getlocal("loadingfail"))
              self.loadingLb:setVisible(true)
          end
          self.countNum=-1
      end
  end
  if self.selectedTabIndex == 0 then
	local acData = activityVoApi:getAllActivity()
    local acNum = SizeOfTable(acData)
    if acNum ~= self.acNum then  -- 有活动开启或结束时刷新
      self.acNum = acNum
	  self.acData = acData
      activityVoApi:updateUserDefault()
      activityVoApi.newNum = activityVoApi:newAcNum()
      self:updateNewNum()
      self.tv:reloadData()
      self:updateOpenDialog()
    elseif activityVoApi:getOneChangeState() then
      self.tv:reloadData()
      self:updateOpenDialog()
    end
  else
    local noteNum = SizeOfTable(noteVoApi:getAllNote())
    if noteNum ~= self.noteNum then  -- 有公告开启或结束时刷新
      self.noteNum = noteNum
      self.tv:reloadData()
    end
  end

  	if self.selectedTabIndex == 1 then
  		local num = 0
  		if serverCompetitionVoApi:checkFlicker()==true then
  			num = num + 1
  		end
		if self.specialActivityFlickerNum>0 and self.specialActivityFlickerNum~=num then
			self.specialActivityFlickerNum = 0
			self.tv:reloadData()
		end
  	end
   
  	if self.selectedTabIndex == 2 then
		if dailyActivityVoApi:getOneChangeState() then
			self.tv:reloadData()
		end
		local newNum = dailyActivityVoApi:getCanRewardNum()
		if newNum ~= dailyActivityVoApi:getNewAcNum() then
			self:updateNewNum()
		end

		-- 总部补给相关

		-- self:updateReceiveReward1()
		-- self:updateReceiveReward2()
		-- if receivereward1VoApi then
		-- 	if receivereward1VoApi:getFlag()==true and self.drewNum1==false then
		-- 		dailyActivityVoApi:deleteActivityVo("drew1")	
		-- 		self.drewNum1=true
		-- 		receivereward1Vo:setReceive(true)
		-- 		self.tv:reloadData()
		-- 		self:updateNewNum()
		-- 		self.menuItemDesc1=nil
		-- 	end
		-- end

		-- if receivereward2VoApi then
		-- 	if receivereward2VoApi:getFlag()==true and self.drewNum2==false then
		-- 		dailyActivityVoApi:deleteActivityVo("drew2")	
		-- 		self.drewNum2=true
		-- 		receivereward2Vo:setReceive(true)
		-- 		self.tv:reloadData()
		-- 		self:updateNewNum()
		-- 		self.menuItemDesc2=nil
		-- 	end
		-- end

		self:updateReceiveReward()
  	end
        
end

function activityAndNoteDialog:updateReceiveReward()
	if receiverewardVoApi then
		local noonCanGet = receiverewardVoApi:checkNoonShopOpen() == 2 and (receiverewardVoApi:getFlag(1) == 0)
		local nightCanGet = receiverewardVoApi:checkNightShopOpen() == 2 and (receiverewardVoApi:getFlag(2) == 0)
		-- if noonCanGet or nightCanGet then
		if receiverewardVoApi:checkShopOpen() == 2 and (noonCanGet or nightCanGet) then
			if self and self.menuItemDesc~=nil  then
				if self.drewRectFlicker  then
					self.drewRectFlicker:setVisible(true)
				end

				local spNormal = CCSprite:createWithSpriteFrameName("BtnOkSmall.png")
				spNormal:setAnchorPoint(ccp(1,0.5))
				self.menuItemDesc:setNormalImage(spNormal)

				local spSelected = CCSprite:createWithSpriteFrameName("BtnOkSmall_Down.png")
				spSelected:setAnchorPoint(ccp(1,0.5))
				self.menuItemDesc:setSelectedImage(spSelected)

				local spDisabled = CCSprite:createWithSpriteFrameName("BtnOkSmall.png")
				spDisabled:setAnchorPoint(ccp(1,0.5))
				self.menuItemDesc:setDisabledImage(spDisabled)

				local label = GetTTFLabel(getlocal("daily_scene_get"),25)
				label:setPosition(ccp(self.menuItemDesc:getContentSize().width/2,self.menuItemDesc:getContentSize().height/2))
				self.menuItemDesc:addChild(label)

			end
		end

		if receiverewardVoApi:checkShopOpen()==5 and self.drewNum==false then
			dailyActivityVoApi:deleteActivityVo("drew")	
			self.drewNum=true
			receiverewardVo:setReceive(true)
			self.tv:reloadData()
			self:updateNewNum()
			self.menuItemDesc=nil
		end
	end
end

function activityAndNoteDialog:updateReceiveReward1()
	if G_checkCanRrefreshAfterRequest(self) == false then
        do return end
    end
	    -- if receivereward1VoApi then
		-- 	if receivereward1VoApi:checkShopOpen()==2 then
		-- 		if self and self.menuItemDesc1~=nil  then
		-- 			local spNormal = CCSprite:createWithSpriteFrameName("BtnOkSmall.png")
		-- 			spNormal:setAnchorPoint(ccp(1,0.5))
		-- 			self.menuItemDesc1:setNormalImage(spNormal)

		-- 			local spSelected = CCSprite:createWithSpriteFrameName("BtnOkSmall_Down.png")
		-- 			spSelected:setAnchorPoint(ccp(1,0.5))
		-- 			self.menuItemDesc1:setSelectedImage(spSelected)

		-- 			local spDisabled = CCSprite:createWithSpriteFrameName("BtnOkSmall.png")
		-- 			spDisabled:setAnchorPoint(ccp(1,0.5))
		-- 			self.menuItemDesc1:setDisabledImage(spDisabled)

		-- 			local label = GetTTFLabel(getlocal("daily_scene_get"),25)
		-- 			label:setPosition(ccp(self.menuItemDesc1:getContentSize().width/2,self.menuItemDesc1:getContentSize().height/2))
		-- 			self.menuItemDesc1:addChild(label)

		-- 			if self.menuItemFlag1== false then
		-- 				G_removeFlicker(self.menuItemDesc1)
		-- 				G_addRectFlicker(self.menuItemDesc1,2.2,0.95)
		-- 				self.menuItemFlag1 = true
		-- 			end

		-- 		end
		-- 	end
		-- 	if receivereward1VoApi:checkShopOpen()==false and self.drewNum1==false then
		-- 		dailyActivityVoApi:deleteActivityVo("drew1")	
		-- 	  	self.drewNum1=true
		-- 	  	receivereward1Vo:setReceive(true)
		-- 	  	self.tv:reloadData()
		-- 	  	self:updateNewNum()
		-- 	  	self.menuItemDesc1=nil
		-- 	end
		-- end
end

function activityAndNoteDialog:updateReceiveReward2()
	if G_checkCanRrefreshAfterRequest(self) == false then
        do return end
    end
		-- if receivereward2VoApi then
		-- 	if receivereward2VoApi:checkShopOpen()==2 then
		-- 		if self and self.menuItemDesc2~=nil  then
		-- 			local spNormal = CCSprite:createWithSpriteFrameName("BtnOkSmall.png")
		-- 			spNormal:setAnchorPoint(ccp(1,0.5))
		-- 			self.menuItemDesc2:setNormalImage(spNormal)

		-- 			local spSelected = CCSprite:createWithSpriteFrameName("BtnOkSmall_Down.png")
		-- 			spSelected:setAnchorPoint(ccp(1,0.5))
		-- 			self.menuItemDesc2:setSelectedImage(spSelected)

		-- 			local spDisabled = CCSprite:createWithSpriteFrameName("BtnOkSmall.png")
		-- 			spDisabled:setAnchorPoint(ccp(1,0.5))
		-- 			self.menuItemDesc2:setDisabledImage(spDisabled)

		-- 			local label = GetTTFLabel(getlocal("daily_scene_get"),25)
		-- 			label:setPosition(ccp(self.menuItemDesc2:getContentSize().width/2,self.menuItemDesc2:getContentSize().height/2))
		-- 			self.menuItemDesc2:addChild(label)
		-- 			-- self.menuItemDesc2:setAnchorPoint(ccp(0.5,0.5))
		-- 			if self.menuItemFlag2== false then
		-- 				G_removeFlicker(self.menuItemDesc2)
		-- 				G_addRectFlicker(self.menuItemDesc2,2.2,0.95)
		-- 				self.menuItemFlag2 = true
		-- 			end
		-- 			-- local ps = self.menuItemDesc2:getPosition()
		-- 			-- local size = self.menuItemDesc2:getContentSize()
		-- 			-- self.menuItemDesc2:setPosition(ccp(ps.x-size.width/2,ps.y))

		-- 		end
			
		-- 	end
		-- if receivereward2VoApi:checkShopOpen()==false and self.drewNum2==false then
		-- 		dailyActivityVoApi:deleteActivityVo("drew2")	
		-- 	  	self.drewNum2=true
		-- 	  	receivereward2Vo:setReceive(true)
		-- 	  	self.tv:reloadData()
		-- 	  	self:updateNewNum()
		-- 	  	self.menuItemDesc2=nil
		-- 	end
		-- end
end

function activityAndNoteDialog:updateOpenDialog()
  	if self.openDialog ~= nil and self.openDialog.update ~= nil then
  		if G_checkCanRrefreshAfterRequest(self.openDialog) then
	    	self.openDialog:update()
	    end
  	end
end

function activityAndNoteDialog:clearVar()
end

function activityAndNoteDialog:getIconFlicker(icon,m_iconScaleX,m_iconScaleY)
  return G_addFlicker(icon, 1, 1,nil,"circleEffect2",14)
end

function activityAndNoteDialog:gotoAlliance(hadAlliance)
  for k,v in pairs(base.commonDialogOpened_WeakTb) do
    local dialog = base.commonDialogOpened_WeakTb[k]
    if dialog ~= nil then
      dialog:close()
    end
  end

  if hadAlliance ==false then
    require "luascript/script/game/scene/gamedialog/allianceDialog/allianceDialog"
    local td=allianceDialog:new(1,3)
    G_AllianceDialogTb[1]=td
    local tbArr={getlocal("alliance_list_scene_list"),getlocal("alliance_list_scene_create")}
    local dialog=td:init("panelBg.png",true,CCSizeMake(600,900),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),tbArr,nil,nil,getlocal("alliance_list_scene_name"),true,3)
    sceneGame:addChild(dialog,3)
  else
    allianceEventVoApi:clear()
    -- require "luascript/script/game/scene/gamedialog/allianceDialog/allianceExistDialog"
    -- local td=allianceExistDialog:new(1,3)
    local td
    if base.allianceNew == 1 then
      require "luascript/script/game/scene/gamedialog/allianceDialogNew/allianceExistDialogNew"
      td=allianceExistDialogNew:new(3)
    else
      require "luascript/script/game/scene/gamedialog/allianceDialog/allianceExistDialog"                              
      td=allianceExistDialog:new(1,3)
    end
    G_AllianceDialogTb[1]=td
    --[[
    local tbArr={getlocal("alliance_info_title"),getlocal("alliance_function"),getlocal("alliance_list_scene_list")}
    local dialog=td:init("panelBg.png",true,CCSizeMake(600,900),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),tbArr,nil,nil,getlocal("alliance_list_scene_name"),true,3)
    sceneGame:addChild(dialog,3)
    td:tabClick(2)
    if td.playerTab3 ~= nil and base.isAllianceFubenSwitch==1 then
      td.playerTab3:tabClick(3)
    end
    ]]
    require "luascript/script/game/scene/gamedialog/allianceDialog/allianceFuDialog"
    local td=allianceFuDialog:new(4)
      local dialog=td:init("panelBg.png",true,CCSizeMake(600,900),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,nil,nil,getlocal("alliance_duplicate"),true,4)
      sceneGame:addChild(dialog,4)
  end
end

function activityAndNoteDialog:closeAllDialog()
  for k,v in pairs(base.commonDialogOpened_WeakTb) do
    local dialog = base.commonDialogOpened_WeakTb[k]
    if dialog ~= nil then
      dialog:close()
    end
  end
end

function activityAndNoteDialog:gotoByTag(tag, layerNum)
  local dlayerNum=3
    if tag==1 or tag == 10 then
      --"研发科技"
      local bid=3
      local type=8
      local buildVo=buildingVoApi:getBuildiingVoByBId(bid)
      if buildVo and buildVo.status>0 then
        if tag == 1 then
            G_goto(GT_tech, dlayerNum, 1)
        else
            G_goto(GT_tech, dlayerNum)
        end
      else
        local td=smallDialog:new()
        local tabStr = {"\n",getlocal("noBuilding",{getlocal("sample_build_name_08")}),"\n"}
        local dialog=td:init("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,true,true,layerNum+1,tabStr,28,nil)
        sceneGame:addChild(dialog,layerNum+1)
      end
    elseif tag==2 then
      --“建造坦克”
      local bid=11
      local type=6
      local buildVo=buildingVoApi:getBuildiingVoByBId(bid)
      if buildVo and buildVo.status>0 then
        G_goto(GT_tankfactory, dlayerNum, 1)
      else
        local td=smallDialog:new()
        local tabStr = {"\n",getlocal("noBuilding",{getlocal("shipBuilding")}),"\n"}
        local dialog=td:init("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,true,true,layerNum + 1,tabStr,28,nil)
        sceneGame:addChild(dialog,layerNum + 1)
      end
    elseif tag==3 then
      self:closeAllDialog()
      playerVoApi:showPlayerDialog(1,dlayerNum,true)
    elseif tag==4 then
      self:closeAllDialog()
      playerVoApi:showPlayerDialog(2,dlayerNum,true)
    elseif tag==5 then
      	self:closeAllDialog()
      	-- 提升VIP
      	vipVoApi:showRechargeDialog(dlayerNum)
    elseif tag == 6 then
      G_goto(GT_build, dlayerNum, nil, {bid=1})
      
    elseif tag==7 then
      G_gotoTankTuning(GT_tankTuning, layerNum+1, 1)

    elseif tag == 8 then
      self:closeAllDialog()
      local newGiftsState=newGiftsVoApi:hasReward()
      if newGiftsState ~=-1 then
          --七日登录送好礼
		  newGiftsVoApi:showSignMainDialog(dlayerNum)
      end
    elseif tag == 9 then
      self:closeAllDialog()
      vipVoApi:showRechargeDialog(4)
    end
end

function activityAndNoteDialog:doUserHandler()
	if self.noAcTip ~= nil then
		self.noAcTip:setVisible(false)
	end
	if self.noNoteTip ~= nil then
		self.noNoteTip:setVisible(false)
	end

	if self.selectedTabIndex == 0 and activityVoApi.init == true then
		local acLen = SizeOfTable(self.acData or {})
		if acLen == 0 then
			if self.noAcTip ~= nil then
				self.noAcTip:setVisible(true)
			else
				self.noAcTip = GetTTFLabelWrap(getlocal("noActivity"),40,CCSizeMake(G_VisibleSizeWidth - 60,200),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
				self.noAcTip:setAnchorPoint(ccp(0.5,0.5))
				self.noAcTip:setPosition(ccp(G_VisibleSizeWidth/2, G_VisibleSizeHeight/2))
				self.noAcTip:setColor(G_ColorYellowPro)
				self.bgLayer:addChild(self.noAcTip)
			end
		end
	elseif self.selectedTabIndex == 1 then
		local acLen = specialActivityVoApi:getSpecialActivityNum()
		if acLen == 0 then
			if self.noAcTip ~= nil then
				self.noAcTip:setVisible(true)
			else
				self.noAcTip = GetTTFLabelWrap(getlocal("noActivity"),40,CCSizeMake(G_VisibleSizeWidth - 60,200),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
				self.noAcTip:setAnchorPoint(ccp(0.5,0.5))
				self.noAcTip:setPosition(ccp(G_VisibleSizeWidth/2, G_VisibleSizeHeight/2))
				self.noAcTip:setColor(G_ColorYellowPro)
				self.bgLayer:addChild(self.noAcTip)
			end
		end
	elseif self.selectedTabIndex == 2 then
		local acLen = dailyActivityVoApi:getActivityNum()
		if(acLen==0)then
			if self.noAcTip ~= nil then
				self.noAcTip:setVisible(true)
			else
				self.noAcTip = GetTTFLabelWrap(getlocal("noActivity"),40,CCSizeMake(G_VisibleSizeWidth - 60,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
				self.noAcTip:setAnchorPoint(ccp(0.5,0.5))
				self.noAcTip:setPosition(ccp(G_VisibleSizeWidth/2, G_VisibleSizeHeight/2))
				self.noAcTip:setColor(G_ColorYellowPro)
				self.bgLayer:addChild(self.noAcTip)
			end
		end
	elseif self.selectedTabIndex == 3 and noteVoApi.init == true then
		local noteLen = SizeOfTable(noteVoApi:getAllNote())
		if noteLen == 0 then
			if self.noNoteTip ~= nil then
				self.noNoteTip:setVisible(true)
			else
				self.noNoteTip = GetTTFLabelWrap(getlocal("noNote"),40,CCSizeMake(G_VisibleSizeWidth - 60,150),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
				self.noNoteTip:setAnchorPoint(ccp(0.5,0.5))
				self.noNoteTip:setPosition(ccp(G_VisibleSizeWidth/2, G_VisibleSizeHeight/2))
				self.noNoteTip:setColor(G_ColorYellowPro)
				self.bgLayer:addChild(self.noNoteTip)
			end
		end
	end
end

function activityAndNoteDialog:dispose()
	if activityAndNoteDialog2 and activityAndNoteDialog2.dispose then
		activityAndNoteDialog2:dispose()
	end
	self.acNum = nil
	self.noteNum = nil
	self.openDialog = nil -- 当前开着的活动面板
	self.noAcTip = nil
	self.noNoteTip = nil
	self.loadingLb = nil
	self.countNum = nil
	if mainUI then
		mainUI.dialog_acAndNote=nil
	end
	self.menuItemDesc = nil
	self.drewRectFlicker = nil
	self.specialActivityFlickerNum = 0
    self.tv=nil
    self.bgLayer=nil
    self=nil

	G_rp("public/activityEnterIcon/activityEnterIcon3")
	G_rp("public/activityEnterIcon/activityEnterIcon",1)
	G_rp("public/activityEnterIcon/activityEnterIcon2")
	
	G_rp("boatImage/mainUi/activity/speedupDiscImage")
	G_rp("public/acBindBaseLeveling", 1)
	G_rp("public/acPersonnalCzheckPoint", 1)
end

function activityAndNoteDialog:removeSpriteFrames()
	local acRechargeBagVo = activityVoApi:getActivityVo("rechargebag")
	if acRechargeBagVo then
		spriteController:removePlist("boatImage/mainUi/activity/acRechargeBag/acRechargeBag.plist")
		spriteController:removeTexture("boatImage/mainUi/activity/acRechargeBag/acRechargeBag.png")
    end

    local acBenfuqianxianVo = activityVoApi:getActivityVo("benfuqianxian")
	if acBenfuqianxianVo then
		spriteController:removePlist("public/acBenfuqianxian.plist")
	    spriteController:removeTexture("public/acBenfuqianxian.png")
	end
    
    -- local superEquipEventVo = activityVoApi:getActivityVo("superEquipEvent")
    -- if superEquipEventVo then
    --     spriteController:removePlist("public/acSuperEquipEvent.plist")
    --     spriteController:removeTexture("public/acSuperEquipEvent.png")
    -- end
    G_rp("public/acSuperEquipEvent", 1)

    local acChunjiepanshengVo = activityVoApi:getActivityVo("chunjiepansheng")
	if acChunjiepanshengVo then
    	spriteController:removePlist("public/acChunjiepansheng.plist")
		spriteController:removeTexture("public/acChunjiepansheng.png")
    end

    local acOpenyearVo = activityVoApi:getActivityVo("refitPlanT99")
	if acOpenyearVo then
		spriteController:removeTexture("public/acRefitPlan.plist")
		spriteController:removeTexture("public/acRefitPlan.png")
	end

	local acYsylVo = activityVoApi:getActivityVo("yunshiyelian")
	if acYsylVo then
		spriteController:removeTexture("public/acYunshiyelian.plist")
		spriteController:removeTexture("public/acYunshiyelian.png")
    end

    local qunfenglaixiVo = activityVoApi:getActivityVo("qunfenglaixi")
	if qunfenglaixiVo then
		spriteController:removeTexture("public/acFengniaolaixi.plist")
		spriteController:removeTexture("public/acFengniaolaixi.png")
		spriteController:removeTexture("public/acOpenYear.plist")
		spriteController:removeTexture("public/acOpenYear.png")
	end

	local acRechargerebateVo=activityVoApi:getActivityVo("rechargerebate")
    if acRechargerebateVo then
	    CCSpriteFrameCache:sharedSpriteFrameCache():removeSpriteFramesFromFile("public/acrr2.plist")
    end

    --if base.boss == 1 then
     CCSpriteFrameCache:sharedSpriteFrameCache():removeSpriteFramesFromFile("boatImage/mainUi/activity/acKafkaGift.plist")
     CCTextureCache:sharedTextureCache():removeTextureForKey("boatImage/mainUi/activity/acKafkaGift.pvr.ccz")
    --end
    self:removeSpriteFrames2()
    -- activityAndNoteDialog2:removePlist()
    dailyActivityVoApi:addOrRemvoeIcon(2)

 --    if fleetgoVo then
	--     CCSpriteFrameCache:sharedSpriteFrameCache():removeSpriteFramesFromFile("public/fleetgo.plist")
	--     CCTextureCache:sharedTextureCache():removeTextureForKey("public/fleetgo.png")
	-- end

	if greatRouteVoApi:checkOpen()==true then
		CCSpriteFrameCache:sharedSpriteFrameCache():removeSpriteFramesFromFile("public/greatRoute/greatRouteImage.plist")
    	CCTextureCache:sharedTextureCache():removeTextureForKey("public/greatRoute/greatRouteImage.pvr.ccz")
	end

end


function activityAndNoteDialog:removeSpriteFrames2()
	if self.pvrAddTb then
		for k,v in pairs(self.pvrAddTb) do
			if v then
				if type(v) == "table" then
					for k1,v1 in pairs(v) do
						CCSpriteFrameCache:sharedSpriteFrameCache():removeSpriteFramesFromFile(v1..".plist")
					    CCTextureCache:sharedTextureCache():removeTextureForKey(v1..".pvr.ccz")
					end
				else
					CCSpriteFrameCache:sharedSpriteFrameCache():removeSpriteFramesFromFile(v..".plist")
				    CCTextureCache:sharedTextureCache():removeTextureForKey(v..".pvr.ccz")
				end

			end
		end
    
	    self.pvrAddTb = nil
	end
    
    if self.pngAddTb then
		for k,v in pairs(self.pngAddTb) do
			if v then
				if type(v) == "table" then
					for k1,v1 in pairs(v) do
						CCSpriteFrameCache:sharedSpriteFrameCache():removeSpriteFramesFromFile(v1..".plist")
					    CCTextureCache:sharedTextureCache():removeTextureForKey(v1..".png")
					end
				else
					CCSpriteFrameCache:sharedSpriteFrameCache():removeSpriteFramesFromFile(v..".plist")
			        CCTextureCache:sharedTextureCache():removeTextureForKey(v..".png")
				end

			end
		end
		self.pngAddTb = nil
	end
end


