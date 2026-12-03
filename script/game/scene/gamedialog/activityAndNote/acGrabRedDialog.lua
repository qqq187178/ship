acGrabRedDialog=commonDialog:new()

function acGrabRedDialog:new(layerNum)
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    self.layerNum=layerNum
    self.bgLayer1=nil
    self.bgLayer2=nil
    self.bgLayer3=nil
    self.selectedTabIndex=0
    self.lbTab={}
    self.cellHeight=nil
    self.isToday=true

    self.pointLb = nil
    self.priceLb = nil
    self.priceGoldIcon = nil
    self.priceLbX = nil
    self.redid = 0 -- 测试使用

    spriteController:addPlist("public/acGrabRed/acGrabRed.plist")
    spriteController:addTexture("public/acGrabRed/acGrabRed.pvr.ccz")

    spriteController:addPlist("public/acGrabRed/acGrabRedEff.plist")
    spriteController:addTexture("public/acGrabRed/acGrabRedEff.pvr.ccz")
    return nc
end

function acGrabRedDialog:initTableView()
    self.panelLineBg:setVisible(false)

    -- 底下的背景
    local contentBg = G_addScale9Sp(self.bgLayer, ccp(G_SW/2, G_SH-80), "ac_grabRed_contentBkg.jpg", CCRect(320,990,1,1), CCSizeMake(G_SW, G_SH-80), {anchorCcp=ccp(0.5, 1), childNum=1})
    self:initTimeAndI(contentBg)    
    self:initBox(contentBg)

    -- 背景上的动画
    local effSp = G_addOneEff(contentBg, ccp(G_getW(contentBg)/2, G_getH(contentBg) - 320), 8, "ac_grabRed_contentBkg_eff_",{delay=0.125, isblend=false, anchorCcp=ccp(0.5, 0.5)})
    G_setBlendFunc(effSp, GL_SRC_ALPHA, GL_ONE)
end

