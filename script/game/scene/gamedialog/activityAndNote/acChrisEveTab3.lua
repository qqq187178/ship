acChrisEveTab3 ={}
function acChrisEveTab3:new(layerNum)
        local nc={}
    setmetatable(nc,self)
    self.__index=self
    self.rankList={}
    self.bgLayer=nil
    self.layerNum=layerNum
    self.tv = nil
    self.loveGems=nil
    self.bgWidth =G_VisibleSizeWidth
    self.bgHeight=G_VisibleSizeHeight-80
    self.rewardBtn =nil
    self.needIphone5Height_1 = 0
    self.name=G_getShowNameForGm(playerVoApi:getUid(),playerVoApi:getPlayerName())
    self.rank=nil
    self.isCurr=true
    if G_isIphone5() == true or G_isIphoneX() == true then
        self.needIphone5Height_1 =20
    end
    return nc;

end
function acChrisEveTab3:dispose( )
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
end

function acChrisEveTab3:init(layerNum)
    local strSize2 = G_getLS(22,18)
    local subPosH = 10

    self.bgLayer=CCLayer:create()
    self.layerNum = layerNum

    self.rankList =acChrisEveVoApi:getRankList()

    local function touch( )
    end 
    local wholeBgSp=LuaCCScale9Sprite:createWithSpriteFrameName("panelItemBg.png",CCRect(20, 20, 10, 10),touch)--拉霸动画背景
    wholeBgSp:setContentSize(CCSizeMake(self.bgWidth,self.bgHeight))
    self.bgLayer:addChild(wholeBgSp,1)
    wholeBgSp:setAnchorPoint(ccp(0,0))
    wholeBgSp:setPosition(ccp(0,23))
    wholeBgSp:setOpacity(0)


    local headBg=LuaCCScale9Sprite:createWithSpriteFrameName("acChrisEve_new_ubanner.png",CCRect(65,25,1,1),function () do return end end)
    headBg:setContentSize(CCSizeMake(640,222))
    headBg:setAnchorPoint(ccp(0.5,1))
    headBg:setPosition(ccp(wholeBgSp:getContentSize().width*0.5,wholeBgSp:getContentSize().height-20))
    wholeBgSp:addChild(headBg)

    local rewardTimeTitle = GetTTFLabel(getlocal("recRewardTime"),strSize2)
    rewardTimeTitle:setAnchorPoint(ccp(0.5,1))
    rewardTimeTitle:setPosition(ccp(headBg:getContentSize().width*0.5,headBg:getContentSize().height-75))
    headBg:addChild(rewardTimeTitle)
    rewardTimeTitle:setColor(G_ColorYellowPro)

    local rechargeTimeLabel = GetTTFLabelWrap(acChrisEveVoApi:getRewardTimeStr(),strSize2,CCSizeMake(350,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    rechargeTimeLabel:setAnchorPoint(ccp(0.5,1))
    rechargeTimeLabel:setPosition(ccp(headBg:getContentSize().width*0.5,headBg:getContentSize().height-100))
    headBg:addChild(rechargeTimeLabel)

    G_addSp(headBg, ccp(320,5), "acChrisEve_new_hint.png", {childNum=1,anchorCcp=ccp(0.5,0)})
    local rankPoint = acChrisEveVoApi:getRankPoint( )
    local rankPointStr = GetTTFLabelWrap(getlocal("activity_chrisEve_LoveGemsMayToShow",{rankPoint}),strSize2,CCSizeMake(G_VisibleSizeWidth-100,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    rankPointStr:setAnchorPoint(ccp(0.5,0))
    rankPointStr:setPosition(ccp(320,35))
    rankPointStr:setColor(ccc3(255,248,157))
    headBg:addChild(rankPointStr,2)

    local allLoveGems =acChrisEveVoApi:getLoveGems()--activity_chrisEve_myAllLoveGems
    self.loveGems =GetTTFLabelWrap(getlocal("activity_chrisEve_myAllLoveGems",{allLoveGems}),strSize2,CCSizeMake(350,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    self.loveGems:setAnchorPoint(ccp(0.5,0))
    self.loveGems:setPosition(ccp(320,10))
    self.loveGems:setColor(ccc3(255,248,157))
    headBg:addChild(self.loveGems,2)

    local showTop = {"RankScene_rank","alliance_scene_button_info_name","activity_chrisEve_loveGemsStr"}
    local rankPosH = {50,wholeBgSp:getContentSize().width*0.5,wholeBgSp:getContentSize().width*0.85}
    G_addSp(wholeBgSp, ccp(320,headBg:getPositionY()-headBg:getContentSize().height-20), "acChrisEve_new_titlebg1.png", {scaleX=620/540,childNum=1,anchorCcp=ccp(0.5,0.5),tag=74751})
    -- local rankPosH = {95,248,435}
    for i=1,3 do
        
        local rankLabel=GetTTFLabel(getlocal(showTop[i]),strSize2)
        rankLabel:setPosition(rankPosH[i],headBg:getPositionY()-headBg:getContentSize().height-20)
        -- rankLabel:setAnchorPoint(ccp(0,1))
        wholeBgSp:addChild(rankLabel,2)
        -- rankLabel:setColor(G_ColorGreen)
    end

    local function touch33(tag,object)
        self:openInfo()
    end
    local menuItemDesc=GetButtonItem("BtnInfor.png","BtnInfor_Down.png","BtnInfor_Down.png",touch33,1,nil,0)
    menuItemDesc:setAnchorPoint(ccp(1,1))
    menuItemDesc:setScale(0.9)
    local menuDesc=CCMenu:createWithItem(menuItemDesc)
    menuDesc:setTouchPriority(-(self.layerNum-1)*20-5)
    menuDesc:setPosition(ccp(headBg:getContentSize().width-5,headBg:getContentSize().height-87))
    headBg:addChild(menuDesc,1)

    --bellPic
    -- local bellPic = CCSprite:createWithSpriteFrameName("bellPic.png")
    -- bellPic:setAnchorPoint(ccp(1,0.5))
    -- bellPic:setPosition(ccp(self.bgLayer:getContentSize().width+10,self.bgLayer:getContentSize().height-headBg:getContentSize().height*2-25))
    -- self.bgLayer:addChild(bellPic,99999)

    local function rewardHandler( )
        local rank =nil
        local rankList = acChrisEveVoApi:getRankList()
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
                if sData.data and sData.data.shengdanqianxi.r then
                    acChrisEveVoApi:setRewardHas(sData.data.shengdanqianxi.r)
                    self.rewardBtn:setEnabled(false)
                end
            elseif sData.ret == -1975 then
                self:socketRefresh( )
            end
        end

        socketHelper:chrisEveSend(getRankCallBack,"rankreward",nil,nil,nil,rank)--rank 排名
    end 

    self.rewardBtn = GetButtonItem("newUI_btn4.png","newUI_btn4.png","newUI_btn4.png",rewardHandler,nil,getlocal("newGiftsReward"),25,11)
    self.rewardBtn:setAnchorPoint(ccp(0.5,0))
    local rewardMenu=CCMenu:createWithItem(self.rewardBtn)
    rewardMenu:setPosition(ccp(self.bgWidth*0.5,15))
    rewardMenu:setTouchPriority(-(self.layerNum-1)*20-5)
    wholeBgSp:addChild(rewardMenu,3)
    self.rewardBtn:setEnabled(false)

    local hasMe = false
    local acVo = acChrisEveVoApi:getAcVo()
    local rankList = acChrisEveVoApi:getRankList()
    local listNum = SizeOfTable(rankList)
    local myUid = playerVoApi:getUid()
    for i=1,listNum do
        if tonumber(rankList[i][1])==tonumber(myUid) then
            print("here?33333",i)
            if base.serverTime > acVo.acEt -86400 then
                self.rewardBtn:setEnabled(true)
            end
            hasMe =i
        end
    end
    if acChrisEveVoApi:getRewardHas() ==1 then
        self.rewardBtn:setEnabled(false)
    end

    
    local selfY = 40
    G_addSp(wholeBgSp, ccp(0,selfY-55), "acChrisEve_new_dbg2.png", {childNum=1,anchorCcp=ccp(0,0)})
    G_addSp(wholeBgSp, ccp(7,selfY-55), "acChrisEve_new_dbg1.png", {childNum=2,anchorCcp=ccp(0,0)})
    rewardMenu:setPosition(ccp(self.bgWidth-100,selfY-30))
    local posW = {43,640*0.5-100,640*0.85-150}
    local myRank =nil
    if hasMe ==false then
        myRank = GetTTFLabel("10+",25)
    else
        myRank =GetTTFLabel(hasMe,25)
    end
    myRank:setAnchorPoint(ccp(0.5,0.5))
    myRank:setPosition(ccp(posW[1],selfY))
    wholeBgSp:addChild(myRank,3)

    local myName =GetTTFLabelWrap(self.name,strSize2,CCSizeMake(300,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    myName:setAnchorPoint(ccp(0.5,0.5))
    myName:setPosition(ccp(posW[2],selfY))
    wholeBgSp:addChild(myName,3)

    local currLoveGems =GetTTFLabelWrap(allLoveGems,strSize2,CCSizeMake(350,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    currLoveGems:setAnchorPoint(ccp(0.5,0.5))
    currLoveGems:setPosition(ccp(posW[3],selfY))
    wholeBgSp:addChild(currLoveGems,3)


    local function touch( )
    end     
    local downBgSp=LuaCCScale9Sprite:createWithSpriteFrameName("panelItemBg.png",CCRect(20, 20, 10, 10),touch)--拉霸动画背景
    downBgSp:setContentSize(CCSizeMake(self.bgWidth-6,self.bgHeight*0.65-self.needIphone5Height_1))
    downBgSp:setAnchorPoint(ccp(0.5,0))--
    downBgSp:setPosition(ccp(self.bgWidth*0.5+2,self.rewardBtn:getContentSize().height+25))
    wholeBgSp:addChild(downBgSp)
    downBgSp:setOpacity(0)

    self:initTableView()

    return self.bgLayer
end

function acChrisEveTab3:eventHandler( handler,fn,idx,cel )
    local cellBgWidth = self.bgWidth-4 
    local cellBgHeight = self.bgHeight*0.65-self.needIphone5Height_1
    local strSize2 = 22
    local cellHeight = 111
   if fn=="numberOfCellsInTableView" then
        return 1
   elseif fn=="tableCellSizeForIndex" then
        local rankList = acChrisEveVoApi:getRankList()
        local listNum = SizeOfTable(rankList) + 0
        -- return CCSizeMake(cellBgWidth, cellHeight * listNum + 20)
        return CCSizeMake(cellBgWidth, math.max(cellHeight * 11 + 20, cellHeight * listNum + 20))
   elseif fn=="tableCellAtIndex" then
        local cell=CCTableViewCell:new()

        local function touch( )
        end        
        local cellBgSp=LuaCCScale9Sprite:createWithSpriteFrameName("panelItemBg.png",CCRect(20, 20, 10, 10),touch)--拉霸动画背景
        cellBgSp:setContentSize(CCSizeMake(cellBgWidth-2,cellBgHeight))
        cellBgSp:setOpacity(0)
        cellBgSp:setAnchorPoint(ccp(0,0))
        cellBgSp:setPosition(ccp(0,0))
        cell:addChild(cellBgSp,3)

        local posW = {43+10,cellBgWidth*0.5-15+20,cellBgWidth*0.85-0}
        local allLoveGems =acChrisEveVoApi:getLoveGems()--activity_chrisEve_myAllLoveGems

        local rankList = acChrisEveVoApi:getRankList()
        local listNum = SizeOfTable(rankList)
        local totalHeight = math.max(cellHeight * 11 + 20, cellHeight * listNum + 20) - 60
        local myUid = playerVoApi:getUid()
        local hasMe = false
        for i=1,listNum do
            local name = rankList[i][2]
            local ranksp = nil
            local loveGems = rankList[i][3]
            local posH = totalHeight - 10 - (60/2) - (i - 1) * cellHeight + 43
            local cellBgPic
            if i <4 then
                ranksp =GetTTFLabel("",25)
                cellBgPic = "acChrisEve_new_rankCell"..i..".png"
            else
                ranksp =GetTTFLabel(i,25)
                cellBgPic = "acChrisEve_new_rankCell.png"
            end
            G_addSp(cellBgSp, ccp(10,posH-10 - 43), cellBgPic, {childNum=1,anchorCcp=ccp(0,0)})
            if rankList[i][1]==myUid then
                hasMe =i
            end
            ranksp:setAnchorPoint(ccp(0.5,0.5))
            ranksp:setPosition(ccp(posW[1],posH))
            cellBgSp:addChild(ranksp,2)

            local nameStr = GetTTFLabelWrap(name,strSize2,CCSizeMake(300,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
            nameStr:setAnchorPoint(ccp(0.5,0.5))
            nameStr:setPosition(ccp(posW[2],posH))
            cellBgSp:addChild(nameStr,2)
            nameStr:setColor(G_ColorYellowPro)

            local loveGemsStr =GetTTFLabelWrap(loveGems,strSize2,CCSizeMake(100,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
            loveGemsStr:setAnchorPoint(ccp(0.5,0.5))
            loveGemsStr:setPosition(ccp(posW[3],posH))
            cellBgSp:addChild(loveGemsStr,2)

        end

        cell:autorelease()
        return cell
   elseif fn=="ccTouchBegan" then
       self.isMoved=false
       return true
   elseif fn=="ccTouchMoved" then
       self.isMoved=true
   elseif fn=="ccTouchEnded"  then
       
   end
end

function acChrisEveTab3:socketRefresh( )
    local function sendRequestCallBack(fn,data )
        local ret,sData = base:checkServerData(data)
        if ret==true then
            -- print("yes~~socketRefresh receive~~~")
            if sData.data and sData.ranklist then
                acChrisEveVoApi:setRankList(sData.ranklist)
                acChrisEveVoApi:setCurrTime(sData.ts)
                acChrisEveVoApi:setCurrType(false)
                local recordPoint = self.tv:getRecordPoint()
                self.tv:reloadData()
                self.tv:recoverToRecordPoint(recordPoint)
            end
        end
    end
    socketHelper:chrisEveSend(sendRequestCallBack,"ranklist")
end
function acChrisEveTab3:tick( )
    if acChrisEveVoApi:isRefreshAllServerData( )  ==true then
        self:socketRefresh()
    end
    local acVo = acChrisEveVoApi:getAcVo()
    if base.serverTime > acVo.acEt -86400 then
        local rankList = acChrisEveVoApi:getRankList()
        local listNum = SizeOfTable(rankList)
        local myUid = playerVoApi:getUid()
        if acChrisEveVoApi:getRewardHas() ==0 then
            for i=1,listNum do
                if rankList[i][1]==myUid then
                    self.rewardBtn:setEnabled(true)
                end
            end
        end
    end

    local allLoveGems =acChrisEveVoApi:getLoveGems()
    self.loveGems:setString(getlocal("activity_chrisEve_myAllLoveGems",{allLoveGems}))
end

function acChrisEveTab3:openInfo( )
    local rankReward,rankrewardNums,rankRewardAllIdx = acChrisEveVoApi:getRankReward()
     -- print("in openInfo~~~~~")
    local td=smallDialog:new()
    local tabStr = {}
    for i=1,rankrewardNums do
        table.insert(tabStr,"\n")
        table.insert(tabStr,rankRewardAllIdx[5-i])
    end
    for i=1,3 do
        table.insert(tabStr,"\n")
        if i ==2 then
            table.insert(tabStr,getlocal("activity_chrisEve_d3_tip"..4-i,{acChrisEveVoApi:getRankPoint( )}))
        else
            table.insert(tabStr,getlocal("activity_chrisEve_d3_tip"..4-i))
        end
    end
    table.insert(tabStr,"\n")
    -- tabStr ={"\n",getlocal("activity_chrisEve_d3_tip3"),"\n",getlocal("activity_chrisEve_d3_tip2"),"\n",getlocal("activity_chrisEve_d3_tip1"),"\n"}
    local dialog=td:init("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,true,true,self.layerNum+1,tabStr,28,{nil,nil,nil,nil,nil,nil,nil,nil,nil,nil,nil})
    sceneGame:addChild(dialog,self.layerNum+1)
end

function acChrisEveTab3:initTableView()
    local function callBack(...)
           return self:eventHandler(...)
    end
    local hd= LuaEventHandler:createHandler(callBack)
    self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(self.bgWidth ,self.bgHeight*0.65-self.needIphone5Height_1),nil)
    self.bgLayer:addChild(self.tv,1)
    self.tv:setPosition(ccp(0,120))
    self.tv:setAnchorPoint(ccp(0,0))
    self.tv:setTableViewTouchPriority(-(self.layerNum-1) * 20 - 4)
    self.bgLayer:setTouchPriority(-(self.layerNum-1) * 20 - 1)
    self.tv:setMaxDisToBottomOrTop(120)
end
