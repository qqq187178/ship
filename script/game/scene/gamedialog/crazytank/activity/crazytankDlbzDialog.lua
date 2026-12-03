--[[
	轮盘抽奖
]]

local crazytankDlbzDialog = class("crazytankDlbzDialog", commonDialog:new())

function crazytankDlbzDialog:ctor()
    self.clickBtnFlag = false

	self.upHeight   = G_VisibleSizeHeight - 82
    self.width      = G_VisibleSizeWidth
	self.isIphone5  = G_isIphone5()
	self.freeBtn    = nil
	self.lotteryBtn = nil
	self.curRewardlist = {}
	self.rewardTb = {}
	self.getRewardSpTb = {}
	self.poolPosTb = {}
	self.isBegin = false
	self.rewardOldPos = 0
	self.specIdxTb = {[1]=1,[6]=6,[13]=13,[18]=18}
    self.tabType = 1
    self.btnLayerNum = 2
    self.strKeyTb = {
                        bigAwardTip="activity_dlbz_bigAwardTip",
                        nowNum="crazytank_dlbz_leftround",
                        see="activity_dlbz_see",
                        seeDesc="activity_dlbz_see_desc",
                        snatch="activity_dlbz_snatchCanget",
                        snatchNumsIs="snatchNumsIs",
                        snatchOneNums="snatchOneNums",  }

    crazytankVoApi:addShowedDialog(self)
end

function crazytankDlbzDialog:close()
    if self.clickBtnFlag then
        G_SyncData(function()
            crazytankVoApi:sockRequest("get", {}, function ()
                self.super.close(self)

                eventDispatcher:dispatchEvent("crazytank.dialog.refresh", {action = "treasurebox_refresh"})
                eventDispatcher:dispatchEvent("crazytank.dialog.refresh", {action = "resources"})
            end)
        end)
    else
        self.super.close(self)
    end
end

function crazytankDlbzDialog:dispose()
	spriteController:removeTexture("public/acThfb.png")
    spriteController:removePlist("public/acThfb.plist")
    spriteController:removePlist("public/xsjx.plist")
    spriteController:removeTexture("public/xsjx.png")
    spriteController:removePlist("public/acDlbzImage.plist")
    spriteController:removeTexture("public/acDlbzImage.png")
    spriteController:removePlist("public/yellowFlicker.plist")
    spriteController:removeTexture("public/yellowFlicker.png")
    spriteController:removePlist("public/redFlicker.plist")
    spriteController:removeTexture("public/redFlicker.png")

    crazytankVoApi:removeShowedDialog(self)
    
    self = nil
end

function crazytankDlbzDialog:initTableView(  )
    self.panelLineBg:setVisible(false)
    self.panelShadeBg:setVisible(true)

	CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    spriteController:addPlist("public/acydcz_images.plist")
    spriteController:addTexture("public/acydcz_images.png")
	spriteController:addPlist("public/acDlbzImage.plist")
    spriteController:addTexture("public/acDlbzImage.png")
	spriteController:addTexture("public/acThfb.png")
    spriteController:addPlist("public/acThfb.plist")
    spriteController:addPlist("public/xsjx.plist")
    spriteController:addTexture("public/xsjx.png")
    spriteController:addPlist("public/yellowFlicker.plist")
    spriteController:addTexture("public/yellowFlicker.png")
    spriteController:addPlist("public/redFlicker.plist")
    spriteController:addTexture("public/redFlicker.png")
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
	self:initBackground()
	self:initLottery()

	self:initPoolAward()

	local function touchDialog()
		print("touchDialog~~~~now~~~~~~",self.isStop)
		if self.isStop then
			do return end
		end
		self:shwoGetReward()
	end
	self.tDialogHeight = 80
	self.touchDialog = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),touchDialog);
	self.touchDialog:setTouchPriority(-(self.layerNum-1)*20-99)
	self.touchDialog:setContentSize(CCSizeMake(G_VisibleSizeWidth,G_VisibleSizeHeight-self.tDialogHeight))
	self.touchDialog:setOpacity(0)
	self.touchDialog:setIsSallow(true) -- 点击事件透下去
	self.touchDialog:setPosition(ccp(G_VisibleSizeWidth*1.5,(G_VisibleSizeHeight-self.tDialogHeight)*0.5))
	self.bgLayer:addChild(self.touchDialog,99)

    local titleBg = G_addSp3(self.bgLayer, ccp(G_SW * 0.5, G_SH), "crazytank_newCommonTitleBg.png", {anchorCcp = ccp(0.5,1), zorder = 99})
    G_addSp3(self.bgLayer, ccp(G_SW, G_SH), "crazytank_newCommonCloseBtn.png", {anchorCcp = ccp(1,1), zorder = 99})
    G_addLb(titleBg, ccp(G_getW(titleBg) * 0.5, G_getH(titleBg) * 0.5), getlocal("crazytank_search"), 32, {anchorCcp = Anchor.MiddleCenter})

