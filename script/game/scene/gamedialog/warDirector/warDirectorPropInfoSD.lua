-- 战争指挥部 道具详情
warDirectorPropInfoSD=smallDialog:new()
function warDirectorPropInfoSD:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    nc.dialogWidth = 530
    nc.dialogHeight = 400

    return nc
end

function warDirectorPropInfoSD:init(layerNum,item)

    self.layerNum=layerNum
    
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
        if closeCallBack and self.operateFlag==true then
            closeCallBack()
        end
        return self:close()
    end
    self.closeBtnItem = GetButtonItem("aD_close.png","aD_closeDown.png","aD_closeDown.png",close,nil,nil,nil)
    self.closeBtnItem:setPosition(0,0)
    self.closeBtnItem:setAnchorPoint(CCPointMake(0,0))
           
    self.closeBtn = CCMenu:createWithItem(self.closeBtnItem)
    self.closeBtn:setTouchPriority(-(layerNum-1)*20-6)
    self.closeBtn:setPosition(ccp(self.dialogWidth-self.closeBtnItem:getContentSize().width,self.dialogHeight-self.closeBtnItem:getContentSize().height))
    dialogBg:addChild(self.closeBtn)

    local titleFontSize,titleFontColor = 26,ccc3(183,247,255)

    self.titleLb=GetTTFLabel(getlocal("playerInfo"),titleFontSize)
    self.titleLb:setColor(titleFontColor)
    self.titleLb:setAnchorPoint(ccp(0.5,0.5))
    self.titleLb:setPosition(ccp(self.dialogWidth/2,self.dialogHeight-25))
    dialogBg:addChild(self.titleLb)

    local contentHeight = self.dialogHeight-75
    if item.showDecompose==true then
        contentHeight = contentHeight - 75
    end
    local contentBg = LuaCCScale9Sprite:createWithSpriteFrameName("new_content_black.png",CCRect(9,9,2,2),function()end)
    contentBg:setContentSize(CCSizeMake(self.dialogWidth-4,contentHeight))
    contentBg:setAnchorPoint(ccp(0.5,1))
    contentBg:setPosition(self.dialogWidth/2,self.dialogHeight-60)
    dialogBg:addChild(contentBg)

    local bgWidth = contentBg:getContentSize().width
    local bgHeight = contentBg:getContentSize().height

    local iconSp = G_getItemIcon(item,100)
    iconSp:setAnchorPoint(ccp(0,1))
    iconSp:setPosition(30,bgHeight-30)
    contentBg:addChild(iconSp)

    local nameLb = GetTTFLabelWrap(item.name,G_t4,CCSizeMake(bgWidth-200,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
    nameLb:setAnchorPoint(ccp(0,1))
    nameLb:setPosition(iconSp:getPositionX()+100+25,iconSp:getPositionY())
    contentBg:addChild(nameLb)

    if item.num then
        local numLb = GetTTFLabelWrap(getlocal("propInfoNum",{item.num}),G_t5,CCSizeMake(bgWidth-200,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentBottom)
        numLb:setAnchorPoint(ccp(0,0))
        numLb:setPosition(nameLb:getPositionX(),iconSp:getPositionY()-100)
        contentBg:addChild(numLb)
    end

    local descLb = GetTTFLabelWrap(getlocal(item.desc),G_t5,CCSizeMake(bgWidth-60,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
    descLb:setAnchorPoint(ccp(0,1))
    descLb:setPosition(iconSp:getPositionX(),iconSp:getPositionY()-130)
    contentBg:addChild(descLb)

    if item.showDecompose==true then

        local function decomposeHandler()
            local function selectNumCallBack(selectNum)
                local rewardTb = warDirectorVoApi:getFragmentDecomposeGet(item.key,selectNum)
                rewardTb = FormatItem(rewardTb)
                local function saleHandler(tb)
                    local function decomposeCallBack(fn,data)
                        local ret,sData=base:checkServerData(data)
                        if ret==true then
                            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("alliance_successfulOperation"),28)
                            for k,v in pairs(rewardTb) do
                                G_addPlayerAward(v.type,v.key,v.id,tonumber(v.num))
                            end
                            G_showRewardTip(rewardTb,true)
                            eventDispatcher:dispatchEvent("warDirector.prop.refresh")
                            self:close()
                        end
                    end
                    socketHelper:warDirectorSkillDecompose(decomposeCallBack,item.key,selectNum)
                end
                G_showBulkSaleReward(self.layerNum+2,rewardTb,saleHandler,selectNum)
            end
            tenderVoApi:showSelectNumSmallDialog(self.layerNum+1,self,warDirectorVoApi:getPropNumFromBag(item.key),selectNumCallBack)
        end
        local decomposeItem=GetButtonItem("BtnCancleSmall.png","BtnCancleSmall_Down.png","BtnCancleSmall_Down.png",decomposeHandler,nil,getlocal("decompose"),G_getLS(25,18))
        decomposeItem:setAnchorPoint(ccp(0.5,0.5))
        decomposeItem:setPosition(self.dialogWidth/2,45)
        decomposeItem:setScale(0.85)

        local btnMenu = CCMenu:createWithItem(decomposeItem)
        btnMenu:setPosition(0,0)
        btnMenu:setTouchPriority(-(self.layerNum-1)*20-6)
        dialogBg:addChild(btnMenu,5)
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

function warDirectorPropInfoSD:dispose()

    contentBg = nil
    self.closeBtnItem = nil
    self.closeBtn = nil
    self.titleLb = nil
    self = nil
end




