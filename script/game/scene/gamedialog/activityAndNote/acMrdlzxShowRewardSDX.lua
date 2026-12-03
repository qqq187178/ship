acMrdlzxShowRewardSDX=smallDialog:new()

function acMrdlzxShowRewardSDX:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    return nc
end

function acMrdlzxShowRewardSDX:init(boxIndex,sel,titleStr,btnStr,btnCallBack,layerNum)
    self.layerNum=layerNum
    local bgWidth,bgHeight=540, 260

    local function touchHandler()
    end
    local dialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("aD_smallBg.png",CCRect(134,100,2,1),touchHandler)--小窗口背景板
    self.dialogLayer=CCLayer:create()
    self.bgLayer=dialogBg

    self.cellH = 300
    self.bgSize=CCSizeMake(bgWidth,bgHeight)
    self.bgLayer:setContentSize(self.bgSize)
    self:show()

    self.bgLayer:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:addChild(self.bgLayer,2);
    self.dialogLayer:setTouchPriority(-(layerNum-1)*20-1)
    self.dialogLayer:setBSwallowsTouches(true);
    self:userHandler()

    --标题
    local nameLb=GetTTFLabelWrap(titleStr,G_t2,CCSizeMake(bgWidth-20,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    nameLb:setPosition(bgWidth * 0.5,bgHeight-23)
    self.bgLayer:addChild(nameLb)
    
    --关闭按钮
    local function close()
        PlayEffect(audioCfg.mouseClick)
        self:close()
    end
    local closeBtnItem = GetButtonItem("aD_close.png","aD_closeDown.png","aD_closeDown.png",close,nil,nil,nil);
    closeBtnItem:setPosition(ccp(0,0))
    closeBtnItem:setAnchorPoint(CCPointMake(0,0))
    self.closeBtn = CCMenu:createWithItem(closeBtnItem)
    self.closeBtn:setTouchPriority(-(layerNum-1)*20-4)
    self.closeBtn:setPosition(ccp(bgWidth-closeBtnItem:getContentSize().width,bgHeight-closeBtnItem:getContentSize().height))
    self.bgLayer:addChild(self.closeBtn,2)

    local tvHeight = bgHeight - 56

    --展示内容的bg
    local tvBg=LuaCCScale9Sprite:createWithSpriteFrameName("new_content_black.png",CCRect(9,9,2,2),function ()end)
    tvBg:setAnchorPoint(ccp(0.5,0))
    tvBg:setContentSize(CCSizeMake(bgWidth-4,tvHeight-100))
    tvBg:setPosition(ccp(bgWidth * 0.5,100))
    self.bgLayer:addChild(tvBg)

    --确定按钮
    local btnEnable = true
    local function doHandler()
        self:close()
    end
    local doItem=GetButtonItem("BtnRechargeSmall.png","BtnRechargeSmall_Down.png","BtnRechargeSmall.png",doHandler,nil,btnStr,G_getLS(20,18))
    local doMenu=CCMenu:createWithItem(doItem)
    doMenu:setPosition(ccp(bgWidth*0.5,50))
    doMenu:setTouchPriority(-(self.layerNum-1)*20-3)
    self.bgLayer:addChild(doMenu)
    doItem:setEnabled(btnEnable)

    local function touchLuaSpr()
    end
    local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),touchLuaSpr);
    touchDialogBg:setTouchPriority(-(layerNum-1)*20-1)
    touchDialogBg:setContentSize(CCSizeMake(G_VisibleSizeWidth,G_VisibleSizeHeight))
    touchDialogBg:setOpacity(255)--180
    touchDialogBg:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:addChild(touchDialogBg,1)
    
    self:showRewardItem(boxIndex,sel)
    
    sceneGame:addChild(self.dialogLayer,layerNum)
    self.dialogLayer:setPosition(ccp(0,0))
    return self.dialogLayer
end

function acMrdlzxShowRewardSDX:showRewardItem(boxIndex,sel)
    local vo = acMrdlzxVoApi:getAcVo()
    local cfg=acMrdlzxVoApi:returnCfg()
    local rewardItem = FormatItem(cfg.dayRewardList[boxIndex].r1)
    local curSel
    if cfg.dayRewardList[boxIndex].r2 then
        table.insert(rewardItem,FormatItem(cfg.dayRewardList[boxIndex].r2)[1])
        table.insert(rewardItem,FormatItem(cfg.dayRewardList[boxIndex].r3)[1])
    end
    if vo.s[boxIndex][2] == 0 then
        if vo.s[boxIndex][1] == "r1" then
            curSel = 1
        elseif vo.s[boxIndex][1] == "r2" then
            curSel = 2
        else
            curSel = 3
        end
    end
    local itemW = 90
    local itemSpace = 15
    local contentH = itemW
    local posX = 0
    local posY = 0
    local isOneRow = true
    local oneRowNum = 5
    if #rewardItem > oneRowNum then
        contentH = itemW * 2 + itemSpace
        posY = itemW + itemSpace
        isOneRow = false
    end

    local itemNode = CCNode:create()
    itemNode:setAnchorPoint(ccp(0.5,1))
    itemNode:setPosition(G_getW(self.bgLayer)/2,G_getH(self.bgLayer)-60)
    if isOneRow == true then
        itemNode:setContentSize(CCSizeMake(itemW * #rewardItem + itemSpace * (#rewardItem - 1),contentH))
    else
        itemNode:setContentSize(CCSizeMake(itemW * oneRowNum + itemSpace * (oneRowNum - 1),contentH))
    end
    self.bgLayer:addChild(itemNode)

    for k, v in pairs(rewardItem) do
        local rewardItem = G_addItem(itemNode, self.layerNum, ccp(posX,posY), itemW, v, {anchorCcp = ccp(0,0),isHideHasNum = true,isShowNum = true,touchNum = 2})
        if v.type=="p" then
            G_showPropDetail2(v.key,rewardItem,nil,nil,self.layerNum,nil,0,nil,-(self.layerNum-1)*20-3)
        end
        posX = posX + itemW + itemSpace
        if k == oneRowNum then
            if isOneRow == false then
                posY = 0
                posX = 0
            end
        end
        if curSel and curSel == k then
            G_addSp(rewardItem, ccp(G_getW(rewardItem)/2,G_getH(rewardItem)/2), "ac_mrdlzx_gotBox.png", {anchorCcp=ccp(0.5,0.5)})
        end
    end
end

function acMrdlzxShowRewardSDX:dispose()
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer = nil
	end
	if self.dialogLayer~=nil then
        self.dialogLayer:removeFromParentAndCleanup(true)
        self.dialogLayer = nil
    end
    self = nil
end