end

function crazytankDlbzDialog:getBgOfTabPosY(tabIndex)
    local offset = 0
    if tabIndex == 0 then
    	if G_getIphoneType() == G_iphone5 then
    		offset = - 140
    	elseif G_getIphoneType() == G_iphoneX then
    		offset = - 200
    	else --默认是 G_iphone4
    		offset = - 40
    	end
    elseif tabIndex == 1 then
    	offset = 170
    elseif tabIndex == 2 then
    	offset = 230
    end
    return G_VisibleSizeHeight + offset
end

function crazytankDlbzDialog:initBackground( )

    --提示
    local strTb, formatTb = {}, {}
    for k = 1, 5 do
        local str = nil
        local format = {}
        if k == 4 then
            local maxNum = crazytankVoApi:getDlbzMaxRoundAddUp()
            local oneNum = crazytankVoApi:getDlbzRound()
            str = getlocal("crazytank_dlbz_tip" .. k, {maxNum / oneNum})
        elseif k == 5 then
            str = getlocal("crazytank_dlbz_tip" .. k, {crazytankVoApi:getCfg().treasuremax})
        else
            str = getlocal("crazytank_dlbz_tip" .. k)
        end

        table.insert(strTb, str)
        table.insert(formatTb, format)
    end
    --提示
    local function showRuleInfo( )
        require "luascript/script/game/scene/gamedialog/tipShowSmallDialog"
        tipShowSmallDialog:showStrInfo(self.layerNum + 1, true, true, nil, 
            getlocal("dialog_title_prompt"),
             strTb, nil, nil, formatTb,nil,nil,{isCrazyTank=true})
    end
    G_createBotton(self.bgLayer,ccp( G_getW(self.bgLayer) - 15, G_getH(self.bgLayer) - 100 ),nil,"menuinfoicon.png","menuinfoicon.png","menuinfoicon.png",showRuleInfo, 
        1, -(self.layerNum - 1) * 20 - 7, 2, nil, ccp(1, 1))

    local clipper = CCClippingNode:create()
    clipper:setContentSize(CCSizeMake(G_VisibleSizeWidth, G_VisibleSizeHeight - 82))
    clipper:setAnchorPoint(ccp(0.5, 1))
    clipper:setPosition(G_VisibleSizeWidth * 0.5, G_VisibleSizeHeight - 82)
    clipper:setStencil(CCDrawNode:getAPolygon(clipper:getContentSize(), 1, 1))
    self.bgLayer:addChild(clipper)

    -- local bgImage = CCSprite:createWithSpriteFrameName("acDlbg_panelBg.jpg")
    -- bgImage:setAnchorPoint(ccp(0.5, 1))
    -- bgImage:setPosition(G_VisibleSizeWidth * 0.5, self:getBgOfTabPosY(self.selectedTabIndex) + 100)
    -- clipper:addChild(bgImage)
    local bgImage = G_addSp_noPlist(clipper, "public/crazytank/acDlbg_panelBg1.jpg", ccp(G_VisibleSizeWidth * 0.5, self:getBgOfTabPosY(self.selectedTabIndex) + 100), {anchorCcp = ccp(0.5, 1)})

	local addPosY,subPosy = 125,190
	if G_getIphoneType() == G_iphone4 then
		addPosY = 130
		subPosy = 175
	end
	local strSize5 = G_isAsia() and 19 or 16

    self:showUpTip(self.bgLayer,ccp(G_VisibleSizeWidth * 0.5 + 20,G_VisibleSizeHeight * 0.5 + addPosY - 3),strSize5,ccp(G_VisibleSizeWidth * 0.5 + 20,G_VisibleSizeHeight * 0.5 + addPosY),strSize5)
    self:showNowNum(self.bgLayer,G_VisibleSizeWidth *0.5 + 140, G_VisibleSizeHeight * 0.5 - subPosy - 62,strSize5)
    self:addExtraAwardBtn()
end

