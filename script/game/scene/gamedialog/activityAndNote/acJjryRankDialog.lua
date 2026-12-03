acJjryRankDialog=commonDialog:new()

function acJjryRankDialog:new()
    local nc = {}
    setmetatable(nc, self)
	self.__index=self
	return nc
end	

function acJjryRankDialog:initBg()

    if self.panelLineBg then
        self.panelLineBg:setVisible(false)
    end

    self.vo= acJjryVoApi:getAcVo()
    
    local timeTips=GetTTFLabel(getlocal("activity_timeLabel") .. " :",G_getLS(20,16))
    timeTips:setColor(ccc3(101,227,254))
    timeTips:setAnchorPoint(ccp(0.5,0.5))
    timeTips:setPosition(ccp(G_SW / 2,G_SH - 90))
    self.bgLayer:addChild(timeTips,5)

    local timeStr=activityVoApi:getActivityTimeStr(self.vo.et - 86400,self.vo.et)
    local timeLabel=GetTTFLabel(timeStr,G_getLS(20,16))
    timeLabel:setAnchorPoint(ccp(0.5,0.5))
    timeLabel:setPosition(ccp(G_SW / 2,G_getPy(timeTips) - 22))
    self.bgLayer:addChild(timeLabel,5)
    self.timeLabel = timeLabel
    local paramTb = {
        [1] = {self.vo.acCfg.drawScore},
        [2] = {self.vo.acCfg.rankLimit}
    }
    local tbstr = "ac_jjry_rank_des"
    if self.vo and self.vo.appear and self.vo.appear >= 2 then
        tbstr = "ac_jjry_rank_des_v" ..self.vo.appear .. "_"
    end 
    local tb = {paramTb = paramTb,childNum = 5,anchorCcp = ccp(1, 0.5)}
    G_addInfoBtn(self.bgLayer, self.layerNum,ccp(G_SW - 18, G_SH-105), 3, tbstr,tb)
end


function acJjryRankDialog:initTableView()
    self.vo = acJjryVoApi:getAcVo()
    self.lbXTb = {55, 297, 530}
    local tvY = 115
    local tvH = G_SH - 165 - 115

    local function callBack(...)
        return self:eventHandler(...)
    end
    local hd= LuaEventHandler:createHandler(callBack)
    self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(G_SW, tvH),nil)
    self.bgLayer:setTouchPriority(-(self.layerNum-1)*20-1)
    self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-3)
    self.tv:setPosition(ccp(0,tvY))
    self.bgLayer:addChild(self.tv)

    local titleFloor = LuaCCScale9Sprite:createWithSpriteFrameName("newUI_bkg6.png", CCRect(9, 9, 2, 2),function()end)
    titleFloor:setAnchorPoint(ccp(0.5, 0.5))
    titleFloor:setContentSize(CCSize(G_SW - 20,26))
    titleFloor:setPosition(ccp(G_SW / 2,G_SH - 150 ))
    self.bgLayer:addChild(titleFloor)

    local title1 = G_addLb(titleFloor, ccp(45, 13),getlocal("rank"),22,{anchorCcp=ccp(0.5, 0.5)})
    local title2 = G_addLb(titleFloor, ccp(230, 13),getlocal("ac_ftyx_rank_tab2_title"),22,{anchorCcp=ccp(0.5, 0.5)})
    local title3 = G_addLb(titleFloor, ccp(515, 13),getlocal("ac_ftyx_rank_tab3_title"),22,{anchorCcp=ccp(0.5, 0.5)})


     -- 排名奖励预览
     local function showRFunc()
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        self:clickRewardBack()
    end
    local btnPreview = G_addBtn(self.bgLayer, self.layerNum, ccp(G_SW- 50, 55),"", "adj_icon_rewardPreview.png", "adj_icon_rewardPreview.png", showRFunc, {anchorCcp=ccp(0.5, 0.5), childNum=5, touchNum=7})
    self:updateUI()
end

function acJjryRankDialog:clickRewardBack()
    local params = {
        layerNum = self.layerNum + 1,
    }
    acJjryVoApi:showRewardDialog(params)
end

