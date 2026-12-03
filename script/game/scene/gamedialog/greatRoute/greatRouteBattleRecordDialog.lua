greatRouteBattleRecordDialog=commonDialog:new()

function greatRouteBattleRecordDialog:new(layerNum)
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    nc.showData = nil
    nc.listTv = nil
    nc.tvNum = 0

    CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/nbSkill.plist")--信息条背景

    require "luascript/script/game/scene/gamedialog/Boss/BossBattleSceneNew"
    return nc
end

function greatRouteBattleRecordDialog:refreshList()
    self.showData = greatRouteVoApi:getBattleLog()
    self.tvNum = SizeOfTable(self.showData)
end

--设置对话框里的tableView
function greatRouteBattleRecordDialog:initTableView()

    if self.allTabs then
        for k,v in pairs(self.allTabs) do
            v:removeFromParentAndCleanup(true)
            self.allTabs[k] = nil
        end
    end
    
    self:refreshList()

    self.tvBgWidth = G_VisibleSizeWidth-50
    self.cellHeight = G_getLS(170,210)
    local function tvCallBack(...)
        return self:eventHandler(...)
    end
    local hd=LuaEventHandler:createHandler(tvCallBack)
    local tvHeight = G_VisibleSizeHeight-105-30
    self.listTv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(self.tvBgWidth,tvHeight),nil)
    self.listTv:setTableViewTouchPriority(-(self.layerNum-1)*20-3)
    self.listTv:setPosition(ccp(25,40))
    self.bgLayer:addChild(self.listTv)
    self.listTv:setMaxDisToBottomOrTop(80)

    self.panelLineBg:setAnchorPoint(ccp(0.5,0))
    self.panelLineBg:setPosition(G_VisibleSizeWidth/2,25)
    self.panelLineBg:setContentSize(CCSizeMake(self.panelLineBg:getContentSize().width,tvHeight+10))

    self.noNumLb = GetTTFLabelWrap(getlocal("serverWarLocal_noData"),25,CCSizeMake(G_VisibleSizeWidth-80,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    self.noNumLb:setAnchorPoint(ccp(0.5,0.5))
    self.noNumLb:setPosition(G_VisibleSizeWidth/2,G_VisibleSizeHeight/2)
    self.bgLayer:addChild(self.noNumLb,1)
    if self.tvNum>0 then
        self.noNumLb:setVisible(false)
    end
end

--这里是tableView的详细逻辑 handler:方法索引  fn:方法名 idx:cell索引 cel:cell
function greatRouteBattleRecordDialog:eventHandler(handler,fn,idx,cel)
    if fn=="numberOfCellsInTableView" then
        return self.tvNum
    elseif fn=="tableCellSizeForIndex" then
        return CCSizeMake(self.tvBgWidth,self.cellHeight)
    elseif fn=="tableCellAtIndex" then
        local cell=CCTableViewCell:new()
        cell:autorelease()

        local cellData = self.showData[idx+1]
        if cellData then

            local backSprie = LuaCCScale9Sprite:createWithSpriteFrameName("nbSkillBorder1.png",CCRect(79, 43, 1, 1),function ()end)
            backSprie:setContentSize(CCSizeMake(self.tvBgWidth-8,self.cellHeight-6))
            backSprie:setOpacity(150)
            backSprie:setAnchorPoint(ccp(0,0))
            backSprie:setPosition(ccp(4,6))
            cell:addChild(backSprie)

            local bgWidth = backSprie:getContentSize().width
            local bgHeight = backSprie:getContentSize().height

            local rid = cellData[1] -- 战报id
            local landId = cellData[2]
            local landCfg = greatRouteVoApi:getIslandCfg(landId)
            local getPoint = cellData[3] -- 获得积分
            local winFlag = cellData[4]==0 and 2 or cellData[4] -- 胜负
            local recordTime = cellData[5]
            
            local islandSp = CCSprite:createWithSpriteFrameName("greatRoute_island"..landCfg.type..".png")
            islandSp:setAnchorPoint(ccp(0,0.5))
            islandSp:setPosition(20,bgHeight/2+15)
            local islandScale = 100/islandSp:getContentSize().height
            islandSp:setScale(islandScale)
            backSprie:addChild(islandSp,1)

            local islandNameLb = GetTTFLabelWrap(getlocal("greatRoute_island_name"..landCfg.type),G_getLS(22,18),CCSizeMake(bgWidth-300,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentBottom)
            islandNameLb:setAnchorPoint(ccp(0.5,0.5))
            islandNameLb:setPosition(islandSp:getPositionX()+islandSp:getContentSize().width*islandScale/2,25)
            backSprie:addChild(islandNameLb,1)

            local winLb = GetTTFLabelWrap(getlocal("oceanExpedition_battle_result_"..winFlag),G_getLS(22,18),CCSizeMake(bgWidth-300,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
            winLb:setAnchorPoint(ccp(0,1))
            winLb:setPosition(islandSp:getPositionX()+islandSp:getContentSize().width*islandScale+10,islandSp:getPositionY()+islandSp:getContentSize().height/2*islandScale)
            backSprie:addChild(winLb,1)
            if winFlag==1 then
                winLb:setColor(G_ColorEquipGreen)
            else
                winLb:setColor(G_ColorRed2)
            end
            
            local descLb = GetTTFLabelWrap(getlocal("greatRoute_battleLog_desc"..winFlag,{getlocal("greatRoute_island_name"..landCfg.type),nil,getPoint}),G_getLS(22,16),CCSizeMake(bgWidth-300,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentBottom)
            descLb:setAnchorPoint(ccp(0,0))
            descLb:setPosition(winLb:getPositionX(),islandSp:getPositionY()-islandSp:getContentSize().height/2*islandScale)
            backSprie:addChild(descLb,1)

            local dateLb = GetTTFLabelWrap(G_getDateStr(recordTime,true,false),G_t5,CCSizeMake(bgWidth-300,0),kCCTextAlignmentRight,kCCVerticalTextAlignmentTop)
            dateLb:setAnchorPoint(ccp(1,1))
            dateLb:setPosition(bgWidth-20,winLb:getPositionY())
            backSprie:addChild(dateLb,1)

            local function detailHandler()
                if self.listTv and self.listTv:getScrollEnable()==true and self.listTv:getIsScrolled()==false then
                    if G_checkClickEnable()==false then
                        do return end
                    else
                        base.setWaitTime=G_getCurDeviceMillTime()
                    end
                    PlayEffect(audioCfg.mouseClick)
                    local function requestDetailCallBack(battleData)
                        greatRouteVoApi:battlePlay(landId,battleData,true,self.layerNum+1)
                    end
                    greatRouteVoApi:requestBattleRecordDetail(requestDetailCallBack,rid)
                end
            end
            local detailItem=GetButtonItem("BtnCancleSmall.png","BtnCancleSmall_Down.png","BtnCancleSmall_Down.png",detailHandler,nil,getlocal("playerInfo"),G_getLS(28,26))
            local btnScale = 0.8
            detailItem:setScale(btnScale)
            detailItem:setPosition(bgWidth - detailItem:getContentSize().width*0.5*btnScale - 20,bgHeight/2-15)
            local detailBtn=CCMenu:createWithItem(detailItem)
            detailBtn:setTouchPriority(-(self.layerNum-1)*20-2)
            detailBtn:setPosition(0,0)
            backSprie:addChild(detailBtn)
        end

        return cell
    elseif fn=="ccTouchBegan" then
        return true
    elseif fn=="ccTouchMoved" then
    elseif fn=="ccTouchEnded"  then
    end
end

function greatRouteBattleRecordDialog:dispose()

    self.bgLayer:removeFromParentAndCleanup(true)
    self.bgLayer = nil

    self = nil    

    CCSpriteFrameCache:sharedSpriteFrameCache():removeSpriteFramesFromFile("public/nbSkill.plist")
    CCTextureCache:sharedTextureCache():removeTextureForKey("public/nbSkill.pvr.ccz")
end