function crazytankDlbzDialog:showUpTip( parent,pos1,strSize,pos2)
    if self.photoUpLb then
        self.photoUpLb:removeFromParentAndCleanup(true)
        self.photoUpLb = nil
    end

    local tipStr = getlocal("crazytank_dlbz_tip") --一句什么话？？？
    local richLbWidth = 330
    local kccType = kCCTextAlignmentCenter
    local photoUpLb = G_getRichTextLabel(tipStr, {G_ColorWhite,G_ColorYellowPro2}, strSize, richLbWidth, kccType, kCCVerticalTextAlignmentTop)
    photoUpLb:setAnchorPoint(ccp(0.5,1))
    photoUpLb:setPosition(pos1)
    parent:addChild(photoUpLb,2)
    self.photoUpLb = photoUpLb
    local photoUpBg = LuaCCScale9Sprite:createWithSpriteFrameName("allianceHeaderBg.png",CCRect(60,20,1,1),function ()end)
    photoUpBg:setAnchorPoint(ccp(0.5,1))
    photoUpBg:setOpacity(100)
    photoUpBg:setContentSize(CCSizeMake(330,photoUpLb:getContentSize().height + 6))
    photoUpBg:setPosition(pos2)
    self.bgLayer:addChild(photoUpBg,1)

    photoUpLb:setRotation(7)
    photoUpBg:setRotation(7)
end

function crazytankDlbzDialog:showNowNum(parent,posx,posy,strSize)
    if self.nowNumLb then
        self.nowNumLb:removeFromParentAndCleanup(true)
        self.nowNumLb = nil
    end

    local leftNum = crazytankVoApi:getDailyLeftLotteryNum()
    local nowNumLb = GetTTFLabel(getlocal(self.strKeyTb["nowNum"],{leftNum}),strSize or 20)
    
    nowNumLb:setPosition(posx,posy)
    nowNumLb:setAnchorPoint(ccp(1,0.5))
    nowNumLb:setRotation(7)
    parent:addChild(nowNumLb)
    self.nowNumLb = nowNumLb
end

function crazytankDlbzDialog:initLottery( )

	local cost=crazytankVoApi:getDlbzLotteryCost()
	local btnPosY = (G_getIphoneType() == G_iphone4 and 175 or 225) - 12
    local function lotteryHandler()
        self:lotteryHandler()
    end
    local pos = ccp(G_VisibleSizeWidth * 0.5,btnPosY )

    self.freeBtn=self:getLotteryBtn(1,pos,lotteryHandler)
    self.lotteryBtn=self:getLotteryBtn(1,pos,lotteryHandler,cost)

    local tipAddPosy = G_getIphoneType() == G_iphone4 and 4 or 0

    local getAwardTip = GetTTFLabelWrap(" ",G_isAsia() and 19 or 15,CCSizeMake(410,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentTop)--,"Helvetica-bold")
    getAwardTip:setAnchorPoint(ccp(0.5,1))
    getAwardTip:setColor(G_ColorYellowPro2)
    getAwardTip:setPosition(pos.x,pos.y - self.lotteryBtn:getContentSize().height * 0.5 + tipAddPosy)
    self.bgLayer:addChild(getAwardTip,1)
    self.getAwardTip = getAwardTip

    local awardTipBg=CCSprite:createWithSpriteFrameName("allianceHeaderBg.png")
    awardTipBg:setAnchorPoint(ccp(0.5,1))
    awardTipBg:setScaleX(370/awardTipBg:getContentSize().width)
    awardTipBg:setScaleY((getAwardTip:getContentSize().height + 4)/awardTipBg:getContentSize().height)
    awardTipBg:setPosition(pos.x - 5,pos.y - self.lotteryBtn:getContentSize().height * 0.5 + 4 + tipAddPosy)
    awardTipBg:setOpacity(120)
    self.bgLayer:addChild(awardTipBg)
    self.awardTipBg = awardTipBg
    awardTipBg:setVisible(false)

    local logPosy = G_getIphoneType() == G_iphone4 and -40 or 10

    logPosy = G_getH(self.bgLayer) - 115
    logPosx = 30
    self:showLogBtn(self.bgLayer,logPosy,logPosx)
end
function crazytankDlbzDialog:getLotteryBtn(num,pos,callback,cost)
    local btnZorder,btnFontSize=2, G_getLS(25, 20)
    local function lotteryHandler()
        if G_checkClickEnable()==false then
            do return end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        --PlayEffect(audioCfg.mouseClick)
        if callback then
            callback()
        end
    end
    local lotteryBtn
    local btnScale=1
    if cost then

        lotteryBtn=GetButtonItem("crazytank_newBtn2.png","crazytank_newBtn2.png","crazytank_newBtn2.png",lotteryHandler,nil,getlocal(self.strKeyTb["snatchOneNums"],{num}),btnFontSize/btnScale,11)
        local costLb=GetTTFLabel(tostring(cost),G_getLS(22, 18))--,true)
        costLb:setAnchorPoint(ccp(1,0.5))
        -- costLb:setColor(G_ColorYellowPro)
        costLb:setScale(1/btnScale)
        lotteryBtn:addChild(costLb)
        self.costLb = costLb
        local costSp=CCSprite:createWithSpriteFrameName("commonPropIcon_crazytank_p2.png")
        costSp:setAnchorPoint(ccp(0,0.5))
        costSp:setScale(1/btnScale * 0.4 )
        lotteryBtn:addChild(costSp)
        self.costIcon = costSp
        local lbWidth=costLb:getContentSize().width+costSp:getContentSize().width+10
        costLb:setPosition(lotteryBtn:getContentSize().width * 0.5 + 5, lotteryBtn:getContentSize().height+costLb:getContentSize().height * 0.5 + 8)
        costSp:setPosition(lotteryBtn:getContentSize().width * 0.5 + 15,costLb:getPositionY())
    else
        lotteryBtn=GetButtonItem("crazytank_newBtn2.png","crazytank_newBtn2.png","crazytank_newBtn2.png",lotteryHandler,nil,getlocal("daily_lotto_tip_2"),btnFontSize/btnScale,11)
    end
    lotteryBtn:getChildByTag(11):setColor(ccc3(0,0,0))
    lotteryBtn:setScale(btnScale)
    local lotteryMenu=CCMenu:createWithItem(lotteryBtn)
    lotteryMenu:setTouchPriority(-(self.layerNum-1)*20-4)
    lotteryMenu:setPosition(pos)
    self.bgLayer:addChild(lotteryMenu,btnZorder)


    return lotteryBtn
