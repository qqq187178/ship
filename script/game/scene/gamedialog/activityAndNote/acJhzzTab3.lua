acJhzzTab3 ={}
function acJhzzTab3:new(layerNum)
        local nc={}
    setmetatable(nc,self)
    self.__index=self
    self.rankList={}
    self.bgLayer=nil
    self.layerNum=layerNum
    self.tv = nil
    self.loveGems=nil
    self.bgWidth =G_VisibleSizeWidth-40
    self.bgHeight=G_VisibleSizeHeight-182
    self.rewardBtn =nil
    self.needIphone5Height_1 = 0
    self.name=G_getShowNameForGm(playerVoApi:getUid(),playerVoApi:getPlayerName())
    self.rank=nil
    self.isCurr=true
    if G_isIphone5() == true or G_isIphoneX() == true then
        self.needIphone5Height_1 =20
    end
    G_ap("public/acBbw/acBbwImages2021")
    return nc;

end
function acJhzzTab3:dispose( )
    self.bgLayer=nil
    self.layerNum=nil
    self.rankList=nil
    self.tv = nil
    self.loveGems=nil
    self.rank=nil
    self.bgWidth =nil
    self.bgHeight=nil
    self.needIphone5Height_1 =nil
    self.rewardBtn =nil
    self.name =nil
    self.isCurr =nil
    G_rp("public/acBbw/acBbwImages2021")
    G_rj("public/acJhzz/ac_jhzz_banner.png")
end

