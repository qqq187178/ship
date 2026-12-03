acZhffDialog=smallDialog:new()

function acZhffDialog:new()
	local nc={}
	setmetatable(nc,self)
	self.__index=self
	
	 CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/expeditionImage.plist")
	CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/acTopBkg.plist")
	--配件
	if G_isPressedPkg()==false then
		CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/accessoryImage.plist")
	else
	end
	CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)

	require "luascript/script/config/gameconfig/recallpayCfg"
    local vo=acZhffVoApi:getAcVo()
    local cfg=recallpayCfg["cfg"..vo.version]
    vo:updateSpecialData(cfg)
	return nc
end

-- isXiushi:是否有顶部的修饰
function acZhffDialog:init(parent)
	self.layerNum=3

	local acVo=activityVoApi:getActivityVo("recallpay")
	local cfg=acVo.giftList[acVo.g1][acVo.g2]
	local award = cfg.reward
	local curPrice=cfg.price
	local rewardTb=FormatItem(award,nil,true) or {}
	self.rewardTb=rewardTb
	local bgW=532
	local bgH=591

	self.parent=parent
	self.isTouch=true
    self.isUseAmi=true
	local dialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("PanelHeaderPopup.png",CCRect(168, 86, 10, 10),function()end)
	self.dialogLayer=CCLayer:create()
	self.bgLayer=dialogBg
	self.bgLayer:setOpacity(0)
    self.bgSize=CCSizeMake(bgW,bgH)
	self.bgLayer:setContentSize(self.bgSize)
	self.dialogLayer:addChild(self.bgLayer,1)
	dialogBg:setOpacity(0)
	self.dialogLayer:setTouchPriority(-(self.layerNum-1)*20-1)
	self.dialogLayer:setBSwallowsTouches(true)

	local bkgSp = CCSprite:createWithSpriteFrameName("acRecallpay_bkg.png");
	bkgSp:setAnchorPoint(ccp(0,0))
	self.bgLayer:addChild(bkgSp)

	local goldBkg = LuaCCScale9Sprite:createWithSpriteFrameName("acRecallpay_payBkg.png",CCRect(10, 10, 1, 1),function()end)
	goldBkg:setContentSize(CCSizeMake(G_getLS(235,260),47))
	goldBkg:setAnchorPoint(ccp(0,0))
	goldBkg:setPosition(ccp(70,170))
	self.bgLayer:addChild(goldBkg)

	local goldLb=GetTTFLabel(getlocal("ac_zhff_goldLb"),20)
	goldLb:setAnchorPoint(ccp(0,0))
	goldLb:setPosition(ccp(80,180))
	self.bgLayer:addChild(goldLb)

	local goldLb2=GetBMLabel(curPrice,G_GoldFontSrc,25)
    goldLb2:setAnchorPoint(ccp(0,0))
    goldLb2:setScale(0.5)
    goldLb2:setPosition(ccp(80+goldLb:getContentSize().width+8,170))
    self.bgLayer:addChild(goldLb2)

	local function close()
        PlayEffect(audioCfg.mouseClick)    
        self:close()
    end
    local closeBtnItem = GetButtonItem("acRecallpay_closeBtn1.png","acRecallpay_closeBtn2.png","acRecallpay_closeBtn2.png",close,nil,nil,nil);
    closeBtnItem:setPosition(0,0)
    closeBtnItem:setAnchorPoint(CCPointMake(0,0))
     
    local closeBtn = CCMenu:createWithItem(closeBtnItem)
    closeBtn:setTouchPriority(-(self.layerNum-1)*20-4)
    closeBtn:setPosition(ccp(dialogBg:getContentSize().width-closeBtnItem:getContentSize().width+20,dialogBg:getContentSize().height-closeBtnItem:getContentSize().height+10))
    dialogBg:addChild(closeBtn)
	
	local titleLb=GetTTFLabelWrap(getlocal("ac_zhff_title"),G_getLS(30,20),CCSizeMake(G_VisibleSizeWidth-180,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    titleLb:setAnchorPoint(ccp(0.5,0.5))
	titleLb:setColor(ccc3(101,227,254))
	titleLb:setPosition(ccp(bgW*0.55,bgH-10))
	self.bgLayer:addChild(titleLb)

	self.cellLen=SizeOfTable(rewardTb)
	self.cellH=60
	local function callBack(...)
		return self:eventHandler(...)
	end
	local hd= LuaEventHandler:createHandler(callBack)
	self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(260,220),nil)
	self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-3)
	self.tv:setAnchorPoint(ccp(0,0))
	self.tv:setPosition(ccp(220,230))
	self.tv:setMaxDisToBottomOrTop(120)
	self.bgLayer:addChild(self.tv)

	local timeStr=self:getTime()
	local timeLb=GetTTFLabelWrap(timeStr,20,CCSizeMake(250,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
    timeLb:setAnchorPoint(ccp(0,0.5))
	timeLb:setPosition(ccp(90,50))
	self.bgLayer:addChild(timeLb)
	self.timeLb=timeLb

    local function sureHandler()
        if G_checkClickEnable()==false then
			do
				return
			end
		else
			base.setWaitTime=G_getCurDeviceMillTime() -- 防止两个按钮同时被点击
		end
		PlayEffect(audioCfg.mouseClick)

		local vo=activityVoApi:getActivityVo("recallpay")
		if vo.cr==1 then
			--todo draw
			local function getRawardCallback(fn,data)
		        local ret,sData = base:checkServerData(data)
		        if ret==true then
		        	local awardTb = sData.data.recallpay.reward
					acZhffVoApi:updateData(sData.data.recallpay)
					FormatItem2(awardTb,true,true)
					-- self:updateUI()
		        end
		    end
		    self:daDian(vo.g2+1)
		    socketHelper:active_recallpay_reward(getRawardCallback)
		else
			--todo pay
			self:daDian(1)
			vipVoApi:showRechargeDialog(self.layerNum+1)
		end
    end
    local sureItem=GetButtonItem("acRecallpay_btn2.png","acRecallpay_btn1.png","acRecallpay_btn1.png",sureHandler,2,"",20,11)
    local sureMenu=CCMenu:createWithItem(sureItem);
    self.drawBtn=sureItem
    sureMenu:setPosition(ccp(dialogBg:getContentSize().width-120,50))
    sureMenu:setTouchPriority(-(self.layerNum-1)*20-6);
    dialogBg:addChild(sureMenu)

	local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),function()end)
	touchDialogBg:setTouchPriority(-(self.layerNum-1)*20-1)
	local rect=CCSizeMake(640,G_VisibleSizeHeight)
	touchDialogBg:setContentSize(rect)
	-- touchDialogBg:setOpacity(235)
	touchDialogBg:setPosition(ccp(0,0))
	self.dialogLayer:addChild(touchDialogBg)

	local per=(acVo.ch/acVo.np)*100
	local percentStr=acVo.ch.."/"..acVo.np
	AddProgramTimer(self.bgLayer,ccp(bgW*0.55,100),11,12,percentStr,"acRecallpay_pro2.png","acRecallpay_pro1.png",13,1,1)
    local timerSpriteLv=tolua.cast(self.bgLayer:getChildByTag(11),"CCProgressTimer")
    timerSpriteLv:setPercentage(per)

    local payDescLb=GetTTFLabelWrap(getlocal("ac_zhff_payDesc",{acVo.np}),25,CCSizeMake(bgW-20,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
	payDescLb:setAnchorPoint(ccp(0.5,0.5))
	payDescLb:setColor(ccc3(243,209,92))
	payDescLb:setPosition(ccp(bgW*0.55,130))
	dialogBg:addChild(payDescLb)

    -- timerSpriteLv:setScaleX(1.6)
    -- progressLb:setScaleX(0.6)
    -- loadingBarBg:setScaleX(1.6)
    -- timerSpriteLv:setScaleY(1.3)
    -- progressLb:setScaleY(0.8)
    -- loadingBarBg:setScaleY(1.3)

	self:updateUI()
	self:show()

	sceneGame:addChild(self.dialogLayer,self.layerNum)
	self.dialogLayer:setPosition(getCenterPoint(sceneGame))
	return self.dialogLayer
end

function acZhffDialog:tick()
	if self.timeLb then
		local str=self:getTime()
		self.timeLb:setString(str)
	end
end

function acZhffDialog:updateUI2()
	local function getRawardCallback(fn,data)
        local ret,sData = base:checkServerData(data)
        if ret==true then
            acZhffVoApi:updateData(sData.data.recallpay)
            self:updateUI()
        end
    end
    socketHelper:active_recallpay_refresh(getRawardCallback)
end

function acZhffDialog:updateUI()
	local acVo=activityVoApi:getActivityVo("recallpay")

	if self.tv then
		self.tv:reloadData()
	end

	local drawBtn=tolua.cast(self.drawBtn:getChildByTag(11),"CCLabelTTF")
	if acVo.cr==1 then
		--todo draw
		drawBtn:setString(getlocal("daily_scene_get"))
	else
		drawBtn:setString(getlocal("ac_anniversary2_btn_gocharge"))
	end

	local per=(acVo.ch/acVo.np)*100
	local percentStr=acVo.ch.."/"..acVo.np
	local timerSpriteLv=tolua.cast(self.bgLayer:getChildByTag(11),"CCProgressTimer")
    timerSpriteLv:setPercentage(per)
    local progressLb=tolua.cast(timerSpriteLv:getChildByTag(12),"CCLabelTTF")
    progressLb:setString(percentStr)
end

function acZhffDialog:eventHandler(handler,fn,idx,cel)
  if fn=="numberOfCellsInTableView" then
    return self.cellLen
  elseif fn=="tableCellSizeForIndex" then
    local tmpSize = CCSizeMake(260,self.cellH)
    return  tmpSize
  elseif fn=="tableCellAtIndex" then
    local cell=CCTableViewCell:new()
    cell:autorelease()

    local backSprie=LuaCCScale9Sprite:createWithSpriteFrameName("acTopBkg.png",CCRect(20,20,10,10),function () end)
    backSprie:setContentSize(CCSizeMake(260,self.cellH))
    backSprie:setAnchorPoint(ccp(0,0))
    backSprie:setPosition(ccp(0,0))
    backSprie:setOpacity(0)
    backSprie:setTouchPriority(-(self.layerNum-1)*20-1)

    local function checkTvScroll()
        if self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then
            return true
        else
            return false
        end
    end
    local rd=self.rewardTb[idx+1]
    local icon,iconScale
    G_dayin(rd)
	icon,iconScale=G_getItemIcon(rd,50,true,self.layerNum,checkTvScroll)
	icon:setTouchPriority(-(self.layerNum-1)*20-2)
	icon:setAnchorPoint(ccp(0,0.5))
	icon:setPosition(10,backSprie:getContentSize().height*0.5)
	backSprie:addChild(icon)

	-- local numLb=GetTTFLabel("x"..FormatNumber(v.num),20)
	-- numLb:setAnchorPoint(ccp(1,0))
	-- numLb:setTag(88)
	-- numLb:setScale(1/iconScale)
	-- numLb:setPosition(icon:getContentSize().width-5,5)
	-- icon:addChild(numLb)

	G_showPropDetail2(rd.key,icon,nil,nil,self.layerNum,88,0,rd.type)

	local nameLb=GetTTFLabelWrap(rd.name.."x"..rd.num,18,CCSizeMake(200,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
	nameLb:setAnchorPoint(ccp(0,0.5))
	nameLb:setPosition(ccp(65,backSprie:getContentSize().height*0.5))
	backSprie:addChild(nameLb)

	local acVo=activityVoApi:getActivityVo("recallpay")
	local cfg=acVo.giftList[acVo.g1][acVo.g2]
	local colorIdx=cfg.color[idx+1]
	nameLb:setColor( self:getColorByIndex(colorIdx) )

    cell:addChild(backSprie,1)
    return cell
  elseif fn=="ccTouchBegan" then
    self.isMoved=false
    return true
  elseif fn=="ccTouchMoved" then
    self.isMoved=true
  elseif fn=="ccTouchEnded"  then
  end
end

function acZhffDialog:getColorByIndex(index)
    if index == 2 then
        return G_ColorEquipGreen
    elseif index == 3 then
        return G_ColorEquipBlue
    elseif index == 4 then
        return G_ColorEquipPurple
    elseif index == 5 then
        return G_ColorEquipOrange
    end
    return G_ColorWhite
end

function acZhffDialog:getTime()
	local zeroTime=G_getWeeTs(base.serverTime)
	local totalTime=base.serverTime - zeroTime + 60
	local curHour=math.floor(totalTime/3600)
	local curMin=math.floor((totalTime%3600)/60)
	local curSec=totalTime%60

	-- print(curHour..":"..curMin..":"..curSec)
	curHour=23-curHour
	curMin=59-curMin
	curSec=60-curSec
	-- print("2------"..curHour..":"..curMin..":"..curSec)

	if curMin <0 then
		curMin =0
	end
	if curSec <0 then
		curSec =0
	end

	if curHour <10 then
		curHour ="0"..curHour
	end
	if curMin <10 then
		curMin ="0"..curMin
	end
	if curSec <10 then
		curSec ="0"..curSec
	end

	return getlocal("costTime1",{curHour..":"..curMin..":"..curSec})
end

function acZhffDialog:daDian(type)
 --    点击充值的次数（ac_zhaohuilibao_1）
	-- 领取1档礼包的次数（ac_zhaohuilibao_2）
	-- 领取2档礼包的次数（ac_zhaohuilibao_3）
	-- 领取3档礼包的次数（ac_zhaohuilibao_4）
	-- 领取4档礼包的次数（ac_zhaohuilibao_5）

    local events={}
    if type==1 then
        events={ac_zhaohuilibao_1={type=1,value=1}}
    elseif type==2 then
        events={ac_zhaohuilibao_2={type=1,value=1}}
    elseif type==3 then
        events={ac_zhaohuilibao_3={type=1,value=1}}
    elseif type==4 then
        events={ac_zhaohuilibao_4={type=1,value=1}}
    elseif type==5 then
        events={ac_zhaohuilibao_5={type=1,value=1}}
    elseif type==6 then
        events={ac_zhaohuilibao_6={type=1,value=1}}
    elseif type==7 then
        events={ac_zhaohuilibao_7={type=1,value=1}}
    elseif type==8 then
        events={ac_zhaohuilibao_8={type=1,value=1}}
    elseif type==9 then
        events={ac_zhaohuilibao_9={type=1,value=1}}
    else
    	do return end
    end
    statisticsHelper:behaviorEvents(events)
end

function acZhffDialog:dispose()
	-- mainUI.btnBar3.zhffDialog=nil
	self.bgLayer=nil
	self=nil
end