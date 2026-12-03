-- 活动云春游 第1页 （配置3）
acYcyDialogTab1_v3={}

function acYcyDialogTab1_v3:new()
	local nc={}
	setmetatable(nc,self)
	self.__index=self
    G_ap("public/acYcy/acYcyV3")
	return nc
end

function acYcyDialogTab1_v3:init(layerNum,parent)
    self.bgLayer=CCLayer:create()
	self.layerNum=layerNum
	self.parent=parent

	self:initContent()

	return self.bgLayer
end

function acYcyDialogTab1_v3:initContent()
	
	local posY = acYcyVoApi:getContentPosY()
	local config = acYcyVoApi:getCfg()

    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    local jpgBgSp =CCSprite:create("public/acYcy/acYcy_v3_tab1Bg.jpg")
    local bottomBg = CCSprite:create("public/allianceDomain/aD_contentBg.jpg")
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    jpgBgSp:setAnchorPoint(ccp(0.5,1))
    jpgBgSp:setPosition(G_VisibleSizeWidth/2,G_SH-200)
    self.bgLayer:addChild(jpgBgSp)

    bottomBg:setAnchorPoint(ccp(0.5,1))
    bottomBg:setPosition(G_VisibleSizeWidth/2,jpgBgSp:getPositionY()-jpgBgSp:getContentSize().height)
    local bgScaleY = bottomBg:getPositionY()/bottomBg:getContentSize().height
    bottomBg:setScaleY(bgScaleY)
    self.bgLayer:addChild(bottomBg)

	local function clickHandler(p1,p2,tag)
        if acYcyVoApi:checkHasAlliance()==false then
            do return end
        end
		local function closeCallBack()
            self:refreshPicScheduleTimer()
		end
		acYcyVoApi:showAddColorSmallDialog(self.layerNum+1,self,closeCallBack,tag)
	end
    local iconPosX = G_VisibleSizeWidth/2 + 90
    local iconPosY = posY 
    self.scheduleTimerTb = {}
	-- 铺旅游图片
	for k=1,config.picLimit do
		local iconSp = LuaCCSprite:createWithSpriteFrameName("acYcy_v3_sPic"..k..".png",clickHandler)
		iconSp:setAnchorPoint(ccp(0.5,0.5))
		iconSp:setPosition(iconPosX+(1-k%2)*(iconSp:getContentSize().width),iconPosY-iconSp:getContentSize().height/2)
		iconSp:setTag(k)
		iconSp:setTouchPriority(-(self.layerNum-1)*20-5)
		self.bgLayer:addChild(iconSp)

        local per = acYcyVoApi:getTravelColorSchedule(k)
        if per<1 then
            iconSp:setColor(G_ColorBlack)
            iconSp:setOpacity(230)

            -- 上色进度
            local scheduleTimer = AddProgramTimer(iconSp,ccp(iconSp:getContentSize().width/2-7,8),110,120,nil,"acYcy_picBarBg.png","acYcy_picBar.png",130)
            scheduleTimer:setPercentage(per*100)
            local scheduleTimerBg = iconSp:getChildByTag(130)
            
            local percentLb = GetTTFLabel((per*100).."%",16)
            percentLb:setAnchorPoint(ccp(0,0))
            percentLb:setPosition(10,scheduleTimer:getPositionY()+scheduleTimer:getContentSize().height/2+3)
            percentLb:setColor(G_PropertyColor23)
            iconSp:addChild(percentLb)
            scheduleTimer.percentLb = percentLb
            scheduleTimer.iconSp = iconSp
            scheduleTimer.timerBg = scheduleTimerBg
            self.scheduleTimerTb[k] = scheduleTimer
        end

        if k%2==0 then
            iconPosY = iconPosY - iconSp:getContentSize().height - 8
            iconPosX = iconPosX - 12
        end
	end

    local function operateHandler()
        PlayEffect(audioCfg.mouseClick)
        if acYcyVoApi:checkHasAlliance()==false then
            do return end
        end
        acYcyVoApi:showRankSmallDialog(self.layerNum+1,self)
    end
    local btnItem=GetButtonItem6("acYcy_rankBtn.png",operateHandler)
    btnItem:setAnchorPoint(ccp(0,1))
    btnItem:setPosition(30,posY-20)

    local btnMenu=CCMenu:createWithItem(btnItem)
    btnMenu:setTouchPriority(-(self.layerNum-1)*20-6)
    btnMenu:setPosition(ccp(0,0))
    self.bgLayer:addChild(btnMenu)

	self:initBuyProp()