function acJhzzTab3:init(layerNum)
    local strSize2 = 20
    local subPosH = 10
    if G_getCurChoseLanguage() =="cn" or G_getCurChoseLanguage() =="ko" or G_getCurChoseLanguage() =="ja" or G_getCurChoseLanguage() =="tw" then
        strSize2 =20
        subPosH =0
    end
    self.bgLayer=CCLayer:create()
    self.layerNum = layerNum

    self.rankList =acJhzzVoApi:getRankList()

    local function touch( )
    end 
    self.banner = G_addSp_noPlist(self.bgLayer, "public/acJhzz/ac_jhzz_banner.png", ccp(G_SW / 2,G_SH - 230), {anchorCcp=ccp(0.5,0.5)})

    local rewardTimeTitle = GetTTFLabel(getlocal("recRewardTime"),G_getLS(20,18))
    rewardTimeTitle:setAnchorPoint(ccp(0.5,0.5))
    rewardTimeTitle:setPosition(ccp(G_SW / 2,G_SH - 180))
    self.bgLayer:addChild(rewardTimeTitle)
    rewardTimeTitle:setColor(G_ColorYellowPro)

    local rechargeTimeLabel = GetTTFLabelWrap(acJhzzVoApi:getRewardTimeStr(),G_getLS(20,18),CCSizeMake(350,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    rechargeTimeLabel:setAnchorPoint(ccp(0.5,0.5))
    rechargeTimeLabel:setPosition(ccp(G_SW / 2,G_SH - 207))
    self.bgLayer:addChild(rechargeTimeLabel)
    rechargeTimeLabel:setColor(G_ColorYellowPro)

    local iphone5H = 20
    if G_isIphone5() == true or G_isIphoneX() == true then
        iphone5H =30
    end
    local rankPoint = acJhzzVoApi:getRankPoint( )
    local rankPointStr = GetTTFLabelWrap(getlocal("activity_jhzz_LoveGemsMayToShow",{rankPoint}),G_getLS(18,16),CCSizeMake(G_VisibleSizeWidth-100,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
    rankPointStr:setAnchorPoint(ccp(0,0.5))
    rankPointStr:setPosition(ccp(50,G_SH - 246))
    rankPointStr:setColor(G_ColorGreen)
    self.bgLayer:addChild(rankPointStr)

    local allLoveGems =acJhzzVoApi:getLoveGems()--activity_jhzz_myAllLoveGems
    self.loveGems =GetTTFLabelWrap(getlocal("activity_jhzz_myAllLoveGems",{allLoveGems}),G_getLS(18,16),CCSizeMake(350,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
    self.loveGems:setAnchorPoint(ccp(0,0))
    self.loveGems:setPosition(ccp(50,G_SH - 282))
    self.loveGems:setColor(G_ColorYellowPro)
    self.bgLayer:addChild(self.loveGems)

    local showTop = {"RankScene_rank","alliance_scene_button_info_name","activity_jhzz_loveGemsStr"}
    local rankPosH = {102,311,540}
    for i=1,3 do
        
        local rankLabel=GetTTFLabel(getlocal(showTop[i]),strSize2)
        rankLabel:setPosition(rankPosH[i],G_SH - 336)
        -- rankLabel:setAnchorPoint(ccp(0,1))
        self.bgLayer:addChild(rankLabel,2)
        rankLabel:setColor(G_ColorGreen)
    end
    local paramTb = {
        [2] = {acJhzzVoApi:getRankPoint()},
    }
    local tb = {paramTb = paramTb,anchorCcp = ccp(1, 0.5),touchNum = 20}
    G_addInfoBtn(self.bgLayer, self.layerNum, ccp(G_SW - 25, G_SH-186), 3, "activity_jhzz_d3_tip",tb)

    local function rankRFunc()
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        require "luascript/script/game/gamemodel/activity/acJjjgVoApi"
        local vo = acJhzzVoApi:getAcVo()
        local rTb = {}
        for k, v in pairs(vo.acCfg.rankReward) do
            table.insert(rTb, {range=v.range, r=v.reward})
        end
        acJjjgVoApi:showRankRewardSD(self.layerNum+1, rTb)
    end
    local rankReward = G_addBtn(self.bgLayer, self.layerNum, ccp(G_SW - 30, G_SH-265), "", "adj_icon_rewardPreview.png", "adj_icon_rewardPreview.png", rankRFunc, {anchorCcp=ccp(1, 0.5), childNum=1, touchNum=5})

    local function rewardHandler( )
        local rank =nil
        local rankList = acJhzzVoApi:getRankList()
        local listNum = SizeOfTable(rankList)
        local myUid = playerVoApi:getUid()
        for i=1,listNum do
            if rankList[i][1]==myUid then
                rank =i
            end
        end

        local function getRankCallBack( fn,data )
            local ret,sData=base:checkServerData(data)
            if ret ==true then
                if sData.data and sData.data.reward then
                    local reward = FormatItem(sData.data.reward,false)
                    for k,v in pairs(reward) do
                        G_addPlayerAward(v.type,v.key,v.id,tonumber(v.num),nil,true)
                    end
                    G_showRewardTip(reward)
                end
                if sData.data and sData.data.jhzz.r then
                    acJhzzVoApi:setRewardHas(sData.data.jhzz.r)
                    self.rewardBtn:setEnabled(false)
                end
            elseif sData.ret == -1975 then
                self:socketRefresh( )
            end
        end

        socketHelper:jhzzSend(getRankCallBack,"rankreward",nil,nil,nil,rank)--rank 排名
    end 

    self.rewardBtn = GetButtonItem("BtnRecharge.png","BtnRecharge_Down.png","BtnRecharge_Down.png",rewardHandler,nil,getlocal("newGiftsReward"),25,11)
    self.rewardBtn:setAnchorPoint(ccp(0.5,0.5))
    local rewardMenu=CCMenu:createWithItem(self.rewardBtn)
    rewardMenu:setPosition(ccp(G_SW / 2,74))
    rewardMenu:setTouchPriority(-(self.layerNum-1)*20-5)
    self.bgLayer:addChild(rewardMenu,2)
    self.rewardBtn:setEnabled(false)

    local acVo = acJhzzVoApi:getAcVo()
    if base.serverTime > acVo.acEt -86400 then
        local rankList = acJhzzVoApi:getRankList()
        local listNum = SizeOfTable(rankList)
        local myUid = playerVoApi:getUid()
        for i=1,listNum do
            if rankList[i][1]==myUid then
                print("here?33333",i)
                self.rewardBtn:setEnabled(true)
            end
        end
    end
    if acJhzzVoApi:getRewardHas() ==1 then
        self.rewardBtn:setEnabled(false)
    end
    
    self:initTableView()

    return self.bgLayer
end

function acJhzzTab3:eventHandler( handler,fn,idx,cel )
   if fn=="numberOfCellsInTableView" then 
        if(next(self.rankList)==nil)then
            return 0
        end
        return #self.rankList
   elseif fn=="tableCellSizeForIndex" then
        return CCSizeMake(G_SW,65)
   elseif fn=="tableCellAtIndex" then
        local cell=CCTableViewCell:new()
        cell:autorelease()
        local function touch( )
        end        
        local WH = 60
        local cellIdx = idx + 1
        local cellData = self.rankList[cellIdx]
        if cellData then
            local backSprie =LuaCCScale9Sprite:createWithSpriteFrameName("newUI_bkg9.png",CCRect(14, 14, 1, 1),touch)
            backSprie:setContentSize(CCSizeMake(620,WH))
            backSprie:setAnchorPoint(ccp(0,0))
            backSprie:setTag(1000+idx)
            backSprie:setPositionX(10)
            cell:addChild(backSprie)
            -- 排名值
            if cellIdx >= 1 and cellIdx <= 3 then
                local rankicon = "common_rank"..cellIdx.."Icon.png"
                local rankNumIcon = G_addSp(cell, ccp(100, WH / 2), rankicon, {scale = 0.7,anchorCcp=ccp(0.5, 0.5), childNum=2})
            else
                G_addWrapLb(cell, ccp(100, WH / 2), cellIdx, 20, 60, {anchorCcp=ccp(0.5, 0.5), lbType="center", lbTypeV="center"})
            end
           -- 玩家名字
           local nameLb = G_addWrapLb(cell, ccp(G_SW / 2 - 5, WH/2), cellData[2], G_getLS(20, 18), 230, {anchorCcp=ccp(0.5, 0.5), lbType="center", childNum=2})
           -- 积分
           local valueLb = G_addLb(cell, ccp(540, WH/2), FormatNumber(cellData[3]), G_getLS(20,18), {anchorCcp=ccp(0.5, 0.5), childNum=2})
        end
        return cell
   elseif fn=="ccTouchBegan" then
       self.isMoved=false
       return true
   elseif fn=="ccTouchMoved" then
       self.isMoved=true
   elseif fn=="ccTouchEnded"  then
       
   end
end

function acJhzzTab3:socketRefresh( )
    local function sendRequestCallBack(fn,data )
        local ret,sData = base:checkServerData(data)
        if ret==true then
            -- print("yes~~socketRefresh receive~~~")
            if sData.data and sData.ranklist then
                acJhzzVoApi:setRankList(sData.ranklist)
                acJhzzVoApi:setCurrTime(sData.ts)
                acJhzzVoApi:setCurrType(false)
                local recordPoint = self.tv:getRecordPoint()
                self.tv:reloadData()
                self.tv:recoverToRecordPoint(recordPoint)
            end
        end
    end
    socketHelper:jhzzSend(sendRequestCallBack,"ranklist")
end
function acJhzzTab3:tick( )
    if acJhzzVoApi:isRefreshAllServerData( )  ==true then
        self:socketRefresh()
    end
    local acVo = acJhzzVoApi:getAcVo()
    if base.serverTime > acVo.acEt -86400 then
        local rankList = acJhzzVoApi:getRankList()
        local listNum = SizeOfTable(rankList)
        local myUid = playerVoApi:getUid()
        if acJhzzVoApi:getRewardHas() ==0 then
            for i=1,listNum do
                if rankList[i][1]==myUid then
                    self.rewardBtn:setEnabled(true)
                end
            end
        end
    end

    local allLoveGems =acJhzzVoApi:getLoveGems()
    self.loveGems:setString(getlocal("activity_jhzz_myAllLoveGems",{allLoveGems}))
end

function acJhzzTab3:initTableView()
    local function callBack(...)
           return self:eventHandler(...)
    end
    local hd= LuaEventHandler:createHandler(callBack)
    self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(G_SW,665),nil)
    self.bgLayer:addChild(self.tv,1)
    self.tv:setPosition(ccp(0,G_SH - 1020))
    self.tv:setAnchorPoint(ccp(0,0))
    self.tv:setTableViewTouchPriority(-(self.layerNum-1) * 20 - 4)
    self.bgLayer:setTouchPriority(-(self.layerNum-1) * 20 - 1)
    self.tv:setMaxDisToBottomOrTop(120)
end
