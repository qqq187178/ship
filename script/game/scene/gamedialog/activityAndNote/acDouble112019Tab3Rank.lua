-- 双11排行榜页签
acDouble112019Tab3Rank ={}
function acDouble112019Tab3Rank:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    self.bgLayer=nil
    self.layerNum=nil
    self.normalHeight = 50
    self.rankList = {}--当前展示的分享礼包集合
    self.selfRank = -1

    return nc;

end
function acDouble112019Tab3Rank:init(layerNum, selfrank, ranklist)
    self.bgLayer=CCLayer:create()
    self.layerNum = layerNum

    self:initView()

    return self.bgLayer
end

function acDouble112019Tab3Rank:refreshData(selfrank, ranklist)
    if selfrank then -- 自己的排名
        self.selfRank = selfrank
    end
    if ranklist then -- 排行数据
        self.rankList = ranklist
    end
end

function acDouble112019Tab3Rank:initView()
    local infoBkg = G_addSp_noPlist(self.bgLayer, "public/acDouble112022/acDouble112022_tab3Banner.jpg", ccp(G_SW/2,G_SH-80), {anchorCcp=ccp(0.5,1), childNum=0})

    local descBg = G_addScale9Sp(infoBkg, ccp(G_getW(infoBkg)-10, G_getH(infoBkg)-110), "ac_double112022_rankStrBg.png", CCRect(30,7,1,1), CCSizeMake(395, 100), {anchorCcp=ccp(1, 1), chilNum=1})
    local str11="activity_double112022_bannerDesc"
    local desTv, desLabel = G_LabelTableView(CCSizeMake(G_getW(descBg)-20, G_getH(descBg)-20),getlocal(str11),G_getLS(20, 18),kCCTextAlignmentLeft)
    desTv:setAnchorPoint(ccp(0,0))
    desTv:setPosition(ccp(10,10))
    desTv:setTableViewTouchPriority(-(self.layerNum-1)*20-4)
    desTv:setMaxDisToBottomOrTop(120)
    descBg:addChild(desTv)

    local acVo = acDouble112019VoApi:getAcVo()
    local timeStr=activityVoApi:getActivityTimeStr(acVo.acEt-86400+60,acVo.acEt)
    local messageLabel=GetTTFLabel(getlocal("activity_timeLabel").." "..timeStr,G_getLS(20, 18))
    messageLabel:setAnchorPoint(ccp(0.5,0.5))
    messageLabel:setPosition(ccp(G_getW(infoBkg)*0.5, G_getH(infoBkg)-90))
    messageLabel:setColor(ccc3(0, 0, 0))
    infoBkg:addChild(messageLabel)

    local function infoFun()
        local infoSize=25
        if G_isLongLanguage() then
            infoSize=20
        end
        local td=smallDialog:new()
        local tabStr ={"\n",getlocal("ac_double112021_tab3Rank_info3"),"\n",getlocal("ac_double112021_tab3Rank_info2"),"\n",getlocal("ac_double112021_tab3Rank_info1"),"\n"}
        local dialog=td:init("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,true,true,self.layerNum+1,tabStr,infoSize,nil)
        sceneGame:addChild(dialog,self.layerNum+1)
    end
    local menuItemDesc=GetButtonItem("BtnInfor.png","BtnInfor_Down.png","BtnInfor_Down.png",infoFun,1,nil,0)
    menuItemDesc:setAnchorPoint(ccp(1, 0.5))
    menuItemDesc:setScale(1)
    local menuDesc=CCMenu:createWithItem(menuItemDesc)
    menuDesc:setTouchPriority(-(self.layerNum-1)*20-2)
    menuDesc:setPosition(ccp(infoBkg:getContentSize().width-20,messageLabel:getPositionY()))
    infoBkg:addChild(menuDesc)

    local function callBack(...)
         return self:eventHandler(...)
    end
    local hd= LuaEventHandler:createHandler(callBack)
    self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(G_VisibleSizeWidth,G_VisibleSize.height-80-G_getH(infoBkg)-45-110-50),nil)-- -200
    self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-3)
    self.tv:setPosition(ccp(0,110))--40
    self.bgLayer:addChild(self.tv)
    self.tv:setMaxDisToBottomOrTop(120)--120

    local mx = 0
    local my = G_VisibleSize.height-378
    local lb_rank=GetTTFLabel(getlocal("rank"),20)
    lb_rank:setAnchorPoint(ccp(0.5, 0.5))
    lb_rank:setPosition(ccp(75+mx, my))
    lb_rank:setColor(G_subTitleColor)
    self.bgLayer:addChild(lb_rank, 2)

    local lb_name=GetTTFLabel(getlocal("playerName"),20)
    lb_name:setAnchorPoint(ccp(0.5, 0.5))
    lb_name:setPosition(ccp(320+mx, my))
    lb_name:setColor(G_subTitleColor)
    self.bgLayer:addChild(lb_name, 2)

    local lb_costGem=GetTTFLabel(getlocal("ac_double112019_costGem"),20)
    lb_costGem:setAnchorPoint(ccp(0.5, 0.5))
    lb_costGem:setPosition(ccp(560+mx, my))
    lb_costGem:setColor(G_subTitleColor)
    self.bgLayer:addChild(lb_costGem, 2)

    -- 隐藏姓名的选择框
    local lbWidth = 100
    local frameX = 253
    local lbY = G_getH(infoBkg) - 240

    local selectBg = G_addSp(infoBkg, ccp(frameX, lbY), "ac_double112022_selectBg.png", {anchorCcp=ccp(0.5, 0.5), childNum=1})
    self.selectSp = G_addSp(infoBkg, ccp(frameX, lbY), "ac_double112022_selected.png", {anchorCcp=ccp(0.5, 0.5), childNum=2})
    self.selectSp:setVisible(false)

    local descLb = G_addLb(infoBkg, ccp(frameX + G_getW(selectBg)/2 + 5, lbY), getlocal("ac_double112019_hideNameStr"), G_getLS(20, 18), {anchorCcp=ccp(0,0.5), childNum=1})

    local function selectHandler()
        local flag = acDouble112019VoApi:getHideFlag()
        local hide
        if flag == 1 then -- 当前是隐藏的
            hide = 0
        else -- 隐藏
            hide = 1
        end

        local function refreshFlag(fn,data)
            local ret,sData=base:checkServerData(data)
            if ret ==true then
                acDouble112019VoApi:updateData(sData.data.double112019) 
                self:updateSelect()
            end
        end
        socketHelper:double112019HideOrShow(hide, refreshFlag)
    end
    local selectTouchSp = G_addScale9Sp(infoBkg, ccp(frameX, lbY), "BlackAlphaBg.png", CCRect(10, 10, 1, 1), CCSizeMake(50, 50), {anchorCcp=ccp(0.5, 0.5), opacity=0, callFun=selectHandler, layerNum=self.layerNum, touchNum=5, childNum=2} )

    local function rewardHandler( )
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)

        if self.selfRank and self.selfRank == -1 then -- 没上榜
            G_showTipsDialog(getlocal("ac_pjlx_zwsb"))
            do return end
        end

        -- 没到领奖时间
        local rSt = acDouble112019VoApi:rewardSt()
        if rSt and base.serverTime < rSt then
            G_showTipsDialog(getlocal("ac_nsx_lb22"))
            do return end
        end

        local function getRankCallBack( fn,data )
            local ret,sData=base:checkServerData(data)
            if ret ==true then
                acDouble112019VoApi:updateData(sData.data.double112019) 
                FormatItem2(sData.data.reward,true,true)
                self:updateUI()
            end
        end
        socketHelper:double112019getRankR(getRankCallBack)
    end 

    local btnStr = getlocal("newGiftsReward")
    if acVo and acVo.rankr and acVo.rankr == 1 then
        btnStr="activity_hadReward"    
    end

    self.rewardBtn = GetButtonItem("BtnRecharge.png","BtnRecharge_Down.png","BtnRecharge_Down.png",rewardHandler,nil,btnStr,25,11)
    self.rewardBtn:setAnchorPoint(ccp(0.5,0))
    local rewardMenu=CCMenu:createWithItem(self.rewardBtn)
    rewardMenu:setPosition(ccp(G_VisibleSizeWidth*0.5,35))
    rewardMenu:setTouchPriority(-(self.layerNum-1)*20-5)
    self.bgLayer:addChild(rewardMenu,2)
    self.rewardBtn:setEnabled(false)

    local titleBg = G_addScale9Sp(self.bgLayer, ccp(0, lb_costGem:getPositionY()), "newUI_bkg6.png", CCRect(10, 10, 1, 1), CCSizeMake(G_SW, 50), {anchorCcp=ccp(0,0.5), childNum=1} )
    -- 排行榜按钮
    local function rankRHandler()
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        
        require "luascript/script/game/scene/gamedialog/activityAndNote/acWsjkhRewardSD"
        local td = acWsjkhRewardSD:new()
        local titleStr = getlocal("ac_sykt_jlyl")
        local rInfo = self:getRInfo()
        local params = {layerNum = self.layerNum+1, titleStr = titleStr, width = 540, height = 595, dataTb={rInfo=rInfo}, noTouch=true}
        td:init(params)

    end
    local rankRBtn = G_addBtn(infoBkg, self.layerNum, ccp(G_getW(infoBkg)-10, G_getH(infoBkg)-238), "", "adj_icon_rank.png", "adj_icon_rank.png", rankRHandler, {anchorCcp=ccp(1,0.5)})

    self:updateUI()
