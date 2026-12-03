acDouble112019Dialog=commonDialog:new()

function acDouble112019Dialog:new(layerNum,gotTabIdx)
    local nc={
        btnLayerNum=100,
    }
    setmetatable(nc,self)
    self.__index=self
    self.layerNum=layerNum

    self.tab1 = nil
    self.tabLayer1 = nil
    self.tab2 = nil
    self.tabLayer2 = nil
    self.tab3 = nil
    self.tabLayer3 = nil
    self.gotTabIdx=gotTabIdx

    require "luascript/script/config/gameconfig/double112019Cfg"
    local vo=acDouble112019VoApi:getAcVo()
    local cfg=double112019Cfg["cfg"..vo.cfg]
    vo:updateSpecialData(cfg)

    CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/acTopBkg.plist")
    CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/acDouble11.plist")
    CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/ac_germancard.plist")

    G_ap("public/acDouble112019")
    G_ap("public/acDouble112019Ac")

    spriteController:addPlist("public/acTthq/acTthqImage.plist")
    spriteController:addTexture("public/acTthq/acTthqImage.pvr.ccz")

    spriteController:addPlist("public/vipShop2Images.plist")
    spriteController:addTexture("public/vipShop2Images.pvr.ccz")

    G_ap("public/heroMinister",1)
    G_ap("public/heroMinisterIcon2",1)
    G_ap("public/heroMinisterIcon3",1)
    G_ap("public/heroMinisterIcon4",1)
    G_ap("public/heroMinisterIcon5",1)
    G_ap("public/heroMinisterIcon6",1)

    G_ap("public/acDouble112021/acDouble112021")
    G_ap("public/acDouble112021/acDouble112021_2")

    G_ap("public/acDouble112022/acDouble112022Img")

    base.pauseSync = true

    return nc
end

function acDouble112019Dialog:doUserHandler()
    -- self:showActivityBg(175)
    if self.panelLineBg then
        self.panelLineBg:setVisible(false)
    end
end

function acDouble112019Dialog:resetTab()
    local tabY = self.bgSize.height-110
    local index=0
    for k,v in pairs(self.allTabs) do
         local  tabBtnItem=v

         if index==0 then
           tabBtnItem:setPosition(119,tabY)
         elseif index==1 then
           tabBtnItem:setPosition(320,tabY)
         elseif index==2 then
           tabBtnItem:setPosition(521,tabY)
         end
         if index==self.selectedTabIndex then
            tabBtnItem:setEnabled(false)
         end
         index=index+1
    end
end

function acDouble112019Dialog:initTableView()
    self:tabClick(self.gotTabIdx or 0)
    local function refreshListener(event,data)
        if self.spGiftIcon == nil then
            self.openSpFlag = true
        end
    end
    self.refreshListener=refreshListener
    eventDispatcher:addEventListener("double112019.checkSp",refreshListener)
end