end
function crazytankDlbzDialog:showActionLayer(callback)
	self.isBegin = true
end
function crazytankDlbzDialog:lotteryHandler()
    if crazyTankGuideMgr.isGuiding and crazyTankGuideMgr.curStep == 186 then
        crazyTankGuideMgr:endNewGuid()
    end
    
	self.curRewardlist = {}
	self.curPt         = 0
	self.curPoint      = {}
	self.curPoolReward ,self.addBigAward = {},{}
	self.isStop = false
    local function realLottery(num,cost)

        crazytankVoApi:sockRequest("active.mine", {}, function(data)
            self.clickBtnFlag = true
            self.touchDialog:setPosition(ccp(G_VisibleSizeWidth*0.5,(G_VisibleSizeHeight-self.tDialogHeight)*0.5))

            self.curRewardlist = crazytankVoApi:FormatItem(data.reward) --飘奖励
            
            self.rewardPos, self.curPoolReward = crazytankVoApi:getDlbzRewardIndex()
            
            self.addBigAward  = crazytankVoApi:getExtraRewardTb( )

            self.ftNum = 0
            self.pointCount = 0

            self:refreshLotteryBtn()
            
            if self.curRewardlist and type(self.curRewardlist)=="table" then
                self:showActionLayer()---加自己的动画
            end           
 
        end)
    end

    local costNum = crazytankVoApi:getDlbzLotteryCost()
    local cost,num=0,1

    if crazytankVoApi:getR1()<costNum then
        local tipStr = getlocal("crazytank_dlbz_no")
        --飘字
        smallDialog:showTipsDialog("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10),
                tipStr, 28)
        do return end
    else
        local keyName= "crazytankDlbz"
        local function sureClick()
            realLottery(num,costNum)
        end
        local function secondTipFunc(sbFlag)
            local sValue=base.serverTime .. "_" .. sbFlag
            G_changePopFlag(keyName,sValue)
        end
        if costNum and costNum>0 then
            if G_isPopBoard(keyName) then
                self.secondDialog=G_showSecondConfirm(self.layerNum+1,true,true,getlocal("dialog_title_prompt"),
                                    getlocal("crazytank_dlbz_tip_des",{costNum}),true,sureClick,secondTipFunc,nil,nil,nil,nil,nil,nil,nil,nil,nil,nil,"crazyTank")
            else
                sureClick()
            end
        else
            sureClick()
        end
    end
end

function crazytankDlbzDialog:shwoGetReward( )
	self.isBegin = false
	self.isStop = true

    -- print("self.rewardPos===>>>",self.rewardPos)

    if self.specIdxTb and self.specIdxTb[self.rewardPos] then
        self.acFlicker:setContentSize(CCSizeMake(self.specWidth, self.specWidth))
	else	
        self.acFlicker:setContentSize(CCSizeMake(self.cusWidth, self.cusWidth))
	end
    self.acFlicker:setPosition(self.rewardTb[self.rewardPos]:getPositionX(),self.rewardTb[self.rewardPos]:getPositionY())

    self.rewardOldPos = 0

    local function delayCall( )
	    	self.touchDialog:setPosition(ccp(G_VisibleSizeWidth*1.5,(G_VisibleSizeHeight-self.tDialogHeight)*0.5))
		    local function showEndHandler()
		    	local function getEnd( )
                    crazytankVoApi:clearDlbzGetRewardIndex()
		    		G_showRewardTip(self.curRewardlist,true)
		    		self:refreshLotteryBtn()
		    		self:addExtraAwardBtn()
		    	end

		    	if not self.addBigAward then
			        getEnd()
			    else
			    	local descStr = getlocal(self.strKeyTb["bigAwardTip"])
			        local titleStr = getlocal("acDlbz_biggAwardStr")
			        local needTb = {"dlbz",titleStr,descStr,self.addBigAward,getEnd}
                    crazytankVoApi:openTBListDialog(self.layerNum+1, needTb)
			    end
		    end
		    
            showEndHandler()
	end
	local delayT = CCDelayTime:create(1)
	local delayCalll = CCCallFuncN:create(delayCall)
	local arr = CCArray:create()
	arr:addObject(delayT)
	arr:addObject(delayCalll)
	local seq = CCSequence:create(arr)
	self.acFlicker:runAction(seq)
