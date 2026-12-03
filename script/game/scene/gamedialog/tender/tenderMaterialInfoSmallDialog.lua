-- 超时空补给舰 补给品信息
tenderMaterialInfoSmallDialog=smallDialog:new()
function tenderMaterialInfoSmallDialog:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    nc.dialogWidth = 550
    nc.dialogHeight = 370

    G_ap("public/allianceDomain/allianceDomainImage2")
    return nc
end

function tenderMaterialInfoSmallDialog:init(layerNum,parent,propKey)
        
    local materialCfg = tenderSkillCfg.item[propKey]
    local materialNum = tenderVoApi:getMaterialNum(propKey)
    if materialCfg==nil then
        print("propData is nil",propKey)
        do return end
    end

    self.layerNum=layerNum
    self.parent = parent
    
    local dialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("aD_smallBg.png",CCRect(134,100,2,1),function()end)
    dialogBg:setContentSize(CCSizeMake(self.dialogWidth,self.dialogHeight))
    dialogBg:setTouchPriority(-(self.layerNum-1)*20-2)
    self.bgLayer=dialogBg

    self.dialogLayer=CCLayer:create()
    self.dialogLayer:addChild(self.bgLayer,2)
    self.bgLayer:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:setTouchPriority(-(self.layerNum-1)*20-1)
    self.dialogLayer:setBSwallowsTouches(true)
    self:show()

    local function close()
        PlayEffect(audioCfg.mouseClick)
        return self:close()
    end
    local closeBtnItem = GetButtonItem("aD_close.png","aD_closeDown.png","aD_closeDown.png",close,nil,nil,nil)
    closeBtnItem:setPosition(0,0)
    closeBtnItem:setAnchorPoint(CCPointMake(0,0))
           
    local closeBtn = CCMenu:createWithItem(closeBtnItem)
    closeBtn:setTouchPriority(-(layerNum-1)*20-6)
    closeBtn:setPosition(ccp(self.dialogWidth-closeBtnItem:getContentSize().width,self.dialogHeight-closeBtnItem:getContentSize().height))
    dialogBg:addChild(closeBtn)

    local titleFontSize,titleFontColor = 26,ccc3(183,247,255)

    local titleLb=GetTTFLabel(getlocal("playerInfo"),titleFontSize)
    titleLb:setColor(titleFontColor)
    titleLb:setAnchorPoint(ccp(0.5,0.5))
    titleLb:setPosition(ccp(self.dialogWidth/2,self.dialogHeight-25))
    dialogBg:addChild(titleLb)

    if materialCfg then
        
        --下部分
        local contentBg = LuaCCScale9Sprite:createWithSpriteFrameName("aD_black.png", CCRect(9, 9, 2, 2), function()end)
        contentBg:setAnchorPoint(ccp(0.5,1))
        if materialCfg.type==1 then
            contentBg:setContentSize(CCSize(self.dialogWidth - 4,self.dialogHeight-60-100))
        else
            contentBg:setContentSize(CCSize(self.dialogWidth - 4,self.dialogHeight-60-20))
        end
        contentBg:setPosition(ccp(self.dialogWidth / 2, self.dialogHeight-60))
        self.bgLayer:addChild(contentBg)

        local bgWidth = contentBg:getContentSize().width
        local bgHeight = contentBg:getContentSize().height

        local iconSp = CCSprite:createWithSpriteFrameName(materialCfg.icon)
        iconSp:setAnchorPoint(ccp(0,0.5))
        iconSp:setPosition(30,bgHeight/2)
        contentBg:addChild(iconSp,2)

        local iconBgSp = CCSprite:createWithSpriteFrameName(materialCfg.iconbg)
        iconBgSp:setPosition(iconSp:getPositionX()+iconSp:getContentSize().width/2,iconSp:getPositionY())
        contentBg:addChild(iconBgSp,1)

        local nameLb = GetTTFLabelWrap(getlocal(materialCfg.name),G_t11,CCSizeMake(bgWidth-200,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
        nameLb:setAnchorPoint(ccp(0,0.5))
        nameLb:setPosition(iconSp:getPositionX()+iconSp:getContentSize().width+10,iconSp:getPositionY()+iconSp:getContentSize().height/2)
        nameLb:setColor(G_ColorGreen)
        contentBg:addChild(nameLb)
        
        local numLb = GetTTFLabel(getlocal("superEquipLimit_tab2_haveNum",{FormatNumber(materialNum)}),G_t11)
        numLb:setAnchorPoint(ccp(0,0.5))
        numLb:setPosition(nameLb:getPositionX(),iconSp:getPositionY())
        contentBg:addChild(numLb)

        local descLb = GetTTFLabelWrap(getlocal(materialCfg.description),20,CCSizeMake(bgWidth-200,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
        descLb:setAnchorPoint(ccp(0,0.5))
        descLb:setPosition(nameLb:getPositionX(),iconSp:getPositionY()-iconSp:getContentSize().height/2)
        contentBg:addChild(descLb)
    end

    if materialCfg.type==1 then
        local function saleHandler()
            PlayEffect(audioCfg.mouseClick)
            local function selectNumHandler(selectNum)
                local saleTb = {}
                saleTb[propKey] = selectNum
                local function onSale(reward)
                    local function callback()
                        if reward then
                            G_showRewardTip(reward)
                        end
                        smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("tender_prop_sale_ok"),28)
                    end
                    tenderVoApi:requestMaterialSale(callback,saleTb)
                end
                tenderVoApi:showSaleRewardDialog(saleTb,self.layerNum+1,onSale)
                self:close()
            end
            tenderVoApi:showSelectNumSmallDialog(self.layerNum+1,self,materialNum,selectNumHandler)
        end
        local saleItem=GetButtonItem("BtnCancleSmall.png","BtnCancleSmall_Down.png","BtnCancleSmall_Down.png",saleHandler,nil,getlocal("decompose"),26)
        saleItem:setAnchorPoint(ccp(0.5,0.5))
        saleItem:setPosition(self.dialogWidth/2,50)
        saleItem:setScale(0.75)

        local saleMenu=CCMenu:createWithItem(saleItem)
        saleMenu:setPosition(0,0)
        saleMenu:setTouchPriority(-(self.layerNum-1)*20-3)
        dialogBg:addChild(saleMenu)
    end

    --遮罩层
    local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),close)
    touchDialogBg:setTouchPriority(-(layerNum-1)*20-1)
    touchDialogBg:setContentSize(CCSizeMake(G_VisibleSizeWidth,G_VisibleSizeHeight))
    touchDialogBg:setOpacity(180)
    touchDialogBg:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:addChild(touchDialogBg,1)

    sceneGame:addChild(self.dialogLayer,layerNum)
    self.dialogLayer:setPosition(ccp(0,0))
end

function tenderMaterialInfoSmallDialog:tick()
end

function tenderMaterialInfoSmallDialog:dispose()

    self = nil

    G_rp("public/allianceDomain/allianceDomainImage2")

end




