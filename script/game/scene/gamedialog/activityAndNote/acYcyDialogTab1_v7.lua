-- 活动云春游 第1页 （版本7及以上）
acYcyDialogTab1_v7={}

function acYcyDialogTab1_v7:new()
	local nc={}
	setmetatable(nc,self)
	self.__index=self

    self.ver = acYcyVoApi:getViewVersion()

    G_ap("public/acYcy/acYcyV"..self.ver)
    G_ap("public/acYcy/acYcyEffect")
	return nc
end

function acYcyDialogTab1_v7:init(layerNum,parent)
    self.bgLayer=CCLayer:create()
	self.layerNum=layerNum
	self.parent=parent

	self:initContent()

	return self.bgLayer
end

function acYcyDialogTab1_v7:initContent()
	
	local posY = G_SH - 330
	local config = acYcyVoApi:getCfg()

    local jpgBgSp = G_addSp_noPlist(self.bgLayer, "public/acYcy/acYcy_v"..self.ver.."_tab1Bg.jpg", ccp(G_SW/2,G_SH-150), {anchorCcp=ccp(0.5,1)})

    -- G_addOneEff(jpgBgSp,ccp(G_getCx(jpgBgSp),G_getH(jpgBgSp) - 408), 10, "ac_ycy_eff_sbg", {delay = 0.1, scale = 1,blendInfo={GL_SRC_ALPHA,GL_ONE}})
    -- G_addOneEff(jpgBgSp,ccp(G_getCx(jpgBgSp),G_getH(jpgBgSp) - 408), 10, "ac_ycy_eff_xtg", {delay = 0.1, scale = 2,blendInfo={GL_SRC_ALPHA,GL_ONE}})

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
		local iconSp = LuaCCSprite:createWithSpriteFrameName("acYcy_v"..self.ver.."_sPic"..k..".png",clickHandler)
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
            local scheduleTimer = AddProgramTimer(iconSp,ccp(iconSp:getContentSize().width/2-7,8),110,120,nil,"acYcy_v"..self.ver.."_proBg.png","acYcy_v"..self.ver.."_pro.png",130)
            scheduleTimer:setPercentage(per*100)
            local scheduleTimerBg = iconSp:getChildByTag(130)
            
            local percentLb = GetTTFLabel((per*100).."%",16)
            percentLb:setAnchorPoint(ccp(0,0))
            percentLb:setPosition(10,scheduleTimer:getPositionY()+scheduleTimer:getContentSize().height/2+3)
            percentLb:setColor(G_ColorWhite)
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

function acYcyDialogTab1_v7:refreshPicScheduleTimer()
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

function acYcyDialogTab1_v7:initBuyProp()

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

function acYcyDialogTab1_v7:getGiftLayer(layerHeight,giftIdx)
	local layer = CCLayer:create()
	layer:setContentSize(CCSizeMake(G_VisibleSizeWidth,layerHeight))

    local contentBg = G_addSp(layer, ccp(G_SW/2,layerHeight), "acYcy_v"..self.ver.."_giftContentBg.png", {anchorCcp=ccp(0.5,1), childNum=1, layerNum=self.layerNum, touchNum=1})

    local bgWidth = contentBg:getContentSize().width
    local bgHeight = contentBg:getContentSize().height

    local acVo = acYcyVoApi:getAcVo()

    local giftCfg = acYcyVoApi:getGiftCfg(giftIdx)

    local giftNameStr = getlocal("acYcy_giftName"..giftIdx.."_v"..self.ver)
    local giftNameLb = GetTTFLabelWrap(giftNameStr,G_getLS(22,18),CCSizeMake(bgWidth-50,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    giftNameLb:setAnchorPoint(ccp(0.5,0.5))
    giftNameLb:setPosition(bgWidth/2,bgHeight-25)
    giftNameLb:setColor(G_ColorWhite)
    contentBg:addChild(giftNameLb)

    local itemList = FormatItem(giftCfg.r, nil, true)
    local itemNum = #itemList
    local posXTb = G_getIconSequencePosx(2,90,bgWidth/2,itemNum)
    local posY = bgHeight-88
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
    local buyItem=GetButtonItem("newUI_btn2.png","newUI_btn2.png","newUI_btn2.png",buyHandler)
    buyItem:setAnchorPoint(ccp(0.5,0.5))
    buyItem:setPosition(bgWidth/2,G_is5x(-70,-25))
    buyItem:setScaleX(1.5)

    local btnMenu=CCMenu:createWithItem(buyItem)
    btnMenu:setTouchPriority(-(self.layerNum-1)*20-5)
    btnMenu:setPosition(ccp(0,0))
    contentBg:addChild(btnMenu, 1)

    local centerX = bgWidth/2
    local centerY = G_is5x(-70,-25)
    local gemIcon=CCSprite:createWithSpriteFrameName("IconGold.png")
    gemIcon:setAnchorPoint(ccp(1,0.5))
    gemIcon:setPosition(centerX, centerY)
    contentBg:addChild(gemIcon, 2)

    local priceLb=GetTTFLabel(FormatNumber(giftCfg.cost),22)
    priceLb:setAnchorPoint(ccp(0,0.5))
    priceLb:setPosition(centerX, centerY)
    contentBg:addChild(priceLb, 2)
    if playerVoApi:getGems()<giftCfg.cost then
		priceLb:setColor(G_ColorRed)
	end

	return layer
end

function acYcyDialogTab1_v7:dispose()
	
    self.tv = nil
	if self.bgLayer then
		self.bgLayer:removeFromParentAndCleanup(true)
		self.bgLayer = nil
	end

    G_rp("public/acYcy/acYcyV"..self.ver)
    G_rp("public/acYcy/acYcyEffect")
    G_rj("public/acYcy/acYcy_v"..self.ver.."_tab1Bg.jpg")
	
	self = nil
end