end

function acYcyDialogTab1_v3:refreshPicScheduleTimer()
    if self.scheduleTimerTb then
        for k,v in pairs(self.scheduleTimerTb) do
            local per = acYcyVoApi:getTravelColorSchedule(k)
            if per>=1 then
                if v.iconSp then
                    v.iconSp:setColor(G_ColorWhite)
                    v.iconSp:setOpacity(255)
                end
                if v.percentLb then
                    v.percentLb:removeFromParentAndCleanup(true)
                end
                if v.timerBg then
                    v.timerBg:removeFromParentAndCleanup(true)
                end
                v:removeFromParentAndCleanup(true)
                self.scheduleTimerTb[k] = nil
            else
                v:setPercentage(per*100)
                if v.iconSp then
                    v.iconSp:setColor(G_ColorBlack)
                    v.iconSp:setOpacity(230)
                end
                if v.percentLb then
                    v.percentLb:setString((per*100).."%")
                end
            end
        end
    end
end

function acYcyDialogTab1_v3:initBuyProp()

    local posY = acYcyVoApi:getContentPosY()
    local sy = posY - 453
    local pageCount=acYcyVoApi:getGiftNum()

    self.lList={}
    for i=1,pageCount do
        local layer=self:getGiftLayer(sy,i)
        layer:setPosition(0,0)
        self.bgLayer:addChild(layer,1)
        self.lList[i]=layer
    end
    require "luascript/script/componet/pageDialog"
    self.upLayer=pageDialog:new()
    local page=1
    self.pageNum=1
    local function onPage(topage)
        self.pageNum=topage
    end
    local leftBtnPos=ccp(40,sy-80)
    local rightBtnPos=ccp(G_VisibleSizeWidth-40,sy-80)
    self.upLayer:create("panelItemBg.png",CCSizeMake(G_VisibleSizeWidth,0),CCRect(20, 20, 10, 10),self.bgLayer,ccp(0,40),self.layerNum,page,self.lList,false,true,onPage,leftBtnPos,rightBtnPos,nil,nil,nil,"acYcy_goldArrow.png")
end

