acShwjTab2=commonDialog:new()

function acShwjTab2:new()
    local nc = {}
    setmetatable(nc, self)
    self.__index=self
    return nc
end 

function acShwjTab2:init(layerNum, parent)
    self.bgLayer = CCLayer:create()
    self.layerNum = layerNum
    self.parent = parent
    self.vo = acShwjVoApi:getAcVo()
    self:initTableView()
    return self.bgLayer
end

function acShwjTab2:initTableView()
    local vo = acShwjVoApi:getAcVo()
    local cfg = acShwjVoApi:getAcCfg()
    self.lbXTb = {55, 297, 530}
    local tvY = 115
    local tvH = G_SH - 215 - 115

    local cfg = acShwjVoApi:getAcCfg()
    local sy=G_SH-180
    local fontSize = G_getLS(20, 18)

    -- 活动时间
    local timeStr1 = acShwjVoApi:getTimeStr2()
    local timeLabel1 = G_addLb(self.bgLayer, ccp(G_SW/2, sy), getlocal("activity_timeLabel"), fontSize, {anchorCcp=ccp(0.5, 0),childNum=12,fColor=G_subTitleColor})
    local timeLabel2 = G_addLb(self.bgLayer, ccp(G_SW/2, sy), timeStr1, fontSize, {anchorCcp=ccp(0.5, 1),childNum=12})

    local function callBack(...)
        return self:eventHandler(...)
    end
    local hd= LuaEventHandler:createHandler(callBack)
    self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(G_SW, tvH),nil)
    self.bgLayer:setTouchPriority(-(self.layerNum-1)*20-1)
    self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-3)
    self.tv:setPosition(ccp(0,tvY))
    self.bgLayer:addChild(self.tv)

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
        local params = {
            layerNum = self.layerNum + 1,
        }
        acShwjVoApi:showRewardDialog(params)
    end
    local btnPreview = G_addBtn(self.bgLayer, self.layerNum, ccp(G_SW- 50, 55),"", "adj_icon_rewardPreview.png", "adj_icon_rewardPreview.png", showRFunc, {anchorCcp=ccp(0.5, 0.5), childNum=5, touchNum=7})

    local function drawFun()
        local function ttcallFun(fn,data)
            local ret,sData=base:checkServerData(data)
            if ret==true and sData.data then
                if sData.data.shwj then
                    acShwjVoApi:updateData(sData.data.shwj)
                end
                if self.drawBtn1 then
                    self.drawBtn1:setVisible(vo.rw==1)
                    self.drawBtn2:setVisible(vo.rw~=1)
                end
                FormatItem2(sData.data.reward, true, true)
            end
        end
        socketHelper:shwj_recerank(ttcallFun)
    end
    if acShwjVoApi:isDrawRankRewardTime() then
        if vo.bz1>cfg.rankLimit then

            local rankNum =  -1
            for k,v in pairs(vo.rlist) do
                if v[2]==playerVoApi:getUid() then
                    rankNum = k
                end
            end
            if rankNum~=-1 then
                self.drawBtn1 = G_addBtn(self.bgLayer, self.layerNum, ccp(G_SW- 180, 55), getlocal("activity_hadReward"), "newUI_btn3.png", "newUI_btn3.png", function()end, {anchorCcp=ccp(0.5, 0.5),childNum = 5})
                self.drawBtn1:setEnabled(false)
                self.drawBtn2=G_addBtn(self.bgLayer, self.layerNum, ccp(G_SW- 180, 55), getlocal("newGiftsReward"), "newUI_btn3.png", "newUI_btn3.png", drawFun, {anchorCcp=ccp(0.5, 0.5),childNum = 5})
                self.drawBtn1:setVisible(vo.rw==1)
                self.drawBtn2:setVisible(vo.rw~=1)
            end
        end
    end
end

function acShwjTab2:eventHandler(handler,fn,idx,cel)
    local vo = acShwjVoApi:getAcVo()
    local taskList = vo.rlist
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
            local valueLb = G_addLb(cell, ccp(G_getW(cellBkg) - 90, G_getH(cellBkg)/2), getlocal("ac_swsd_rank_jf", {cellData[7]}), G_getLS(22,20), {anchorCcp=ccp(0.5, 0.5), childNum=2,fColor = ccc3(75, 226, 125)})
        end
        return cell
    elseif fn=="ccTouchBegan" then
        return true
    elseif fn=="ccTouchMoved" then

    elseif fn=="ccTouchEnded"  then
       
    end
end

function acShwjTab2:refreshSelfRank()
    if self.rankSelfLayer then
        self.rankSelfLayer:removeFromParentAndCleanup(true)
        self.rankSelfLayer = nil
    end
    self.rankSelfLayer = CCLayer:create()
    self.rankSelfLayer:setAnchorPoint(ccp(0,0))
    self.rankSelfLayer:setPosition(0, 0)
    self.bgLayer:addChild(self.rankSelfLayer, 4)

    -- local selfRankContainer = G_addSp(self.rankSelfLayer, ccp(0,0), "ac_Shwj_rank_floor.png", {anchorCcp=ccp(0, 0)})
    local selfRankContainer = LuaCCScale9Sprite:createWithSpriteFrameName("ac_ftyx_rank_floor.png", CCRect(300, 10, 10, 10),function()end)
    selfRankContainer:setAnchorPoint(ccp(0.5, 0.5))
    selfRankContainer:setPosition(G_SW / 2,53)
    selfRankContainer:setContentSize(CCSize(G_SW - 10, 105))
    self.rankSelfLayer:addChild(selfRankContainer)

    local vo = acShwjVoApi:getAcVo()
    local selfLbX = 30
    local scoreNum = vo.bz1 or 0
    local rankNum =  -1
    for k,v in pairs(vo.rlist) do
        if v[2]==playerVoApi:getUid() then
            rankNum = k
        end
    end
    local rankStr =  getlocal("ac_zlcb_wsb")
    local lbW = 490
    local lbSize = G_getLS(22, 20)
    -- 我的积分
    local str = getlocal("ac_yjxd_rank_myscore",{scoreNum})
    local scoreLb = G_addWrapLb(selfRankContainer, ccp(selfLbX, G_getH(selfRankContainer)-35), str, lbSize, lbW , {anchorCcp=ccp(0, 0.5), lbType="left", childNum=1})
    -- 我的排名
    if rankNum ~= -1 then
        rankStr = rankNum
    end
    local rankLbStr = getlocal("ac_yjxd_rank_myrank", {rankStr})
    G_addWrapLb(selfRankContainer, ccp(selfLbX, scoreLb:getPositionY() - G_getH(scoreLb)-5), rankLbStr, lbSize, lbW , {anchorCcp=ccp(0, 0.5), lbType="left", childNum=1})
end

function acShwjTab2:updateUI()
    if G_checkCanRrefreshAfterRequest(self,{layerType="CCLayer"}) == false then
        return
    end
    local vo = acShwjVoApi:getAcVo()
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

function acShwjTab2:dispose()
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer=nil
    end
end