end

function acDouble112019Tab3Rank:getRInfo()
    local rInfoTb = {}
    local vo=acDouble112019VoApi:getAcVo()
    if vo then
        local rankRCfg = vo.acCfg.rankRewardList
        for k,v in pairs(rankRCfg) do
            local rank1
            local rank2
            local needgemNum = vo.acCfg.rankNeedList[k].gemNeed
            if v.num[1] and v.num[2]  then
                rank1 = v.num[1]
                rank2 = v.num[2]
            end
            local award = FormatItem(v.r, nil, true)
            local str = ""
            if rank1 == rank2 then
                str = getlocal("ac_double112019_rankStr1",{rank1, needgemNum})
            else
                str = getlocal("ac_double112019_rankStr2",{rank1,rank2, needgemNum})
            end
    
            table.insert(rInfoTb, {title=str, rd=award})
        end
    end
    return rInfoTb
end

function acDouble112019Tab3Rank:updateSelect()
    if self.selectSp and tolua.cast(self.selectSp, "LuaCCSprite") then
        local flag = acDouble112019VoApi:getHideFlag()
        if flag == 1 then -- 隐藏了
            self.selectSp:setVisible(true)
        else
            self.selectSp:setVisible(false)
        end
    end
end

function acDouble112019Tab3Rank:eventHandler( handler,fn,idx,cel)
    if fn=="numberOfCellsInTableView" then
        if self.rankList then
            return SizeOfTable(self.rankList)
        end
        return 0
    elseif fn=="tableCellSizeForIndex" then
        local tmpSize
        tmpSize=CCSizeMake(G_VisibleSizeWidth,self.normalHeight)
        return tmpSize
    elseif fn=="tableCellAtIndex" then
        local cell=CCTableViewCell:new()
        cell:autorelease()

        local bkgW=self.bgLayer:getContentSize().width
        local smallBkg=G_addScale9Sp(cell, ccp(G_SW/2, self.normalHeight), "newUI_bkg6.png", CCRect(10, 10, 1, 1), CCSizeMake(G_SW, self.normalHeight), {anchorCcp=ccp(0.5, 1), childNum=1, opacity=180})

        if idx%2 ~= 0 then
            smallBkg:setOpacity(0)
        else
            smallBkg:setOpacity(255)
        end

        local fsize=20
        local info=self.rankList[idx+1]
        local my=self.normalHeight*0.5
        if G_isLongLanguage() then
            fsize=14
        end
        local mx = 0

        local lb_rank=GetTTFLabel(idx+1,fsize)
        lb_rank:setAnchorPoint(ccp(0.5, 0.5))
        lb_rank:setPosition(ccp(75+mx, my))
        smallBkg:addChild(lb_rank)

        local nameStr
        local costNumStr = "--"
        if next(info) then
            nameStr = getlocal("ac_double112019_hideNameInstead")
            if info[7] == false then
                nameStr = G_getShowNameForGm(info[1],info[2])
            end
    
            costNumStr = info[6]

        else
            nameStr = getlocal("kingBattle_scheduleWait")
        end

        -- 玩家名字
        local lb_name=GetTTFLabel(nameStr,fsize)
        lb_name:setAnchorPoint(ccp(0.5, 0.5))
        lb_name:setPosition(ccp(320+mx, my))
        smallBkg:addChild(lb_name)

        -- 消费钻石数量
        local lb_costGem=GetTTFLabel(costNumStr,fsize)
        lb_costGem:setAnchorPoint(ccp(0.5, 0.5))
        lb_costGem:setPosition(ccp(560+mx, my))
        smallBkg:addChild(lb_costGem)

        return cell
    elseif fn=="ccTouchBegan" then
        self.isMoved=false
    elseif fn=="ccTouchMoved" then
        self.isMoved=true
    elseif fn=="ccTouchEnded"  then
    end