--点击tab页签 idx:索引
function acDouble112019Dialog:tabClick(idx)
    if newGuidMgr:isNewGuiding() then --新手引导
      do
          return
      end
    end
    PlayEffect(audioCfg.mouseClick)

    self:tabClickColor(idx)

    local vo=acDouble112019VoApi:getAcVo()
    local function callFun(sData)
        for k,v in pairs(self.allTabs) do
             if v:getTag()==idx then
                v:setEnabled(false)
                self.selectedTabIndex=idx
             else
                v:setEnabled(true)
             end
        end
        
        if idx==1 then
            if self.tabLayer2==nil then
                if acDouble112019VoApi:getDescVer() == 1 then
                    require "luascript/script/game/scene/gamedialog/activityAndNote/acDouble112019Tab2New"
                    self.tab2=acDouble112019Tab2New:new()
                    self.tabLayer2=self.tab2:init(self.layerNum)
                    self.bgLayer:addChild(self.tabLayer2,2)
                else
                    require "luascript/script/game/scene/gamedialog/activityAndNote/acDouble112019Tab2"
                    self.tab2=acDouble112019Tab2:new()
                    self.tabLayer2=self.tab2:init(self.layerNum)
                    self.bgLayer:addChild(self.tabLayer2,2)
                end
            else
                self.tabLayer2:setVisible(true)
            end
            
            if self.tabLayer1 ~= nil then
                self.tabLayer1:setVisible(false)
                self.tabLayer1:setPosition(ccp(10000,0))
            end
            if self.tabLayer3 ~= nil then
                self.tabLayer3:setVisible(false)
                self.tabLayer3:setPosition(ccp(10000,0))
            end
            
            if self.tab2.updateUI then
              self.tab2:updateUI()
            end
            self.tabLayer2:setPosition(ccp(0,0))        
        elseif idx==0 then
            if self.tabLayer2~=nil then
                self.tabLayer2:setPosition(ccp(999333,0))
                self.tabLayer2:setVisible(false)
            end
            if self.tabLayer3 ~= nil then
                self.tabLayer3:setVisible(false)
                self.tabLayer3:setPosition(ccp(10000,0))
            end
            
            if self.tabLayer1==nil then
                require "luascript/script/game/scene/gamedialog/activityAndNote/acDouble112019Tab1"
                self.tab1=acDouble112019Tab1:new()
                self.tab1.dialog =self
                self.tabLayer1=self.tab1:init(self.layerNum)
                self.bgLayer:addChild(self.tabLayer1,1)
            else
                 self.tabLayer1:setVisible(true)
            end

            if self.tab1.updateUI then
              self.tab1:updateUI()
            end
            self.tabLayer1:setPosition(ccp(0,0))
        elseif idx==2 then
            if self.tabLayer2~=nil then
                self.tabLayer2:setPosition(ccp(999333,0))
                self.tabLayer2:setVisible(false)
            end
            if self.tabLayer1 ~= nil then
                self.tabLayer1:setVisible(false)
                self.tabLayer1:setPosition(ccp(10000,0))
            end

            local function gotoTab1()
              self:tabClick(1)
            end
            if self.tabLayer3==nil then
                if vo and vo.appear == 3 then -- appear == 3 的话第三个页签是排行榜界面
                    require "luascript/script/game/scene/gamedialog/activityAndNote/acDouble112019Tab3Rank"
                    self.tab3=acDouble112019Tab3Rank:new()
                    self.tabLayer3=self.tab3:init(self.layerNum)
                    self.bgLayer:addChild(self.tabLayer3,3)
                else
                    require "luascript/script/game/scene/gamedialog/activityAndNote/acDouble112019Tab3"
                    self.tab3=acDouble112019Tab3:new()
                    self.tabLayer3=self.tab3:init(self.layerNum,gotoTab1)
                    self.bgLayer:addChild(self.tabLayer3,3)
                end                
            else
                 self.tabLayer3:setVisible(true)
            end

            -- 排行榜数据的处理
            if vo and vo.appear == 3 and sData and sData.data then
                local selfRank
                if sData.data.selfrank then
                    selfRank = sData.data.selfrank
                end
                local rankList
                if sData.data.ranklist then -- 排行数据
                    rankList = sData.data.ranklist
                end

                if self.tab3.refreshData then
                    self.tab3:refreshData(selfRank, rankList)
                end
            end

            if self.tab3.updateUI then
              self.tab3:updateUI()
            end
            self.tabLayer3:setPosition(ccp(0,0))
        end
    end

    local function getRawardCallback(fn,data)
        local ret,sData = base:checkServerData(data)
        if ret==true then
            if sData and sData.data and sData.data.double112019 then
                if sData.data.double112019 then
                    acDouble112019VoApi:updateData(sData.data.double112019)
                end
                callFun(sData)
            end
        end
    end
    local pageIndex = idx+1
    if pageIndex == 1 and acDouble112019VoApi:isInTime() then
        local otherData,shop = acDouble112019VoApi:returWhiPanicShop( ) --    根据配置 时间  自己计算 进入游戏时当前的抢购商店为第几个
        socketHelper:double112019Refresh(getRawardCallback,pageIndex,shop)
    elseif pageIndex == 3 and vo and vo.appear == 3 then
        socketHelper:double112019getRankD(getRawardCallback)
    else
        socketHelper:double112019Refresh(getRawardCallback,pageIndex)
    end
end

function acDouble112019Dialog:openSpGiftDialog()
    local endTs,giftTb,price1,price2,shopId=acDouble112019VoApi:getSpGiftData(true)
    if endTs and endTs > 0 and giftTb then
        require "luascript/script/game/scene/gamedialog/activityAndNote/acDouble112019SpDialog"
        self.spSmallDialog=acDouble112019SpDialog:new(self.layerNum+1)
        local dialog=self.spSmallDialog:init(giftTb,price1,price2,shopId,self)
        sceneGame:addChild(dialog,self.layerNum+1)
    end
end

