acWyjzShowReward=smallDialog:new()

function acWyjzShowReward:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    return nc
end

function acWyjzShowReward:init(titleStr,desStr,btnStr,btnCallBack,layerNum,idx)
    self.layerNum=layerNum
    local bgWidth,bgHeight=600, 260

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
    self.dialogLayer:setTouchPriority(-(layerNum-1)*20-3)
    self.dialogLayer:setBSwallowsTouches(true);
    self:userHandler()

    --标题
    local nameLb=GetTTFLabelWrap(titleStr,G_t2,CCSizeMake(bgWidth-20,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    nameLb:setPosition(bgWidth * 0.5,bgHeight-23)
    self.bgLayer:addChild(nameLb)
    
    --关闭按钮
    local function close()
        PlayEffect(audioCfg.mouseClick)
        if btnCallBack then
            btnCallBack()
            self:close()
        end
    end
    local closeBtnItem = GetButtonItem("aD_close.png","aD_closeDown.png","aD_closeDown.png",close,nil,nil,nil);
    closeBtnItem:setPosition(ccp(0,0))
    closeBtnItem:setAnchorPoint(CCPointMake(0,0))
    self.closeBtn = CCMenu:createWithItem(closeBtnItem)
    self.closeBtn:setTouchPriority(-(layerNum-1)*20-4)
    self.closeBtn:setPosition(ccp(bgWidth-closeBtnItem:getContentSize().width,bgHeight-closeBtnItem:getContentSize().height))
    self.bgLayer:addChild(self.closeBtn,2)

    local tvHeight = bgHeight - 56

    local descLb=GetTTFLabelWrap(desStr,20,CCSizeMake(bgWidth-20,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentTop)
    descLb:setAnchorPoint(ccp(0.5,1))
    descLb:setPosition(bgWidth * 0.5,tvHeight)
    self.bgLayer:addChild(descLb)
    descLb:setColor(G_orangeBtnColor)

    tvHeight = tvHeight - descLb:getContentSize().height - 10

    --展示内容的bg
    local tvBg=LuaCCScale9Sprite:createWithSpriteFrameName("new_content_black.png",CCRect(9,9,2,2),function ()end)
    tvBg:setAnchorPoint(ccp(0.5,0))
    tvBg:setContentSize(CCSizeMake(bgWidth-4,tvHeight-100))
    tvBg:setPosition(ccp(bgWidth * 0.5,100))
    self.bgLayer:addChild(tvBg)

    --确定按钮
    local function doHandler()
        PlayEffect(audioCfg.mouseClick)
        if btnCallBack then
            btnCallBack()
            self:close()
        end
    end
    local doItem=GetButtonItem("ac_common_btn7.png","ac_common_btn8.png","ac_common_btn7.png",doHandler,nil,btnStr,G_getLS(20,18))
    local doMenu=CCMenu:createWithItem(doItem)
    doMenu:setPosition(ccp(bgWidth*0.5,50))
    doMenu:setTouchPriority(-(self.layerNum-1)*20-3)
    self.bgLayer:addChild(doMenu)
    doItem:setEnabled(true)

    local function touchLuaSpr()
    end
    local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),touchLuaSpr);
    touchDialogBg:setTouchPriority(-(layerNum-1)*20-1)
    touchDialogBg:setContentSize(CCSizeMake(G_VisibleSizeWidth,G_VisibleSizeHeight))
    touchDialogBg:setOpacity(255)--180
    touchDialogBg:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:addChild(touchDialogBg,1)
    
    self:showRewardItem(idx,bgHeight,bgWidth)
    
    sceneGame:addChild(self.dialogLayer,layerNum)
    self.dialogLayer:setPosition(ccp(0,0))
    return self.dialogLayer
end

function acWyjzShowReward:showRewardItem(idx,bgHeight,bgWidth)
    local vo = acWyjzVoApi:getAcVo()

    self.itemBkg = CCNode:create()
    self.itemBkg:setAnchorPoint(ccp(0.5,0.5))
    self.bgLayer:addChild(self.itemBkg)

    local itemTable
    -- if idx == 1 then
    --     itemTable = FormatItem(vo.acCfg.p21,nil,true)
    -- elseif idx == 2 then
    --     itemTable = FormatItem(vo.acCfg.p22,nil,true)
    -- elseif idx == 3 then
    --     itemTable = FormatItem(vo.acCfg.p23,nil,true)
    -- end
    local index = vo.acCfg.rewardList[idx].rewarPool
    itemTable = FormatItem(vo.acCfg[index],nil,true)
    for k, v in pairs(itemTable) do
        G_addItem(self.itemBkg, self.layerNum, ccp((k-1)*90,0), 80,v, {anchorCcp=ccp(0.5,0.5),touchNum=2,isShowNum=true})
    end

    self.itemBkg:setPosition(bgWidth/2-((#itemTable-1)*90-10)/2,bgHeight/2+15)--150

end

function acWyjzShowReward:dispose()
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


