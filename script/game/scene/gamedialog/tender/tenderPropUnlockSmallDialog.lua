-- 补给品解锁弹板
tenderPropUnlockSmallDialog = smallDialog:new()
function tenderPropUnlockSmallDialog:new(propData)
    local nc = {}
    setmetatable(nc, self)
    self.__index = self
    
    nc.dialogWidth = 530
    nc.dialogHeight = 890

    nc.propData = propData

    G_ap("public/allianceDomain/allianceDomainImage2")

    return nc
end

function tenderPropUnlockSmallDialog:init(layerNum,unlockCallFunc,parent)
    self.layerNum = layerNum
    self.parent = parent
    self.unlockCallFunc = unlockCallFunc

    local tenderPropCfg = tenderVoApi:getPropCfg(self.propData.key)

    local unlockNeedItem -- 解锁补给品需要的道具
    if tenderPropCfg.unlockProp then
        unlockNeedItem = FormatItem(tenderPropCfg.unlockProp)[1]
    end
    local pNum = bagVoApi:getItemNumId(unlockNeedItem.id)

    if tenderPropCfg.cost1==nil then
        self.dialogHeight = 700
    end
    
    local dialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("aD_smallBg.png", CCRect(134, 100, 2, 1), function()end)
    dialogBg:setContentSize(CCSizeMake(self.dialogWidth, self.dialogHeight))
    dialogBg:setTouchPriority(-(self.layerNum - 1) * 20 - 2)
    self.bgLayer = dialogBg
    
    self.dialogLayer = CCLayer:create()
    self.dialogLayer:addChild(self.bgLayer, 2)
    self.bgLayer:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:setTouchPriority(-(self.layerNum - 1) * 20 - 1)
    self.dialogLayer:setBSwallowsTouches(true)
    self:show()
    
    local function close()
        PlayEffect(audioCfg.mouseClick)
        return self:close()
    end
    local closeBtnItem = GetButtonItem("aD_close.png", "aD_closeDown.png", "aD_closeDown.png", close, nil, nil, nil)
    closeBtnItem:setPosition(0, 0)
    closeBtnItem:setAnchorPoint(CCPointMake(0, 0))
    
    local closeBtn = CCMenu:createWithItem(closeBtnItem)
    closeBtn:setTouchPriority(-(layerNum - 1) * 20 - 5)
    closeBtn:setPosition(ccp(self.dialogWidth - closeBtnItem:getContentSize().width, self.dialogHeight - closeBtnItem:getContentSize().height))
    dialogBg:addChild(closeBtn)
    
    local titleFontSize, titleFontColor = 26, ccc3(183, 247, 255)
    
    local titleLb = GetTTFLabel(getlocal("tender_unlockSD_title"), titleFontSize)
    titleLb:setColor(titleFontColor)
    titleLb:setAnchorPoint(ccp(0.5, 0.5))
    titleLb:setPosition(ccp(self.dialogWidth / 2, self.dialogHeight - 23))
    dialogBg:addChild(titleLb)
    
    -- 资源是否足够
    if tenderPropCfg then
        local iconSp, nameLb, getLb, ownLb
        local yInterval = 15

        local lbWidth = 345
        if unlockNeedItem then
            
            -- 道具图标
            iconSp = G_getItemIcon(unlockNeedItem,100,true,self.layerNum+1)
            iconSp:setAnchorPoint(ccp(0,1))
            iconSp:setPosition(45,self.dialogHeight-80)
            iconSp:setTouchPriority(-(self.layerNum-1)*20-3)
            dialogBg:addChild(iconSp)

            local sx = iconSp:getPositionX()+iconSp:getContentSize().width + 30
            local lbSize = G_getLS(20, 18)
            -- 道具名字
            nameLb = G_addWrapLb(dialogBg, ccp(sx, iconSp:getPositionY() - 5), unlockNeedItem.name, lbSize, lbWidth, {lbType="left", anchorCcp=ccp(0, 1), childNum=1})

            -- 获取途径
            getLb = G_addWrapLb(dialogBg, ccp(sx, nameLb:getPositionY() - G_getH(nameLb) - yInterval), getlocal("tender_unlockSD_lb1")..getlocal("getProp_desc_p"..unlockNeedItem.id), lbSize, lbWidth, {lbType="left", anchorCcp=ccp(0, 1), childNum=1})

            -- 拥有数量
            ownLb = G_addWrapLb(dialogBg, ccp(sx, getLb:getPositionY() - G_getH(getLb) - yInterval), getlocal("superEquipLimit_tab2_haveNum", {pNum}), lbSize, lbWidth, {lbType="left", anchorCcp=ccp(0, 1), childNum=1})
            
        end

        --下部分
        local bottomH = 135
        local contentBg = LuaCCScale9Sprite:createWithSpriteFrameName("aD_black.png", CCRect(9, 9, 2, 2), function()end)
        contentBg:setAnchorPoint(ccp(0.5,0))
        contentBg:setContentSize(CCSize(self.dialogWidth - 4, ownLb:getPositionY() - G_getH(ownLb) - 10 - bottomH))
        contentBg:setPosition(ccp(self.dialogWidth / 2, bottomH))
        self.bgLayer:addChild(contentBg)

        local bgWidth = contentBg:getContentSize().width
        local bgHeight = contentBg:getContentSize().height

        local posY = bgHeight-10

        if unlockNeedItem then -- 解锁道具描述
            local requireBg = CCSprite:createWithSpriteFrameName("aD_bgLight.png")
            requireBg:setAnchorPoint(ccp(0.5,1))
            requireBg:setPosition(ccp(bgWidth/2,posY))
            contentBg:addChild(requireBg)

            local requireTitle = GetTTFLabel(getlocal("tender_unlockSD_lb4"),20)
            requireTitle:setAnchorPoint(ccp(0.5,0.5))
            requireTitle:setPosition(getCenterPoint(requireBg))
            requireBg:addChild(requireTitle)

            posY = posY - requireBg:getContentSize().height - 20

            -- 道具描述
            local itemDescLb = G_addWrapLb(contentBg, ccp(40, posY), getlocal(unlockNeedItem.desc), G_t11, G_getW(contentBg) - 80, {lbType="left", anchorCcp=ccp(0, 1), childNum=1})

            posY = posY - G_getH(itemDescLb) - 40
        end

        if tenderPropCfg.cost1 then
            local requireBg = CCSprite:createWithSpriteFrameName("aD_bgLight.png")
            requireBg:setAnchorPoint(ccp(0.5,1))
            requireBg:setPosition(ccp(bgWidth/2,posY))
            contentBg:addChild(requireBg)

            local requireTitle = GetTTFLabel(getlocal("tender_unlockSD_lb5"),20)
            requireTitle:setAnchorPoint(ccp(0.5,0.5))
            requireTitle:setPosition(getCenterPoint(requireBg))
            requireBg:addChild(requireTitle)

            posY = posY - requireBg:getContentSize().height - 45
            
            -- 基础资源
            local resNeedTb = tenderPropCfg.cost1
            resNeedTb = FormatItem(resNeedTb)
            for k,v in pairs(resNeedTb) do

                local resSp = G_getItemIcon(v)
                local iconScale = 45/resSp:getContentSize().height
                resSp:setScale(iconScale)
                resSp:setPosition(50,posY)
                contentBg:addChild(resSp)

                posY = posY - 60

                local resNameLb = GetTTFLabelWrap(v.name,G_getLS(20,16),CCSizeMake(130,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
                resNameLb:setAnchorPoint(ccp(0,0.5))
                resNameLb:setPosition(resSp:getPositionX()+resSp:getContentSize().width/2*iconScale+10,resSp:getPositionY())
                contentBg:addChild(resNameLb)

                local resNum = tenderVoApi:getResNumNow(v.key)
                local numLb = GetTTFLabel(FormatNumber(resNum).."/"..FormatNumber(v.num),G_getLS(20,18))
                numLb:setAnchorPoint(ccp(0,0.5))
                numLb:setPosition(resNameLb:getPositionX()+resNameLb:getContentSize().width+10,resSp:getPositionY())
                contentBg:addChild(numLb)
                local checkSp = nil
                if resNum<v.num then
                    numLb:setColor(G_ColorRedFlower)
                    checkSp = CCSprite:createWithSpriteFrameName("aD_iconFault.png")
                else
                    numLb:setColor(G_ColorEquipGreen)
                    checkSp = CCSprite:createWithSpriteFrameName("aD_iconCheck.png")
                end
                checkSp:setAnchorPoint(ccp(0,0.5))
                checkSp:setPosition(ccp(numLb:getPositionX()+numLb:getContentSize().width+75,resSp:getPositionY()))
                contentBg:addChild(checkSp)
            end
            posY = posY + 25
        end

        local requireBg1 = CCSprite:createWithSpriteFrameName("aD_bgLight.png")
        requireBg1:setAnchorPoint(ccp(0.5,1))
        requireBg1:setPosition(ccp(bgWidth/2,posY))
        contentBg:addChild(requireBg1)

        local requireTitle1 = GetTTFLabel(getlocal("tender_unlockSD_lb5"),20)
        requireTitle1:setAnchorPoint(ccp(0.5,0.5))
        requireTitle1:setPosition(getCenterPoint(requireBg1))
        requireBg1:addChild(requireTitle1)

        posY = posY - requireBg1:getContentSize().height-55

        local propNeedTb = tenderPropCfg.cost2
        propNeedTb = FormatItem(propNeedTb)
        local leftPosX = 25
        local propNeedNum = SizeOfTable(propNeedTb)
        local posXTb = G_getIconSequencePosx(1,100,leftPosX,propNeedNum)
        local iconHeight = 80
        for k,v in pairs(propNeedTb) do

            local iconSp = G_getItemIcon(v,nil,true,self.layerNum+1)
            local iconScale = iconHeight/iconSp:getContentSize().height
            iconSp:setScale(iconScale)
            iconSp:setAnchorPoint(ccp(0,0.5))
            iconSp:setPosition(posXTb[k],posY)
            iconSp:setTouchPriority(-(self.layerNum-1)*20-3)
            contentBg:addChild(iconSp)

            local resNameLb = GetTTFLabelWrap(v.name,G_getLS(20,16),CCSizeMake(105,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentTop)
            resNameLb:setAnchorPoint(ccp(0.5,1))
            resNameLb:setPosition(iconSp:getPositionX()+iconHeight/2,iconSp:getPositionY()-iconHeight/2-5)
            contentBg:addChild(resNameLb)

            local resNum = tenderVoApi:getResNumNow(v.key)
            local numLb = GetTTFLabel(FormatNumber(resNum).."/"..FormatNumber(v.num),G_getLS(20,18))
            numLb:setAnchorPoint(ccp(0.5,1))
            numLb:setPosition(resNameLb:getPositionX(),resNameLb:getPositionY()-resNameLb:getContentSize().height-2)
            contentBg:addChild(numLb)
            if resNum<v.num then
                numLb:setColor(G_ColorRedFlower)
            else
                numLb:setColor(G_ColorEquipGreen)
            end
        end
    end
    
    -- 解锁按钮
    local function unlockFun()
        PlayEffect(audioCfg.mouseClick)

        local function requestCallBack()
            -- 提示
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("ac_ryml_lb18"),30)
            bagVoApi:useItemNumId(unlockNeedItem.id, unlockNeedItem.num)
            self:close()
            if self.unlockCallFunc then
                self.unlockCallFunc(self.propData.key)
            end
        end

        tenderVoApi:requestTenderUnlock(self.propData.key, requestCallBack)
    end
    
    local createItem = GetButtonItem("BtnCancleSmall.png", "BtnCancleSmall_Down.png", "BtnCancleSmall_Down.png",unlockFun,11,getlocal("activity_fbReward_unlock"),25)
    createItem:setScale(0.8)
    createItem:setPosition(self.dialogWidth/2, 50)

    local createMenu = CCMenu:create()
    createMenu:addChild(createItem)
    createMenu:setPosition(0,0)
    createMenu:setTouchPriority(-(self.layerNum - 1) * 20 - 4)
    self.bgLayer:addChild(createMenu)

    -- 解锁需要道具以及道具数量
    local itemNode = CCNode:create()
    itemNode:setAnchorPoint(ccp(0.5, 0))
    itemNode:setPosition(self.dialogWidth*0.5, 50 + G_getH(createItem)/2 + 5)
    self.bgLayer:addChild(itemNode)
    local scaleValue = 0.3
    local itemSp = G_addSp(itemNode, ccp(0, 15), unlockNeedItem.pic , {scale=scaleValue, anchorCcp=ccp(0,0.5)})
    local itemNumLb = G_addLb(itemNode, ccp(G_getW(itemSp) * scaleValue + 5, itemSp:getPositionY()), getlocal("ac_redbagback_lb3", {pNum, unlockNeedItem.num}), G_getLS(20, 18), {anchorCcp=ccp(0, 0.5)})
    itemNode:setContentSize(CCSizeMake(G_getW(itemSp) * scaleValue + 5 + G_getW(itemNumLb),1))
    if pNum < unlockNeedItem.num then
        itemNumLb:setColor(G_ColorRed)
        createItem:setEnabled(false)
    end
    --遮罩层
    local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png", CCRect(10, 10, 1, 1), close)
    touchDialogBg:setTouchPriority(-(layerNum - 1) * 20 - 1)
    touchDialogBg:setContentSize(CCSizeMake(G_VisibleSizeWidth, G_VisibleSizeHeight))
    touchDialogBg:setOpacity(180)
    touchDialogBg:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:addChild(touchDialogBg, 1)
    
    sceneGame:addChild(self.dialogLayer, layerNum)
    self.dialogLayer:setPosition(ccp(0, 0))
end

function tenderPropUnlockSmallDialog:tick()
    
end

function tenderPropUnlockSmallDialog:dispose()
    
    self.bgLayer = nil
    self = nil

    G_rp("public/allianceDomain/allianceDomainImage2")

end