end

function crazytankDlbzDialog:refreshLotteryBtn( )
	local cost=crazytankVoApi:getDlbzLotteryCost()
	if cost then
		self.costLb:setString(cost)
	end
	if self.freeBtn and self.lotteryBtn then
		if crazytankVoApi:getDlbzLotteryCost() == 0 then
			self.freeBtn:setVisible(true)
			self.lotteryBtn:setVisible(false)
		else
			self.freeBtn:setVisible(false)
			self.lotteryBtn:setVisible(true)
		end

        local leftNum = crazytankVoApi:getDailyLeftLotteryNum()
        if leftNum == 0 then
            self.freeBtn:setEnabled(false)
            self.lotteryBtn:setEnabled(false)
        else
            self.freeBtn:setEnabled(true)
            self.lotteryBtn:setEnabled(true)
        end
	end
	if self.nowNumLb then
        local leftNum = crazytankVoApi:getDailyLeftLotteryNum()
		self.nowNumLb:setString(getlocal(self.strKeyTb["nowNum"],{leftNum}))
	end

	local poolTb = crazytankVoApi:getPoolReward()

    for i=1,SizeOfTable(poolTb) do
        if self.getRewardSpTb and self.getRewardSpTb[i] then
            local isVis = crazytankVoApi:getEndRewardTb(i) and true or false
            self.getRewardSpTb[i]:setVisible(isVis)
        end
    end
    self.acFlicker:setPosition(self.poolPosTb[1])
    if self.rewardTb[1] and tolua.cast(self.rewardTb[1], "LuaCCSprite") then
        local useWidth = self.rewardTb[1]:getContentSize().height + 20
        self.acFlicker:setContentSize(CCSizeMake(useWidth, useWidth))    
    end

end

function crazytankDlbzDialog:showLogBtn(boardBg,logBtnPosy,logBtnPosx)
	local function logHandler()

        crazytankVoApi:sockRequest("active.minelog", {}, function (data)

            local rewardLog= {}
            if data.log and next(data.log) then
                for _, value in ipairs(data.log) do
                    table.insert(rewardLog,{rCount=value[1],reward= crazytankVoApi:FormatItem(value[3]) ,time=value[2]})
                end
            end

            if rewardLog and SizeOfTable(rewardLog)>0 then
                local logList={}
                for k,v in pairs(rewardLog) do
                    local rCount,reward,time=v.rCount,v.reward,v.time
                    local title={getlocal(self.strKeyTb["snatchNumsIs"],{rCount})}
                    local content={{reward}}
                    local log={title=title,content=content,ts=time}
                    table.insert(logList,log)
                end
                local logNum=SizeOfTable(logList)
                require "luascript/script/game/scene/gamedialog/activityAndNote/acCjyxSmallDialog"
                acCjyxSmallDialog:showLogDialog("crazytank_sdbg1.png",CCSizeMake(550,G_VisibleSizeHeight-300),CCRect(185, 80, 2, 2),{getlocal("activity_customLottery_RewardRecode"),G_ColorWhite},logList,false,self.layerNum+1,nil,true,10,true,false,"crazyTank")
            else
                smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("activity_tccx_no_record"),30)
            end
        end)
    end
    local logBtnStr1 = "bless_record.png"
    local btnScale,priority = 0.6,-(self.layerNum-1)*20-3
    local logBtn,logMenu = G_createBotton(boardBg,ccp(logBtnPosx,logBtnPosy),nil,logBtnStr1,logBtnStr1,logBtnStr1,logHandler,btnScale,priority,nil,nil,ccp(0,0.5))

    local logBg=LuaCCScale9Sprite:createWithSpriteFrameName("allianceHeaderBg.png",CCRect(60,20,1,1),function ()end)
    logBg:setAnchorPoint(ccp(0.5,1))
    logBg:setOpacity(50)
    logBg:setContentSize(CCSizeMake(logBtn:getContentSize().width + 30,40))
    logBg:setPosition(ccp(logBtn:getContentSize().width * 0.5,15))
    logBg:setScale(0.8/logBtn:getScale())

    logBtn:addChild(logBg)
    local strSize4 = G_isAsia() and 24 or 17
    local logLb=GetTTFLabelWrap(getlocal("serverwar_point_record"),strSize4,CCSize(100,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)--,"Helvetica-bold")
    logLb:setPosition(logBg:getContentSize().width/2,logBg:getContentSize().height/2)
    logBg:addChild(logLb)
