acXpdhTab2 = commonDialog:new()
function acXpdhTab2:new()
    local nc = {}
    setmetatable(nc, self)
    self.__index = self
    return nc
end

function acXpdhTab2:init(layerNum, parent)
    self.bgLayer = CCLayer:create()
    self.layerNum = layerNum
    self.parent = parent
    
    self:initTableView()
    return self.bgLayer
end

function acXpdhTab2:initTableView()
    self.cfg=acXpdhVoApi:getExchangeListCfgForShow()
    local tvH = G_VisibleSizeHeight-340
    self.spItem = acXpdhVoApi:getSpecialPropCfg()
    local pNum=bagVoApi:getItemNumId(self.spItem.id)
    local costIcon = CCSprite:createWithSpriteFrameName(self.spItem.pic)
    costIcon:setScale(60/math.max(costIcon:getContentSize().width,costIcon:getContentSize().height))
    costIcon:setAnchorPoint(ccp(0.5,0.5))
    costIcon:setPosition(ccp(G_VisibleSizeWidth*0.5,tvH - 30))
    self.bgLayer:addChild(costIcon)
    tvH = tvH - 60
    self.hadNumLb = GetTTFLabel(tostring(pNum),G_getLS(20,18))
    self.hadNumLb:setAnchorPoint(ccp(0,0.5))
    self.hadNumLb:setPosition(ccp(costIcon:getPositionX()+30,costIcon:getPositionY()))
    self.bgLayer:addChild(self.hadNumLb)

    local function callBack(...)
        return self:eventHandler(...)
    end
    local hd = LuaEventHandler:createHandler(callBack)
    self.tv = LuaCCTableView:createWithEventHandler(hd, CCSizeMake(G_VisibleSizeWidth,tvH - 80), nil)
    self.tv:setTableViewTouchPriority(-(self.layerNum - 1) * 20 - 3)
    self.tv:setAnchorPoint(ccp(0, 0))
    self.tv:setPosition(0, 80)
    self.tv:setMaxDisToBottomOrTop(120)
    self.bgLayer:addChild(self.tv)

    self:updateUI()
end