function acYcyDialogTab1_v3:getGiftLayer(layerHeight,giftIdx)
	local layer = CCLayer:create()
	layer:setContentSize(CCSizeMake(G_VisibleSizeWidth,layerHeight))

	local contentBg = LuaCCScale9Sprite:createWithSpriteFrameName("acYcy_v2_giftContentBg.png",CCRect(178, 66, 2, 2),function()end)
    contentBg:setTouchPriority(-(self.layerNum-1)*20-1)
    contentBg:setContentSize(CCSizeMake(G_VisibleSizeWidth-20,contentBg:getContentSize().height))
    contentBg:setAnchorPoint(ccp(0.5,1))
    contentBg:setPosition(G_VisibleSizeWidth/2,layerHeight)
    layer:addChild(contentBg,1)

    local bgWidth = contentBg:getContentSize().width
    local bgHeight = contentBg:getContentSize().height

    local acVo = acYcyVoApi:getAcVo()

    local giftCfg = acYcyVoApi:getGiftCfg(giftIdx)

    local giftNameStr = getlocal("acYcy_giftName"..giftIdx.."_v"..acVo.version)
    local giftNameLb = GetTTFLabelWrap(giftNameStr,G_getLS(22,18),CCSizeMake(bgWidth-50,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    giftNameLb:setAnchorPoint(ccp(0.5,0.5))
    giftNameLb:setPosition(bgWidth/2,bgHeight-17)
    giftNameLb:setColor(G_PropertyColor23)
    contentBg:addChild(giftNameLb)

    local itemList = FormatItem(giftCfg.r, nil, true)
    local itemNum = #itemList
    local posXTb = G_getIconSequencePosx(2,90,bgWidth/2,itemNum)
    local posY = bgHeight-80
    local iconHeight = 70
    for k,v in pairs(itemList) do
    	local iconSp = G_getItemIcon(v,iconHeight,true,self.layerNum+1,nil,nil,nil,nil,nil,true,nil,20)
        iconSp:setAnchorPoint(ccp(0.5,0.5))
        iconSp:setPosition(posXTb[k],posY)
        iconSp:setTouchPriority(-(self.layerNum-1)*20-3)
        contentBg:addChild(iconSp)
    end

    local function buyHandler()
        PlayEffect(audioCfg.mouseClick)
        if acYcyVoApi:checkHasAlliance()==false then
            do return end
        end
        local function selectNumCallBack(buyNum)
            local gemsCost = giftCfg.cost * buyNum
            if gemsCost>playerVoApi:getGems() then --金币不足
                GemsNotEnoughDialog(nil,nil,gemsCost-playerVoApi:getGems(),self.layerNum+2,gemsCost)
                do return end
            end
            local function confirm()
                local function requestCallBack(fn,data)
                    local ret,sData = base:checkServerData(data)
                    if ret==true then
                        local retData = sData.data.ycy
                        if retData then
                            if gemsCost>0 then
                                playerVoApi:setGems(playerVoApi:getGems()-gemsCost)
                            end
                            acYcyVoApi:updateData(retData)
                            local rewardTb = FormatItem(retData.reward)
                            for k,v in pairs(rewardTb) do
                                if v.type ~= "ycy" then
                                    G_addPlayerAward(v.type,v.key,v.id,v.num)
                                end
                            end
                            FormatItem2(retData.reward,nil,true)
                        end
                    end
                end
                socketHelper:ycy_buyGift(requestCallBack,giftIdx,buyNum)
            end
            smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),confirm,getlocal("dialog_title_prompt"),getlocal("acYcy_buyGiftPrompt",{gemsCost,buyNum,giftNameStr}),nil,self.layerNum+1)
        end
        tenderVoApi:showSelectNumSmallDialog(self.layerNum+1,self,99,selectNumCallBack,nil,getlocal("tender_select_num_title"))
    end
    local buyItem=GetButtonItem("BtnRecharge.png","BtnRecharge_Down.png","BtnRecharge_Down.png",buyHandler)
    buyItem:setAnchorPoint(ccp(0.5,0.5))
    buyItem:setPosition(bgWidth/2,G_is5x(-70,-25))

    local btnMenu=CCMenu:createWithItem(buyItem)
    btnMenu:setTouchPriority(-(self.layerNum-1)*20-5)
    btnMenu:setPosition(ccp(0,0))
    contentBg:addChild(btnMenu)

    local gemIcon=CCSprite:createWithSpriteFrameName("IconGold.png")
    gemIcon:setAnchorPoint(ccp(1,0.5))
    gemIcon:setPosition(buyItem:getContentSize().width/2-15,buyItem:getContentSize().height/2)
    buyItem:addChild(gemIcon)

    local priceLb=GetTTFLabel(FormatNumber(giftCfg.cost),22)
    priceLb:setAnchorPoint(ccp(0,0.5))
    priceLb:setPosition(buyItem:getContentSize().width/2-10,buyItem:getContentSize().height/2)
    buyItem:addChild(priceLb)
    if playerVoApi:getGems()<giftCfg.cost then
		priceLb:setColor(G_ColorRed)
	end

	return layer
end

function acYcyDialogTab1_v3:dispose()
	
    self.tv = nil
	if self.bgLayer then
		self.bgLayer:removeFromParentAndCleanup(true)
		self.bgLayer = nil
	end
	
	self = nil

    spriteController:removeTexture("public/acYcy/acYcy_v2_tab1Bg.jpg")

    spriteController:removeTexture("public/allianceDomain/aD_contentBg.jpg")
    G_rp("public/acYcy/acYcyV3")
end