end

------------------------------------------------------------------------------------------
function crazytankDlbzDialog:initPoolAward()
	local poolTb = crazytankVoApi:getPoolReward()
	local upPos = G_VisibleSizeHeight - 230
	if G_getIphoneType() == G_iphone4 then
		upPos = upPos + 20
	end
	
	local G_w,G_h = G_VisibleSizeWidth,G_VisibleSizeHeight
	local startPox = 40
	local basePosx,baseNum = 0.12,0.15

	local posxTb = {basePosx * G_w - 10, (basePosx + baseNum) * G_w + 3, (basePosx + baseNum*2) * G_w + 3, (basePosx + baseNum*3) * G_w + 3, (basePosx + baseNum*4) * G_w + 3, (basePosx + baseNum*5) * G_w + 15,
		(basePosx + baseNum*5) * G_w + 25,(basePosx + baseNum*5) * G_w + 25,(basePosx + baseNum*5) * G_w + 25,(basePosx + baseNum*5) * G_w + 25,(basePosx + baseNum*5) * G_w + 25,(basePosx + baseNum*5) * G_w + 25,
		(basePosx + baseNum*5) * G_w + 15, (basePosx + baseNum*4) * G_w + 3, (basePosx + baseNum*3) * G_w + 3, (basePosx + baseNum*2) * G_w + 3, (basePosx + baseNum) * G_w + 3, basePosx * G_w - 10, 
		basePosx * G_w - 20, basePosx * G_w - 20, basePosx * G_w - 20, basePosx * G_w - 20, basePosx * G_w - 20, basePosx * G_w - 20
					}
	local bsPosy2 = 133
	local bsPosy3 = 20
	local bsPosy4 = 5
    if G_getIphoneType() == G_iphoneX then
        bsPosy3 = 0
	elseif G_getIphoneType() == G_iphone4 then
		bsPosy2 = 115
		bsPosy3 = 20
		bsPosy4 = 10
	end
    local iconUseScaleSzie, specWidth, numFontSize = 80, 100, 18
    local iconOldScale = 1

    self.specWidth, self.cusWidth = specWidth + 20, iconUseScaleSzie + 20 

	local posyTb = {upPos - 10,upPos,upPos,upPos,upPos,upPos - 10,
					upPos - bsPosy2 ,upPos - bsPosy2 * 2 + bsPosy3,upPos - bsPosy2 * 3 + bsPosy3 * 2,upPos - bsPosy2 * 4 + bsPosy3 * 3,upPos - bsPosy2 * 5 + bsPosy3 * 4,upPos - bsPosy2 * 6 + bsPosy3 * 5,
					upPos - bsPosy2 * 7 + bsPosy3 * 5 + bsPosy4,upPos - bsPosy2 * 7 + bsPosy3 * 5 + bsPosy4,upPos - bsPosy2 * 7 + bsPosy3 * 5 + bsPosy4,upPos - bsPosy2 * 7 + bsPosy3 * 5 + bsPosy4,upPos - bsPosy2 * 7 + bsPosy3 * 5 + bsPosy4,upPos - bsPosy2 * 7 + bsPosy3 * 5 + bsPosy4,
					upPos - bsPosy2 * 6 + bsPosy3 * 5,upPos - bsPosy2 * 5 + bsPosy3 * 4,upPos - bsPosy2 * 4 + bsPosy3 * 3,upPos - bsPosy2 * 3 + bsPosy3 * 2,upPos - bsPosy2 * 2 + bsPosy3,upPos - bsPosy2 ,
					}

	for i=1,SizeOfTable(poolTb) do
		local item = poolTb[i]
		local function callback()
            local function closeFun() end 
            return true--G_showNewPropInfo(self.layerNum+1,true,nil,closeFun,item,nil,nil,nil,nil,true)
		end

        local iconWidth = iconUseScaleSzie
        if self.specIdxTb[i] then
            iconWidth = specWidth
        end
        local icon = G_getItemIcon2(item, iconWidth, true, self.layerNum, nil, {priority = -(self.layerNum - 1) * 20 - 4, numFormat = true, fontSize = numFontSize})
		-- local icon,scale=G_getItemIcon(item,iconUseScaleSzie,false,self.layerNum,callback,nil)
		self.bgLayer:addChild(icon,3)
		icon:setPosition(posxTb[i],posyTb[i])
		self.poolPosTb[i] = ccp(posxTb[i],posyTb[i])
		self.rewardTb[i] = icon

        crazytankVoApi:specicalMarkShow(icon, i, iconWidth / 80)

		local noChoseItSp = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),function()end)
		noChoseItSp:setContentSize(CCSizeMake(icon:getContentSize().width - 4, icon:getContentSize().height - 4))
		noChoseItSp:setPosition(getCenterPoint(icon))
		noChoseItSp:setOpacity(240)
		icon:addChild(noChoseItSp,5)
		self.getRewardSpTb[i] = noChoseItSp

		if not crazytankVoApi:getEndRewardTb(i) then
			noChoseItSp:setVisible(false)
		end
	end

	if self.rewardTb[1] then
		self.acFlicker = LuaCCScale9Sprite:createWithSpriteFrameName("equipSelectedRect.png",CCRect(20,20,80,80),function()end)
		self.acFlickerWidth = self.acFlicker:getContentSize().width
		self.bgLayer:addChild(self.acFlicker,5)
	end

    crazytankVoApi:clearDlbzGetRewardIndex()
	self:refreshLotteryBtn()