function acGrabRedDialog:initTimeAndI(parent)

    -- 时间文字背景

    -- 活动时间
    local timeY = G_getH(parent) - 20
    local fontSize = G_getLS(20, 18)
    local timeTime = G_addLb(parent, ccp(40, timeY), getlocal("activity_timeLabel"), fontSize, {fColor=G_subTitleColor, anchorCcp=ccp(0, 0.5), childNum = 2})

    local timeLb = G_addLb(parent, ccp(timeTime:getPositionX() + G_getW(timeTime) + 15, timeY), acGrabRedVoApi:getTimeStr(), fontSize, {anchorCcp=ccp(0, 0.5), childNum = 2})

    -- i
    local function showInfo()
        local tabStr={" ",getlocal("activity_GrabRed_desc_5"),getlocal("activity_GrabRed_desc_4",{acGrabRedVoApi:getInitPoint()}),getlocal("activity_GrabRed_desc_3",{acGrabRedVoApi:getPointUseDiscount() * 100}),getlocal("activity_GrabRed_desc_2"),getlocal("activity_GrabRed_desc_1")," "}
        local tabColor ={}
        PlayEffect(audioCfg.mouseClick)
        local td=smallDialog:new()
        local dialog=td:init("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,true,true,self.layerNum+1,tabStr,25,tabColor)
        sceneGame:addChild(dialog,self.layerNum+1)
    end
    local infoItem = GetButtonItem("new_info_btn.png","new_info_btn_down.png","new_info_btn_down.png",showInfo,11,nil,nil)
    infoItem:setAnchorPoint(ccp(1, 1))
    local infoBtn = CCMenu:createWithItem(infoItem);
    infoBtn:setPosition(ccp(G_getW(parent) - 15, G_getH(parent) - 10));
    infoBtn:setTouchPriority(-(self.layerNum-1)*20-4);
    parent:addChild(infoBtn)

    -- 描述
    G_addLabelView(parent, self.layerNum, ccp(35, G_getH(parent) - 185), CCSizeMake(320, 110), getlocal("activity_grabRed_desc"), {fontsize=fontSize, lbType="left",fColor=ccc3(255,255,255), childNum=1, verticalTextAlignment=kCCVerticalTextAlignmentTop})

end


function acGrabRedDialog:initBox(parent)
    local parentH = G_getH(parent)
    local parentW = G_getW(parent)

    local reward = acGrabRedVoApi:getRewardsInPackage() -- 奖励配置
    local rewardCfg=FormatItem(reward,true,true)

    local propId = acGrabRedVoApi:getPropId() -- 箱子配置
    local packageCfg = propCfg[propId]

    local priceX = 215
    local jiange = 5 -- 文字和数量和金币图标之间的间隔
    local fontSize = G_getLS(20, 18)

    -- 箱子图片
    -- local chestIcon = G_addSp(parent, ccp(parentW/2, parentH - 315), "SeniorBox.png", {anchorCcp=ccp(0.5, 0.5), childNum=1})

    -- 道具展示
    local iconY = parentH - 455
    if rewardCfg ~= nil then
        local totalWidth = G_SW
        local oneLen = 120
        local firstX = (totalWidth - oneLen * SizeOfTable(rewardCfg))/2
        for k,v in pairs(rewardCfg) do
            local icon, iconScale = G_getItemIcon(v, 100, true, self.layerNum)
            iconX = (k-1) * oneLen + oneLen/2 + firstX
            icon:ignoreAnchorPointForPosition(false)
            icon:setAnchorPoint(ccp(0.5,0.5))
            icon:setPosition(ccp(iconX, iconY))
            icon:setIsSallow(false)
            icon:setTouchPriority(-(self.layerNum-1)*20-4)
            parent:addChild(icon, 2)
            icon:setTag(k)

            if tostring(v.name)~=getlocal("honor") then
                local numLabel=GetTTFLabel("x"..v.num,25)
                numLabel:setAnchorPoint(ccp(1,0))
                numLabel:setPosition(icon:getContentSize().width-10,0)
                icon:addChild(numLabel,1)
                numLabel:setScaleX(1/iconScale)
                numLabel:setScaleY(1/iconScale)
            end
        end
    end

    -- 箱子名字
    local boxNameY = parentH - 520
    if packageCfg ~= nil then
        local chestTitle = G_addLb(parent, ccp(parentW/2, boxNameY), getlocal(packageCfg.name), fontSize, {fColor=G_subTitleColor, anchorCcp=ccp(0.5, 1), childNum = 3})
    end

    -- 箱子描述
    local boxDesc = getlocal("activity_grabRed_propDesc")
    local boxDescSx = 90
    G_addLabelView(parent, self.layerNum, ccp(boxDescSx, parentH - 625), CCSizeMake(parentW - boxDescSx * 2, 65), boxDesc, {fontsize=fontSize, lbType="left",fColor=ccc3(255,255,255), childNum=3, verticalTextAlignment=kCCVerticalTextAlignmentTop})

    -- 原价
    local listPriceY = G_is5x(355, 200)
    local listPriceTitleLb = GetTTFLabel(getlocal("activity_grabRed_listPrice"), fontSize)
    listPriceTitleLb:setAnchorPoint(ccp(0,0.5))
    listPriceTitleLb:setPosition(ccp(priceX,listPriceY))
    parent:addChild(listPriceTitleLb)
    
    local  listPriceLbX = priceX + G_getW(listPriceTitleLb) + jiange
    local listPriceLb=GetTTFLabel(acGrabRedVoApi:getPackageCost(), 24)
    listPriceLb:setAnchorPoint(ccp(0,0.5))
    listPriceLb:setPosition(ccp(listPriceLbX,listPriceY))
    parent:addChild(listPriceLb)
    listPriceLb:setColor(G_ColorRed)
    
    local listPriceGoldIconX = listPriceLbX  + G_getW(listPriceLb) + jiange
    local listPriceGoldIcon=CCSprite:createWithSpriteFrameName("IconGold.png")
    listPriceGoldIcon:setAnchorPoint(ccp(0,0.5))
    listPriceGoldIcon:setPosition(listPriceGoldIconX,listPriceY)
    parent:addChild(listPriceGoldIcon)

    local line = CCSprite:createWithSpriteFrameName("redline.jpg")
    line:setScaleX((G_getW(listPriceLb) + 20)/ G_getW(line))
    line:setAnchorPoint(ccp(0,0.5))
    line:setPosition(ccp(listPriceLbX-10,listPriceY))
    parent:addChild(line)

    -- 代币
    listPriceY = listPriceY - 50

    local pointTitleLb = GetTTFLabel(getlocal("activity_grabRed_point"), fontSize)
    pointTitleLb:setAnchorPoint(ccp(0,0.5))
    pointTitleLb:setPosition(ccp(priceX,listPriceY))
    parent:addChild(pointTitleLb)
    
    local  pointLbX = priceX + G_getW(pointTitleLb) + jiange
    local pointLb=GetTTFLabel(acGrabRedVoApi:getCurrentPoint(), 24)
    pointLb:setAnchorPoint(ccp(0,0.5))
    pointLb:setPosition(ccp(pointLbX,listPriceY))
    parent:addChild(pointLb)
    pointLb:setColor(G_ColorYellowPro)
    self.pointLb = pointLb

    -- 现价
    listPriceY = listPriceY - 50

    local priceTitleLb = GetTTFLabel(getlocal("activity_grabRed_price"), fontSize)
    priceTitleLb:setAnchorPoint(ccp(0,0.5))
    priceTitleLb:setPosition(ccp(priceX,listPriceY))
    parent:addChild(priceTitleLb)
    
    local  priceLbX = priceX + G_getW(priceTitleLb) + jiange
    local priceLb=GetTTFLabel(acGrabRedVoApi:getNowCost(),24)
    priceLb:setAnchorPoint(ccp(0,0.5))
    priceLb:setPosition(ccp(priceLbX,listPriceY))
    parent:addChild(priceLb)
    priceLb:setColor(G_ColorYellowPro)
    self.priceLb = priceLb
    
    local priceGoldIconX = priceLbX + G_getW(priceLb) + jiange
    local priceGoldIcon=CCSprite:createWithSpriteFrameName("IconGold.png")
    priceGoldIcon:setAnchorPoint(ccp(0,0.5))
    priceGoldIcon:setPosition(priceGoldIconX,listPriceY)
    parent:addChild(priceGoldIcon)
    self.priceGoldIcon = priceGoldIcon
    self.priceLbX = priceLbX


    -- 购买按钮
    butBtnY = listPriceY - G_is5x(100, 60)
    local function onBuy(tag,object)
        local function touchBuy()
            local function buyCallback(fn,data)
                local ret,sData=base:checkServerData(data)
                if ret==true then
                    self.redid = sData.data.redid
                    local reward = FormatItem(acGrabRedVoApi:getAcRewardCfg(), true)
                    for k,v in pairs(reward) do
                        G_addPlayerAward(v.type, v.key, v.id,tonumber(v.num))
                        local message={key="activity_grabRed_message",param={G_getShowNameForGm(playerVoApi:getUid(),playerVoApi:getPlayerName()),v.name}}
                        chatVoApi:sendSystemMessage(message, {redid = sData.data.redid})
                    end
                    G_showRewardTip(reward,true)
                    acGrabRedVoApi:afterBuyPackage()
                    self:update()
                    
                end
            end
            socketHelper:buyGrabRedBox(buyCallback)
        end
        
        local costGems=tonumber(acGrabRedVoApi:getPackageCost())
        local hadPoints = tonumber(acGrabRedVoApi:getCurrentPoint())
        local costPoints = 0
        if hadPoints > 0 then
            local pointDiscount = costGems * acGrabRedVoApi:getPointUseDiscount()
            if hadPoints > pointDiscount then
                costPoints = pointDiscount
            else
                costPoints = hadPoints
            end
            costGems = costGems - costPoints
        end

        if playerVoApi:getGems()<costGems then
            GemsNotEnoughDialog(nil,nil,costGems-playerVoApi:getGems(),self.layerNum+1,costGems)
            do return end
        else
            local smallD=smallDialog:new()
            local propId = acGrabRedVoApi:getPropId()
            if propId ~= nil then
                local packageCfg = propCfg[propId]
                if packageCfg ~= nil then
                    smallD:initSureAndCancle("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),touchBuy,getlocal("dialog_title_prompt"),getlocal("activity_grabRed_buyTip",{costGems,costPoints,getlocal(packageCfg.name)}),nil,self.layerNum+1)
                end           
            end
        end

        
    end

    local buyItem=GetButtonItem("ac_common_btn3.png","ac_common_btn4.png","ac_common_btn4.png",onBuy,nil,getlocal("buy"),25)
    buyItem:setAnchorPoint(ccp(0.5,0.5))
    local buyBtn=CCMenu:createWithItem(buyItem)
    buyBtn:setAnchorPoint(ccp(0.5,0.5))
    buyBtn:setPosition(ccp(parentW/2, butBtnY))
    buyBtn:setTouchPriority(-(self.layerNum-1)*20-4)
    parent:addChild(buyBtn)

    return self.bgLayer
end

function acGrabRedDialog:updateMoneyLabel()
    if self.pointLb ~= nil then
        self.pointLb:setString(acGrabRedVoApi:getCurrentPoint())
    end

    if self.priceLb ~= nil then
        self.priceLb:setString(acGrabRedVoApi:getNowCost())
        if self.priceGoldIcon ~= nil and self.priceLbX ~= nil then
            self.priceGoldIcon:setPositionX(self.priceLbX  + self.priceLb:getContentSize().width + 5)
        end
    end
end

function acGrabRedDialog:update()
    local acVo = acGrabRedVoApi:getAcVo()
    if acVo ~= nil then
        if activityVoApi:isStart(acVo) == false then -- 活动突然结束了并且当前板子还打开着，就要关闭板子
            if self ~= nil then
                self:close()
            end
        else -- 如果数据发生了改变并且当前板子还打开着，就要刷新板子
            self:updateMoneyLabel()
        end
    end
end

function acGrabRedDialog:tick()
end

function acGrabRedDialog:dispose()
    spriteController:removePlist("public/acGrabRed/acGrabRed.plist")
    spriteController:removeTexture("public/acGrabRed/acGrabRed.pvr.ccz")

    spriteController:removePlist("public/acGrabRed/acGrabRedEff.plist")
    spriteController:removeTexture("public/acGrabRed/acGrabRedEff.pvr.ccz")
    self.pointLb = nil
    self.priceLb = nil
    self.priceGoldIcon = nil
    self.priceLbX = nil

    self = nil
end
