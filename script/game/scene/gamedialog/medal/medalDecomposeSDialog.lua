--指挥官勋章分解界面
medalDecomposeSDialog=smallDialog:new()

function medalDecomposeSDialog:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    return nc
end
--medalId 勋章ID
function medalDecomposeSDialog:init(medalId,layerNum)
    local function touchHandler()
    
    end
    local dialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("aD_smallBg.png",CCRect(134,100,2,1),touchHandler)
    self.dialogLayer=CCLayer:create()
    self.bgLayer=dialogBg

    local bgWidth,bgHeight=550,186--按钮高度120 + 描述文字上面高度66

    local descLb = GetTTFLabelWrap(getlocal("medal_decompose_desc"),G_t5,CCSize(bgWidth-20, 0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
    
    bgHeight = bgHeight + descLb:getContentSize().height + 20--描述文字下面高度20

    local showRewardTb = {}
    local rewardInfoH = 20--奖励图标上下各10
    local rewardSizeW = 120--一个奖励的左右距离
    local rewardSizeH = 140--一个奖励的上下距离
    local rewardTb = medalVoApi:getMedalDecomposeReward(medalId)
    if rewardTb then
        showRewardTb = FormatItem(rewardTb)
    end
    rewardInfoH = rewardInfoH + math.ceil(SizeOfTable(showRewardTb)/4) * rewardSizeH
    bgHeight = bgHeight + rewardInfoH
    self.bgSize=CCSizeMake(bgWidth,bgHeight)
    self.bgLayer:setContentSize(self.bgSize)
    self:show()


    local function touchDialog()
      
    end
    self.bgLayer:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:addChild(self.bgLayer,2);
    self.dialogLayer:setTouchPriority(-(layerNum-1)*20-1)
    self.dialogLayer:setBSwallowsTouches(true);
    self:userHandler()

    local nameLb=GetTTFLabelWrap(getlocal("decompose"),G_t2,CCSizeMake(bgWidth,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    self.bgLayer:addChild(nameLb)
    nameLb:setPosition(bgWidth/2,bgHeight-23)

    local function close()
        PlayEffect(audioCfg.mouseClick)
        return self:close()
    end
    local closeBtnItem = GetButtonItem("aD_close.png","aD_closeDown.png","aD_closeDown.png",close,nil,nil,nil);
    closeBtnItem:setPosition(ccp(0,0))
    closeBtnItem:setAnchorPoint(CCPointMake(0,0))
     
    self.closeBtn = CCMenu:createWithItem(closeBtnItem)
    self.closeBtn:setTouchPriority(-(layerNum-1)*20-4)
    self.closeBtn:setPosition(ccp(bgWidth-closeBtnItem:getContentSize().width,bgHeight-closeBtnItem:getContentSize().height))
    self.bgLayer:addChild(self.closeBtn,2)

    descLb:setAnchorPoint(ccp(0,1))
    descLb:setPosition(ccp(10,bgHeight - 66))
    self.bgLayer:addChild(descLb)

    -- 容器
    local infoBgSp = LuaCCScale9Sprite:createWithSpriteFrameName("BlackBg.png",CCRect(4,4,2,2),function()end)
    infoBgSp:setContentSize(CCSizeMake(bgWidth-4,rewardInfoH))
    infoBgSp:setAnchorPoint(ccp(0.5,0))
    infoBgSp:setPosition(ccp(bgWidth/2,120))
    infoBgSp:setOpacity(120)
    self.bgLayer:addChild(infoBgSp) 

    local iconSize = 80
    local startX = (bgWidth - rewardSizeW * math.min(4,SizeOfTable(showRewardTb)))/2 + rewardSizeW/2
    local iconX = startX
    local iconY = infoBgSp:getContentSize().height - 10 - rewardSizeH/2
    local index = 1
    for k,v in pairs(showRewardTb) do
        local icon, iconScale = G_getItemIcon(v, iconSize, true, layerNum)
        icon:setAnchorPoint(ccp(0.5,0.5))
        icon:setIsSallow(false)
        icon:setTouchPriority(-(layerNum-1)*20-3)
        icon:setPosition(ccp(iconX, iconY))
        infoBgSp:addChild(icon)
        icon:setTag(k)

        local numLabel=GetTTFLabel("x"..FormatNumber(v.num),G_t11)
        numLabel:setAnchorPoint(ccp(0.5,0.5))
        numLabel:setPosition(iconX, iconY-iconSize/2 - 15)
        infoBgSp:addChild(numLabel)
        if index % 4 == 0 then
            iconX = startX 
            iconY = iconY - rewardSizeH
        else
            iconX = iconX + rewardSizeW
        end
        index = index + 1
    end

    --取消
    local quitItem=GetButtonItem("BtnRechargeSmall.png","BtnRechargeSmall_Down.png","BtnRechargeSmall_Down.png",close,1,getlocal("cancel"),G_t8)
    local quitMenu=CCMenu:createWithItem(quitItem)
    quitMenu:setTouchPriority(-(layerNum-1)*20-4)
    quitMenu:setPosition(120,60)
    self.bgLayer:addChild(quitMenu)

    --分解
    local function decomposeFunc(tag)
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)

        local function refreshCalback()
            self:close()
        end
        medalVoApi:decomposeMedal({medalId},refreshCalback)
    end
    decomposeItem=GetButtonItem("BtnOkSmall.png","BtnOkSmall_Down.png","BtnOkSmall_Down.png",decomposeFunc,1,getlocal("decompose"),G_t8)
    local decomposeMenu=CCMenu:createWithItem(decomposeItem)
    decomposeMenu:setTouchPriority(-(layerNum-1)*20-4)
    decomposeMenu:setPosition(self.bgSize.width-120,60)
    self.bgLayer:addChild(decomposeMenu)


    local function touchLuaSpr()
        -- if self.isTouch~=nil then
        --     PlayEffect(audioCfg.mouseClick)
        --     self:close()
        -- end
    end
    local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),touchLuaSpr);
    touchDialogBg:setTouchPriority(-(layerNum-1)*20-1)
    local rect=CCSizeMake(G_VisibleSizeWidth,G_VisibleSizeHeight)
    touchDialogBg:setContentSize(rect)
    touchDialogBg:setOpacity(180)
    touchDialogBg:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:addChild(touchDialogBg,1)
    
    sceneGame:addChild(self.dialogLayer,layerNum)
    self.dialogLayer:setPosition(ccp(0,0))
    return self.dialogLayer
end

function medalDecomposeSDialog:dispose()
end