end

function crazytankDlbzDialog:fastTick( )
	
	if self.isBegin then
		self.ftNum = self.ftNum + 1

		if self.pointCount < 24 then
			if self.ftNum % 5 == 0 then
                --PlayEffect(audioCrazypetCfg.findGold)
				self.pointCount = self.pointCount + 1
				
				
				self.rewardOldPos = self.rewardOldPos+1 > 24 and 1 or (self.rewardOldPos + 1)
				self.acFlicker:setPosition(self.poolPosTb[self.rewardOldPos])
				if self.specIdxTb and self.specIdxTb[self.rewardOldPos] then
					-- self.acFlicker:setScale(100 / self.acFlickerWidth)
                    self.acFlicker:setContentSize(CCSizeMake(self.specWidth, self.specWidth))
				else
					-- self.acFlicker:setScale(80 / self.acFlickerWidth)	
                    self.acFlicker:setContentSize(CCSizeMake(self.cusWidth, self.cusWidth))
				end
			end
		else
			if self.ftNum % 8 == 0 then
				self.pointCount = self.pointCount + 1

				if self.rewardOldPos == self.rewardPos then
					self.beginAction = false

						if self.specIdxTb and self.specIdxTb[self.rewardOldPos] then
							-- self.acFlicker:setScale(100 / self.acFlickerWidth)
                            self.acFlicker:setContentSize(CCSizeMake(self.specWidth, self.specWidth))
						else
							-- self.acFlicker:setScale(80 / self.acFlickerWidth)	
                            self.acFlicker:setContentSize(CCSizeMake(self.cusWidth, self.cusWidth))
						end

					self:shwoGetReward()
				else
					--PlayEffect(audioCrazypetCfg.findGold)
					self.rewardOldPos = self.rewardOldPos+1 > 24 and 1 or (self.rewardOldPos + 1)
					self.acFlicker:setPosition(self.poolPosTb[self.rewardOldPos])
						if self.specIdxTb and self.specIdxTb[self.rewardOldPos] then
							-- self.acFlicker:setScale(100 / self.acFlickerWidth)
                            self.acFlicker:setContentSize(CCSizeMake(self.specWidth, self.specWidth))
						else
							-- self.acFlicker:setScale(80 / self.acFlickerWidth)	
                            self.acFlicker:setContentSize(CCSizeMake(self.cusWidth, self.cusWidth))
						end
				end
			end
		end

	end
end

function crazytankDlbzDialog:tick()

end