end

-- 自己的排行
function acDouble112019Tab3Rank:refreshSelfRank()
    if self.selfBg and tolua.cast(self.selfBg, "LuaCCScale9Sprite") then
        self.selfBg:removeFromParentAndCleanup(true)
        self.selfBg = nil
    end

    local selfBg = G_addScale9Sp(self.bgLayer, ccp(G_SW/2, G_SH-423), "BlackAlphaBg.png", CCRect(9, 9, 2, 2), CCSizeMake(G_SW, 50), {anchorCcp=ccp(0.5, 0.5), opacity=0, childNum=1})
    self.selfBg = selfBg

    G_addSp(selfBg, getCenterPoint(selfBg), "ac_double112022_selfRankBg.png", {anchorCcp=ccp(0.5, 0.5), childNum=1})

    local mx = 0
    local my=G_getH(selfBg)*0.5
    local vo=acDouble112019VoApi:getAcVo()

    -- 自己的排名
    local rankStr = getlocal("dimensionalWar_out_of_rank")
    if self.selfRank then
        if self.selfRank == -1 then -- 未上榜
            rankStr = getlocal("dimensionalWar_out_of_rank")
        else
            rankStr = self.selfRank
        end
    end
    local selfRankLb = G_addLb(selfBg, ccp(75+mx, my), rankStr, G_getLS(20, 18), {anchorCcp=ccp(0.5,0.5), childNum=2})

    -- 自己的名字
    local selfNameLb = G_addLb(selfBg, ccp(320+mx, my), playerVoApi:getPlayerName(), G_getLS(20, 18), {anchorCcp=ccp(0.5,0.5), childNum=2})

    -- 自己的消费值
    local costValue = 0
    if vo and vo.gems then
        costValue = vo.gems
    end
    local selfCostLb = G_addLb(selfBg, ccp(560+mx, my), costValue, G_getLS(20, 18), {anchorCcp=ccp(0.5,0.5), childNum=2})

end

function acDouble112019Tab3Rank:tick()
end

function acDouble112019Tab3Rank:updateUI()

    if self.tv and tolua.cast(self.tv, "LuaCCTableView") then
        self.tv:reloadData()
    end

    if self.rewardBtn then
        local isInRank = (self.selfRank ~= -1) -- 是否上榜
        local vo=acDouble112019VoApi:getAcVo()
        local hasGetRankR = false -- 领取过奖励没
        if vo and vo.rankr and vo.rankr == 1 then
            hasGetRankR = true
        end

        if isInRank == true and hasGetRankR == false then
            self.rewardBtn:setEnabled(true)
        else
            self.rewardBtn:setEnabled(false)
        end

        local bstr="newGiftsReward"
        if hasGetRankR == true then -- 已领奖
            bstr="activity_hadReward"            
        end
        local tabBtnLabel=tolua.cast(self.rewardBtn:getChildByTag(11),"CCLabelTTF")
        tabBtnLabel:setString(getlocal(bstr))

    end
    self:refreshSelfRank()
    self:updateSelect()
end

function acDouble112019Tab3Rank:dispose( )
    G_rj("public/acDouble112022/acDouble112022_tab3Banner.jpg")

    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer=nil
    end
end