function acJjryRankDialog:eventHandler(handler,fn,idx,cel)
    local vo = acJjryVoApi:getAcVo()
    local taskList = vo.ranklist
    local cellH=115
    if fn=="numberOfCellsInTableView" then
        if(next(taskList)==nil)then
            return 0
        end
        return #taskList
    elseif fn=="tableCellSizeForIndex" then
        return CCSizeMake(G_SW, cellH)
    elseif fn=="tableCellAtIndex" then
        local cell=CCTableViewCell:new()
        cell:autorelease()
        local function cellClick()
            -- body
        end
        local cellIdx = idx + 1
        local cellData = taskList[cellIdx]
        if cellData then
             -- 背景
             local bgStr = "ac_bbw_rank_bkg"..cellIdx..".png"
             if idx >= 3 then
                 bgStr = "ac_bbw_rank_bkg4.png"
             end
             local cellBkg = G_addSp(cell, ccp(G_SW/2, cellH/2), bgStr, {anchorCcp=ccp(0.5, 0.5), childNum=1})
     
             local bgWidth = cellBkg:getContentSize().width
             local bgHeight = G_getH(cellBkg)
     
             -- 排名值
             local rankSpX = self.lbXTb[1]
             local rankSpY = bgHeight/2
             if cellIdx >= 1 and cellIdx <= 3 then
                 local rankicon = "common_rank"..cellIdx.."Icon.png"
                 local rankNumIcon = G_addSp(cell, ccp(rankSpX, cellBkg:getPositionY()), rankicon, {anchorCcp=ccp(0.5, 0.5), childNum=2})
             else
                 local numBg = G_addSp(cell, ccp(rankSpX, cellBkg:getPositionY()), "common_rank4Icon.png", {anchorCcp=ccp(0.5, 0.5), childNum=2})
                 G_addWrapLb(numBg, getCenterPoint(numBg), cellIdx, 20, 60, {anchorCcp=ccp(0.5, 0.5), lbType="center", lbTypeV="center"})
             end
     
             -- 头像
             local params = {}
             params.posX = 160
             params.posY = cellBkg:getPositionY()+40
             params.headWidth = 80
             params.parent = cell
             params.pic = cellData[4]
             params.border = cellData[5]
             params.add = cellData[6]
             G_addPhotoCommon(params)
             
            -- 玩家名字
            local nameLb = G_addWrapLb(cell, ccp(bgWidth / 2, G_getH(cellBkg)/2), cellData[3], G_getLS(20, 18), 230, {anchorCcp=ccp(0.5, 0.5), lbType="center", childNum=2})
           
            -- 积分
            local valueLb = G_addLb(cell, ccp(G_getW(cellBkg) - 90, G_getH(cellBkg)/2), cellData[7], G_getLS(22,20), {anchorCcp=ccp(0.5, 0.5), childNum=2,fColor = ccc3(75, 226, 125)})
        end
        return cell
    elseif fn=="ccTouchBegan" then
        return true
    elseif fn=="ccTouchMoved" then

    elseif fn=="ccTouchEnded"  then
       
    end
end

function acJjryRankDialog:refreshSelfRank()
    if self.rankSelfLayer then
        self.rankSelfLayer:removeFromParentAndCleanup(true)
        self.rankSelfLayer = nil
    end
    self.rankSelfLayer = CCLayer:create()
    self.rankSelfLayer:setAnchorPoint(ccp(0,0))
    self.rankSelfLayer:setPosition(0, 0)
    self.bgLayer:addChild(self.rankSelfLayer, 4)

    -- local selfRankContainer = G_addSp(self.rankSelfLayer, ccp(0,0), "ac_ftyx_rank_floor.png", {anchorCcp=ccp(0, 0)})
    local selfRankContainer = LuaCCScale9Sprite:createWithSpriteFrameName("ac_ftyx_rank_floor.png", CCRect(300, 10, 10, 10),function()end)
    selfRankContainer:setAnchorPoint(ccp(0.5, 0.5))
    selfRankContainer:setPosition(G_SW / 2,53)
    selfRankContainer:setContentSize(CCSize(G_SW - 10, 105))
    self.rankSelfLayer:addChild(selfRankContainer)

    local vo = acJjryVoApi:getAcVo()
    local selfLbX = 30
    local scoreNum = vo.p
    local rankNum =  vo.selfrank
    local rankStr =  getlocal("ac_zlcb_wsb")
    local lbW = 490
    local lbSize = G_getLS(22, 20)
    -- 我的积分
    local str = getlocal("ac_ftyx_rank_num",{scoreNum})
    local scoreLb = G_addWrapLb(selfRankContainer, ccp(selfLbX, G_getH(selfRankContainer)-35), str, lbSize, lbW , {anchorCcp=ccp(0, 0.5), lbType="left", childNum=1})
    -- 我的排名
    if rankNum ~= -1 then
        rankStr = rankNum
    end
    local rankLbStr = getlocal("ac_yjxd_rank_myrank", {rankStr})
    G_addWrapLb(selfRankContainer, ccp(selfLbX, scoreLb:getPositionY() - G_getH(scoreLb)-5), rankLbStr, lbSize, lbW , {anchorCcp=ccp(0, 0.5), lbType="left", childNum=1})
end

function acJjryRankDialog:updateUI()
    if G_checkCanRrefreshAfterRequest(self,{layerType="CCLayer"}) == false then
        return
    end
    local vo = acJjryVoApi:getAcVo()
    if vo ~= nil then
        if activityVoApi:isStart(vo) == false then
            if self ~= nil then
                self:close()
            end
        elseif self ~= nil then
            if G_checkCanRrefreshAfterRequest(self,{layerType="CCLayer"})== true then
                self.tv:reloadData()
                self:refreshSelfRank()
            end
        end
    end
end

function acJjryRankDialog:dispose()
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer=nil
    end
end