function acXpdhTab2:eventHandler(handler, fn, idx, cel)
    if fn == "numberOfCellsInTableView" then
        if self.cfg then
            return SizeOfTable(self.cfg)
        end
        return 0
    elseif fn == "tableCellSizeForIndex" then
        return CCSizeMake(G_VisibleSizeWidth, 160)
    elseif fn == "tableCellAtIndex" then
        local cell = CCTableViewCell:new()
        cell:autorelease()
        
        local version = acXpdhVoApi:getVersion()

        local info=self.cfg[idx+1]

        local cellH=150
        local backSprie = LuaCCScale9Sprite:createWithSpriteFrameName("avt_infoBg.png",CCRect(79, 43, 1, 1), function () end)
        backSprie:setContentSize(CCSizeMake(G_VisibleSizeWidth-60, cellH))
        backSprie:setAnchorPoint(ccp(0.5, 0))
        backSprie:setPosition(G_VisibleSizeWidth*0.5,5)
        cell:addChild(backSprie)

        local iconSize = 100
        local fontSize = G_getLS(20,18)

        local rewardItem = FormatItem(info.r)[1]
        local function checkTvScroll()
            if self.tv:getScrollEnable() == true and self.tv:getIsScrolled() == false then
                return true
            else
                return false
            end
        end
        local rewardSp,scale=G_getItemIcon(rewardItem,iconSize,true,self.layerNum,checkTvScroll,nil,nil,nil,nil,true)
        rewardSp:setAnchorPoint(ccp(0.5,0.5))
        rewardSp:setPosition(ccp(70,cellH * 0.5+15))
        backSprie:addChild(rewardSp)
        rewardSp:setTouchPriority(-(self.layerNum-1)*20-2)
        -- G_addRectFlicker(rewardSp,1.4,1.4)

        local nameBg=CCSprite:createWithSpriteFrameName("avt_serverBg.png")
        nameBg:setAnchorPoint(ccp(0,1))
        nameBg:setPosition(120,rewardSp:getPositionY() + iconSize * 0.5)
        backSprie:addChild(nameBg)

        local nameLb=GetTTFLabelWrap(rewardItem.name,fontSize,CCSizeMake(backSprie:getContentSize().width-350,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
        nameLb:setAnchorPoint(ccp(0,0.5))
        nameLb:setPosition(ccp(10,nameBg:getContentSize().height * 0.5))
        nameBg:addChild(nameLb)

        local btnStr = getlocal("alienWeapon_compose")
        if version > 1 then
            btnStr = getlocal("activity_xpdh_btn2_v"..version)
        end
        local function resolveFun()
            if self.tv:getScrollEnable() == true and self.tv:getIsScrolled() == false then
                if G_checkClickEnable() == false then
                    do
                        return
                    end
                else
                    base.setWaitTime = G_getCurDeviceMillTime()
                end
                PlayEffect(audioCfg.mouseClick)
                local num = acXpdhVoApi:getExchangeTimesById(info.index)
                local pNum=bagVoApi:getItemNumId(self.spItem.id)
                if pNum and pNum>=info.num and num < info.count then
                    local exNum = 0
                    local function requestBackFun(fn,data)
                        local ret,sData=base:checkServerData(data)
                        if ret==true and sData.data.xpdh then
                            acXpdhVoApi:updateData(sData.data.xpdh)

                            G_dadian2("ac_xpdh_ex_"..info.index,exNum)
                            if sData.data.reward then
                                FormatItem2(sData.data.reward,false,true)
                            end
                            if sData.data.alien then
                                alienTechVoApi:setTechData(sData.data.alien)
                            end
                            self:updateUI()
                        end
                    end
                    local function sureFun(eNum)
                        exNum = eNum
                        socketHelper:xpdh_exchange(info.index,eNum,requestBackFun)
                    end
                
                    local maxNum=math.min(math.floor(pNum/info.num),info.count - num)
                    local td = acXpdhResolveDialog:new()
                    td:init(info,2,self.layerNum+1,sureFun,maxNum)
                end
            end
        end
        local exchangeItem=GetButtonItem("ac_hzdl_btn3.png","ac_hzdl_btn4.png","ac_hzdl_btn4.png",resolveFun,nil,btnStr,G_getLS(20,14))
        exchangeItem:setAnchorPoint(ccp(0.5,0.5))
        local exchangeMenu=CCMenu:createWithItem(exchangeItem)
        exchangeMenu:setPosition(backSprie:getContentSize().width-100,cellH*0.4)
        exchangeMenu:setTouchPriority(-(self.layerNum-1)*20-2)
        backSprie:addChild(exchangeMenu)

        if info.count and info.count > 0 then
            local num = acXpdhVoApi:getExchangeTimesById(info.index)
            local timesStr = getlocal("ac_xpdh_exchangeTimes",{num,info.count})
            if version > 1 then
                timesStr = getlocal("ac_xpdh_exchangeTimes_v"..version,{num,info.count})
            end
            local timesLb=GetTTFLabelWrap(timesStr,fontSize,CCSizeMake(backSprie:getContentSize().width-350,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
            timesLb:setAnchorPoint(ccp(0,0.5))
            timesLb:setPosition(nameBg:getPositionX(),(nameBg:getPositionY() - nameBg:getContentSize().height * 0.5-10)*0.5)
            backSprie:addChild(timesLb)

            if num >= info.count then--无合成次数
                timesLb:setColor(G_ColorRed)
                exchangeItem:setEnabled(false)
            end
        end

        local costIcon = CCSprite:createWithSpriteFrameName(self.spItem.pic)
        if costIcon then
            costIcon:setScale(60/math.max(costIcon:getContentSize().width,costIcon:getContentSize().height))
            costIcon:setAnchorPoint(ccp(0.5,0.5))
            costIcon:setPosition(ccp(exchangeMenu:getPositionX()-30,exchangeMenu:getPositionY()+exchangeItem:getContentSize().height*0.5+30))
            backSprie:addChild(costIcon) 
        end
        local costNumLb = GetTTFLabel(tostring(info.num),fontSize)
        costNumLb:setAnchorPoint(ccp(0,0.5))
        costNumLb:setPosition(ccp(costIcon:getPositionX()+30,costIcon:getPositionY()))
        backSprie:addChild(costNumLb)

        local pNum=bagVoApi:getItemNumId(self.spItem.id)
        if pNum and pNum<info.num then
            costNumLb:setColor(G_ColorRed)
            exchangeItem:setEnabled(false)
        end


        local function touchGaojisp(a,b,idxs)
            local flag= acXpdhVoApi:getCheckTb(info.index)
            local newFlag=0--是否屏蔽
            if flag and flag==1 then--已屏蔽
                newFlag=0
            else
                newFlag=1
            end   
            acXpdhVoApi:setCheckTb(info.index,newFlag) 
            self:updateUI()
        end

        local ssp1 = CCSprite:createWithSpriteFrameName("ac_pfzm_4.png")
        ssp1:setAnchorPoint(ccp(0,0))
        ssp1:setPosition(5,5)
        ssp1:setScale(1.2)
        backSprie:addChild(ssp1)

        local ssp2 = LuaCCSprite:createWithSpriteFrameName("ac_pfzm_3.png",touchGaojisp)
        ssp2:setAnchorPoint(ccp(0,0))
        ssp2:setPosition(5,5)
        ssp2:setTag(idx+1)
        ssp2:setScale(1.2)
        ssp2:setTouchPriority(-(self.layerNum-1)*20-2)
        backSprie:addChild(ssp2)

        local flag= acXpdhVoApi:getCheckTb(info.index)
        if flag and flag==1 then
            ssp2:setVisible(false)
        else
            ssp2:setVisible(true)
        end

        local slb=GetTTFLabel(getlocal("ac_pfzm_lb5"),G_getLS(22,18))
        slb:setAnchorPoint(ccp(0,0))
        slb:setPosition(40,6)
        backSprie:addChild(slb)

        return cell
    elseif fn == "ccTouchBegan" then
        self.isMoved = false
        return true
    elseif fn == "ccTouchMoved" then
        self.isMoved = true
    elseif fn == "ccTouchEnded" then
    end
end

function acXpdhTab2:updateUI()
    if self.spItem then
        local pNum=bagVoApi:getItemNumId(self.spItem.id)
        if self.hadNumLb then
            self.hadNumLb:setString(tostring(pNum))
        end
    end
    if self.tv then
        self.cfg=acXpdhVoApi:getExchangeListCfgForShow()
        local recordPoint=self.tv:getRecordPoint()
        self.tv:reloadData()
        self.tv:recoverToRecordPoint(recordPoint)
    end
end

function acXpdhTab2:dispose()
    self.hadNumLb = nil
    self.cfg = nil
    self.parent = nil
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer = nil
    end
end
