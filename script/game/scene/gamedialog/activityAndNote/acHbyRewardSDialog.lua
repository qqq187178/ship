--红包雨记录小面板
acHbyRewardSDialog=smallDialog:new()
function acHbyRewardSDialog:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    return nc
end

function acHbyRewardSDialog:init(layerNum,titleStr,rewardTb,playEffect)
    self.isTouch=nil
    self.layerNum=layerNum
    self.bgSize=CCSizeMake(560,500)
    self.dialogLayer=CCLayer:create()

    if playEffect == true then
        -- 红包雨
        local yuParticle = CCParticleSystemQuad:create("boatImage/mainUi/activity/acHby/acHby_yu.plist")
        yuParticle:setPositionType(kCCPositionTypeGrouped)
        yuParticle:setPosition(G_VisibleSizeWidth*0.5,G_VisibleSizeHeight)
        yuParticle:setAutoRemoveOnFinish(true) -- 自动移除
        self.dialogLayer:addChild(yuParticle,2)

        local daYuParticle = CCParticleSystemQuad:create("boatImage/mainUi/activity/acHby/acHby_dayu.plist")
        daYuParticle:setPositionType(kCCPositionTypeGrouped)
        daYuParticle:setPosition(G_VisibleSizeWidth*0.5,G_VisibleSizeHeight)
        daYuParticle:setAutoRemoveOnFinish(true) -- 自动移除
        self.dialogLayer:addChild(daYuParticle,3)

        local daYuParticle = CCParticleSystemQuad:create("boatImage/mainUi/activity/acHby/acHby_dayu.plist")
        daYuParticle:setPositionType(kCCPositionTypeGrouped)
        daYuParticle:setPosition(G_VisibleSizeWidth*0.5,G_VisibleSizeHeight)
        daYuParticle:setAutoRemoveOnFinish(true) -- 自动移除
        self.dialogLayer:addChild(daYuParticle,8)

        local xiaoYuParticle = CCParticleSystemQuad:create("boatImage/mainUi/activity/acHby/acHby_xiaoyu.plist")
        xiaoYuParticle:setPositionType(kCCPositionTypeGrouped)
        xiaoYuParticle:setPosition(G_VisibleSizeWidth*0.5,G_VisibleSizeHeight)
        xiaoYuParticle:setAutoRemoveOnFinish(true) -- 自动移除
        self.dialogLayer:addChild(xiaoYuParticle,4)

        local guangParticle = CCParticleSystemQuad:create("boatImage/mainUi/activity/acHby/acHby_guang.plist")
        guangParticle:setPositionType(kCCPositionTypeGrouped)
        guangParticle:setPosition(G_VisibleSizeWidth*0.5,G_VisibleSizeHeight*0.5)
        guangParticle:setAutoRemoveOnFinish(true) -- 自动移除
        self.dialogLayer:addChild(guangParticle,5)

        local xingParticle = CCParticleSystemQuad:create("boatImage/mainUi/activity/acHby/acHby_xing.plist")
        xingParticle:setPositionType(kCCPositionTypeGrouped)
        xingParticle:setPosition(G_VisibleSizeWidth*0.5,G_VisibleSizeHeight*0.5)
        xingParticle:setAutoRemoveOnFinish(true) -- 自动移除
        self.dialogLayer:addChild(xingParticle,6)  
    end

    local function close()
        PlayEffect(audioCfg.mouseClick)
        self:close()
    end
    self.bgLayer = G_getNewDialogBg(self.bgSize,titleStr,G_getLS(24,20),nil,self.layerNum,true,close)

    self.bgLayer:setPosition(G_VisibleSizeWidth/2,G_VisibleSizeHeight/2)
    self.bgLayer:setTouchPriority(-(layerNum-1)*20-1)
    self.dialogLayer:addChild(self.bgLayer,7)

    --确定
    local sureItem=GetButtonItem("BtnOkSmall.png","BtnOkSmall_Down.png","BtnOkSmall_Down.png",close,2,getlocal("confirm"),20)
    local sureMenu=CCMenu:createWithItem(sureItem)
    sureMenu:setPosition(ccp(self.bgSize.width * 0.5,60))
    sureMenu:setTouchPriority(-(self.layerNum-1)*20-4)
    self.bgLayer:addChild(sureMenu)

    local tvBg = LuaCCScale9Sprite:createWithSpriteFrameName("new_content_black.png",CCRect(9,9,2,2),function ()end)
    tvBg:setContentSize(CCSizeMake(self.bgSize.width-4,self.bgSize.height - 50 - 130))
    tvBg:setAnchorPoint(ccp(0.5,0))
    tvBg:setPosition(ccp(self.bgSize.width*0.5, 120))
    self.bgLayer:addChild(tvBg)

    local rwdNum = rewardTb ~= nil and SizeOfTable(rewardTb) or 0
    if rwdNum > 0 then
        local tv
        local function tvCallBack(handler,fn,idx,cel)
            if fn=="numberOfCellsInTableView" then
                return math.ceil(rwdNum/2)
            elseif fn=="tableCellSizeForIndex" then
                return  CCSizeMake(self.bgSize.width,100)
            elseif fn=="tableCellAtIndex" then
                local cell=CCTableViewCell:new()
                cell:autorelease()
                local function checkTvScroll()
                    if tv and tv:getScrollEnable()==true and tv:getIsScrolled()==false then
                        return true
                    else
                        return false
                    end
                end
                local fontSize = G_getLS(20,18)
                for i=1,2 do
                    local index = idx*2+i
                    if index <= SizeOfTable(rewardTb) then
                        local rewardItem = rewardTb[index]
                        local iconSp = G_getItemIcon(rewardItem,70,true,self.layerNum,checkTvScroll,nil,nil,nil,nil,nil,80)
                        iconSp:setAnchorPoint(ccp(0.5,0.5))
                        if i == 1 then
                            iconSp:setPosition(ccp(50,50))
                        else
                            iconSp:setPosition(ccp(self.bgSize.width*0.5+45,50))
                        end
                        iconSp:setTouchPriority(-(self.layerNum-1)*20-2)
                        cell:addChild(iconSp)

                        local nameLb = GetTTFLabelWrap(rewardItem.name,fontSize,CCSizeMake(self.bgSize.width*0.5-105,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
                        nameLb:setAnchorPoint(ccp(0,1))
                        nameLb:setPosition(iconSp:getPositionX()+50,iconSp:getPositionY()+45)
                        cell:addChild(nameLb)

                        local numLb=GetTTFLabel("x"..FormatNumber(rewardItem.num),fontSize)
                        numLb:setAnchorPoint(ccp(0,0))
                        numLb:setPosition(nameLb:getPositionX(),iconSp:getPositionY()-35)
                        cell:addChild(numLb)
                    end
                end
                return cell
            elseif fn=="ccTouchBegan" then
                isMoved=false
                return true
            elseif fn=="ccTouchMoved" then
                isMoved=true
            elseif fn=="ccTouchEnded"  then

            end
        end
        local hd= LuaEventHandler:createHandler(tvCallBack)
        tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(tvBg:getContentSize().width,tvBg:getContentSize().height-10),nil)
        tv:setTableViewTouchPriority(-(self.layerNum-1)*20-3)
        tv:setPosition(ccp(0,5))
        tvBg:addChild(tv)
        tv:setMaxDisToBottomOrTop(80)
    else
        G_addWrapLb(tvBg, ccp(G_getW(tvBg)/2, G_getH(tvBg)/2), getlocal("ac_hby_noTip"), G_t4, G_getW(tvBg)-100,{anchorCcp=ccp(0.5,0.5),lbType="center",lbTypeV="center",childNum=1})
    end

    self:show() 
    
    local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackBg.png",CCRect(0,0,10,10),function()end)
    touchDialogBg:setTouchPriority(-(self.layerNum-1)*20-1)
    touchDialogBg:setContentSize(CCSizeMake(G_VisibleSizeWidth,G_VisibleSizeHeight))
    touchDialogBg:setOpacity(180)
    touchDialogBg:setPosition(G_VisibleSizeWidth/2,G_VisibleSizeHeight/2)
    self.dialogLayer:addChild(touchDialogBg,1)
    touchDialogBg:setIsSallow(true) -- 点击事件透下去

    sceneGame:addChild(self.dialogLayer,self.layerNum)
    return self.dialogLaye
end

function acHbyRewardSDialog:dispose()
    self = nil
end