function crazytankDlbzDialog:addExtraAwardBtn(parent)
    local showExtraAward,needNum,isChange = crazytankVoApi:getCurExtraRewardToShow()
    if self.extraAwardBtn and isChange then
        if self.circelAc and self.circelAc.stop then
            self.circelAc:stop()
            self.circelAc = nil
        end
        self.extraLb = nil
        self.extraAwardBtn:removeFromParentAndCleanup(true)
        self.extraAwardBtn = nil
    elseif self.extraAwardBtn or not showExtraAward then
        if self.extraLb then
            local extraStr = (needNum and needNum > 0) and getlocal(self.strKeyTb["snatch"],{needNum}) or getlocal("activity_vipAction_had")
            self.extraLb:setString(extraStr)
        end
        do return end
    end
    local backFunc = function()
        if crazyTankGuideMgr.isGuiding and crazyTankGuideMgr.curStep == 185 then
            crazyTankGuideMgr:setGuideStepField(186, self.freeBtn)
            crazyTankGuideMgr:toNextStep()
        end
    end
    local function openToShow(  )
        --PlayEffect(audioCfg.mouseClick)
        local descStr = getlocal(self.strKeyTb["seeDesc"])
        local titleStr = getlocal(self.strKeyTb["see"])
        local awardNums = crazytankVoApi:getExtraRewardTbNums()
        local needTb = { "crazytankDlbz",titleStr,descStr,awardNums, backFunc}

        crazytankVoApi:openTBListDialog(self.layerNum+1, needTb)
    end 

    local icon,scale = G_getItemIcon(showExtraAward,self.ver == 4 and 80 or 90,false,self.layerNum, openToShow,nil)
    icon:setTouchPriority(-(self.layerNum-1)*20-3)
    self.bgLayer:addChild(icon)
    icon:setRotation(8)
    icon:setPosition(G_VisibleSizeWidth * 0.5 - 100,G_VisibleSizeHeight * 0.5 + 40)
    
    self.extraAwardBtn = icon
    G_addRectFlicker(icon,icon:getContentSize().width / 80, icon:getContentSize().height / 80)
    local numLb = GetTTFLabel("x" .. FormatNumber(showExtraAward.num),20)
    numLb:setAnchorPoint(ccp(1,0))
    icon:addChild(numLb,4)
    numLb:setPosition(icon:getContentSize().width-5, 5)
    numLb:setScale(1/scale)

    local numBg=LuaCCScale9Sprite:createWithSpriteFrameName("BlackBg.png",CCRect(2,2,2,2),function ()end)
    numBg:setAnchorPoint(ccp(1,0))
    numBg:setContentSize(CCSizeMake(numLb:getContentSize().width*numLb:getScale()+5,numLb:getContentSize().height*numLb:getScale()-5))
    numBg:setPosition(ccp(icon:getContentSize().width-5,5))
    numBg:setOpacity(150)
    icon:addChild(numBg,3)

    local addLbSize = G_isAsia() and 0 or 6
    local extraStr = (needNum and needNum > 0) and getlocal(self.strKeyTb["snatch"],{needNum}) or getlocal("activity_vipAction_had")
    local extraLb = GetTTFLabel(extraStr,G_isAsia() and 21 or 19)
    extraLb:setAnchorPoint(ccp(0.5,1))
    if extraLb:getContentSize().width > 88 + addLbSize then
        extraLb:setScale((88 + addLbSize) /extraLb:getContentSize().width)
    end
    extraLb:setPosition(47,-1)
    icon:addChild(extraLb,1)
    self.extraLb = extraLb
    local extraLbBg = CCSprite:createWithSpriteFrameName("BlackBg.png")
    extraLbBg:setAnchorPoint(ccp(0.5,1))
    extraLbBg:setOpacity(150)
    extraLbBg:setScaleX((92 + addLbSize) /extraLbBg:getContentSize().width)
    extraLbBg:setScaleY( (extraLb:getContentSize().height + 2) /extraLbBg:getContentSize().height )
    extraLbBg:setPosition(47,1)
    icon:addChild(extraLbBg)

    local magnifierNode = CCNode:create()
    magnifierNode:setScale(0.3)
    magnifierNode:setAnchorPoint(ccp(0.5, 0.5))
    icon:addChild(magnifierNode)
    magnifierNode:setPosition(60,50)

    local circelCenter = getCenterPoint(magnifierNode)
    local radius, rt, rtimes = 5, 2, 2
    local magnifierSp = CCSprite:createWithSpriteFrameName("ydcz_magnifier.png")
    magnifierSp:setPosition(circelCenter)
    magnifierNode:addChild(magnifierSp)
    
    local acArr = CCArray:create()
    local moveTo = CCMoveTo:create(0.5, ccp(magnifierNode:getContentSize().width / 2, radius))
    local function rotateBy()
        G_requireLua("componet/CircleBy")
        self.circelAc = CircleBy:create(magnifierSp, rt, circelCenter, radius, rtimes)
    end
    local function removeRotateBy()
        if self.circelAc and self.circelAc.stop then
            self.circelAc:stop()
        end
    end
    local moveTo2 = CCMoveTo:create(0.5, ccp(magnifierNode:getContentSize().width / 2, magnifierNode:getContentSize().height / 2))
    local delay = CCDelayTime:create(1)
    acArr:addObject(moveTo)
    acArr:addObject(CCCallFunc:create(rotateBy))
    acArr:addObject(CCDelayTime:create(rt))
    acArr:addObject(CCCallFunc:create(removeRotateBy))
    acArr:addObject(moveTo2)
    acArr:addObject(delay)
    local seq = CCSequence:create(acArr)
    magnifierSp:runAction(CCRepeatForever:create(seq))

    if crazyTankGuideMgr.isGuiding and crazyTankGuideMgr.curStep == 182 then
        crazyTankGuideMgr:setGuideStepField(183, icon)
        crazyTankGuideMgr:toNextStep()
    end
end


return crazytankDlbzDialog