function acDouble112019Dialog:showSpGiftIcon()
    local endTs=acDouble112019VoApi:getSpGiftData()
    -- print("~~~~~~~~~showSpGiftIcon: ", endTs, data)
    if endTs and endTs > 0 then
        if self.spGiftIcon == nil then
            local function showGiftIcon(hd,fn,idx)
                self:openSpGiftDialog()
            end
            self.spGiftIcon = LuaCCSprite:createWithSpriteFrameName("ac_double112019_spGiftIcon.png",showGiftIcon)
            self.spGiftIcon:setAnchorPoint(ccp(0.5,0.5))
            self.spGiftIcon:setPosition(ccp(G_VisibleSizeWidth-75,G_is5x(175,5)+G_getH(self.spGiftIcon)/2))
            self.bgLayer:addChild(self.spGiftIcon,4)
            self.spGiftIcon:setTouchPriority(-(self.layerNum-1)*20-10)

            local blendFunc=ccBlendFunc:new()
            blendFunc.src=GL_SRC_ALPHA
            blendFunc.dst=GL_ONE

            local backSp = CCSprite:createWithSpriteFrameName("ac_double112019_sp_back.png")
            backSp:setAnchorPoint(ccp(0.5,0.5))
            backSp:setPosition(ccp(self.spGiftIcon:getContentSize().width*0.5-4,80))
            self.spGiftIcon:addChild(backSp,-1)
            backSp:setBlendFunc(blendFunc) 
            backSp:runAction(CCRepeatForever:create(CCSequence:createWithTwoActions(CCFadeTo:create(0.5,255*0.6),CCFadeTo:create(0.5,225))))

            local addSp = CCSprite:createWithSpriteFrameName("ac_double112019_sp_10.png")
            addSp:setAnchorPoint(ccp(0.5,0.5))
            addSp:setPosition(ccp(self.spGiftIcon:getContentSize().width*0.5-12,100))
            self.spGiftIcon:addChild(addSp) 
            addSp:setBlendFunc(blendFunc)
            local acArr=CCArray:create()    
            for kk=1,10 do
                local frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName("ac_double112019_sp_"..kk..".png")
                acArr:addObject(frame)
            end
            local animation=CCAnimation:createWithSpriteFrames(acArr)
            animation:setDelayPerUnit(0.083)
            addSp:runAction(CCRepeatForever:create(CCAnimate:create(animation))) 

            local endTsLb = GetTTFLabel(GetTimeStrForFleetSlot(endTs),18)
            endTsLb:setAnchorPoint(ccp(0.5,0.5))
            endTsLb:setPosition(ccp(self.spGiftIcon:getContentSize().width * 0.5,16))
            self.spGiftIcon:addChild(endTsLb)
            endTsLb:setTag(8)
        else
            local endTsLb = tolua.cast(self.spGiftIcon:getChildByTag(8),"CCLabelTTF")
            if endTsLb then
                endTsLb:setString(GetTimeStrForFleetSlot(endTs))
            end
        end
        if self.openSpFlag == true then
            self.openSpFlag = nil
            self:openSpGiftDialog()
        end
    else
        if self.spGiftIcon then
            self.spGiftIcon:removeAllChildrenWithCleanup(true)
            self.spGiftIcon:removeFromParentAndCleanup(true)
            self.spGiftIcon = nil
        end
    end
end

function acDouble112019Dialog:playSpGiftIconAc()
    if self.spGiftIcon then
        self.spGiftIcon:runAction(CCSequence:createWithTwoActions(CCScaleTo:create(0.1,1.1),CCScaleTo:create(0.85,1)))
    end
end

function acDouble112019Dialog:removeSpSmallDialog()
    self.spSmallDialog = nil
end

function acDouble112019Dialog:tick()
    local vo=acDouble112019VoApi:getAcVo()
    if activityVoApi:isStart(vo) == false then -- 活动突然结束了并且当前板子还打开着，就要关闭板子
        if self then
            self:close()
            do return end
        end
    end
    self:showSpGiftIcon()
    if self and self.bgLayer and self.tab1 and self.tabLayer1 then 
        self.tab1:tick()
    end
    if self and self.bgLayer and self.tab2 and self.tabLayer2 then 
        self.tab2:tick()
    end
    if self and self.bgLayer and self.tab3 and self.tabLayer3 then 
        self.tab3:tick()
    end
    if self.spSmallDialog then
        self.spSmallDialog:tick()
    end
end


function acDouble112019Dialog:update()
    if self.tab1 and self.tab1.updateUI then
        self.tab1:updateUI()
    end
    if self.tab2 and self.tab2.updateUI then
        self.tab2:updateUI()
    end
    if self.tab3 and self.tab3.updateUI then
        self.tab3:updateUI()
    end
end

function acDouble112019Dialog:dispose()
    base.pauseSync = false

    G_rp("public/heroMinister",1,true)
    G_rp("public/heroMinisterIcon2",1,true)
    G_rp("public/heroMinisterIcon3",1,true)
    G_rp("public/heroMinisterIcon4",1,true)
    G_rp("public/heroMinisterIcon5",1,true)
    G_rp("public/heroMinisterIcon6",1,true)

    G_rp("public/acDouble112019")
    G_rp("public/acDouble112019Ac")

    spriteController:removePlist("public/acTthq/acTthqImage.plist")
    spriteController:removeTexture("public/acTthq/acTthqImage.pvr.ccz")

    spriteController:removePlist("public/vipShop2Images.plist")
    spriteController:removeTexture("public/vipShop2Images.pvr.ccz")

    G_rp("public/acDouble112021/acDouble112021")
    G_rp("public/acDouble112021/acDouble112021_2")

    G_rp("public/acDouble112022/acDouble112022Img")
    
    if self.refreshListener then
        eventDispatcher:removeEventListener("double112019.checkSp",self.refreshListener)
        self.refreshListener = nil
    end
    self.openSpFlag = nil
    self.spGiftIcon = nil
    if self.spSmallDialog then
        self.spSmallDialog:close()
        self.spSmallDialog = nil
    end
    if self.tab1~=nil then
        self.tab1:dispose()
    end
    if self.tab2~=nil then
        self.tab2:dispose()
    end
    if self.tab3~=nil then
        self.tab3:dispose()
    end
    self.tab1 = nil
    self.tabLayer1 = nil
    self.tab2 = nil
    self.tabLayer2 = nil
    self.tab3 = nil
    self.tabLayer3 = nil
    self.layerNum = nil
    self=nil
end
