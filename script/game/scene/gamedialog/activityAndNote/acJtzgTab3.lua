acJtzgTab3 ={}
function acJtzgTab3:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    return nc;
end

function acJtzgTab3:init(layerNum,parent)
    self.bgLayer=CCLayer:create()
    self.layerNum=layerNum
    self.parent=parent

    self.tickNum=0
    self:initTableView()
    return self.bgLayer
end

function acJtzgTab3:initTableView()
    self:initTitle()
end

function acJtzgTab3:getCellSp(parent, rankNum, scoreNum, playerName, touchNum)
    touchNum = touchNum or 2
    local bkgSpStr = "ac_jtzg_title_bkg_rank4.png"
    if rankNum==1 or rankNum==2 or rankNum==3 then
        bkgSpStr = "ac_jtzg_title_bkg_rank"..rankNum..".png"
    end
    local rankBkgSp = G_addSp(parent, ccp(14, 10), bkgSpStr, {noTouch=true, anchorCcp=ccp(0, 0), childNum=5})
    local mh = G_getH(rankBkgSp)-33
    if rankNum>3 then
        G_addLb(rankBkgSp, ccp(35, mh), rankNum, 30, {anchorCcp=ccp(0,0.5), isBold=true})
    end
    G_addLb(rankBkgSp, ccp(150, mh), playerName, G_getLS(20, 18), {anchorCcp=ccp(0.5,0.5), fColor=G_ColorBlue})
    G_addLb(rankBkgSp, ccp(600, mh), getlocal("ac_jtzg_lab11",{scoreNum}), G_getLS(20,18), {anchorCcp=ccp(1,0.5)})
    
    local rdLb=GetTTFLabel(getlocal("ac_jtzg_lab6"),20)
    rdLb:setAnchorPoint(ccp(0.5, 0.5))
    rdLb:setPosition(ccp(150, 85))
    rankBkgSp:addChild(rdLb)

    local function checkTvScroll()
        if self.tv and self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then
            return true
        else
            return false
        end
    end
    local iconW=50
    local rd=self:getRankRd(rankNum)
    for k2,v2 in pairs(FormatItem(rd,true,true)) do
      local icon,iconScale
      icon,iconScale=G_getItemIcon(v2,iconW,true,self.layerNum,checkTvScroll)
      icon:setTouchPriority(-(self.layerNum-1)*20-touchNum)
      icon:setAnchorPoint(ccp(0,0))
      icon:setPosition(50+(k2-1)*(iconW+10),15)
      rankBkgSp:addChild(icon)
      local numLb=GetTTFLabel("x"..FormatNumber(v2.num),20)
      numLb:setAnchorPoint(ccp(1,0))
      numLb:setScale(1/iconScale*0.5)
      numLb:setPosition(icon:getContentSize().width-5,5)
      icon:addChild(numLb)
    end

    local rdLb2=GetTTFLabel(getlocal("ac_jtzg_lab7"),20)
    rdLb2:setAnchorPoint(ccp(0.5, 0.5))
    rdLb2:setPosition(ccp(450, 85))
    rankBkgSp:addChild(rdLb2)

    local rd=self:getRankRd2(rankNum)
    for k2,v2 in pairs(FormatItem(rd,true,true)) do
      local icon,iconScale
      icon,iconScale=G_getItemIcon(v2,iconW,true,self.layerNum,checkTvScroll)
      icon:setTouchPriority(-(self.layerNum-1)*20-touchNum)
      icon:setAnchorPoint(ccp(0,0))
      icon:setPosition(380+(k2-1)*(iconW+10),15)
      rankBkgSp:addChild(icon)
      local numLb=GetTTFLabel("x"..FormatNumber(v2.num),20)
      numLb:setAnchorPoint(ccp(1,0))
      numLb:setScale(1/iconScale*0.5)
      numLb:setPosition(icon:getContentSize().width-5,5)
      icon:addChild(numLb)
    end
    return rankBkgSp
end

function acJtzgTab3:initMyRank()
    if G_isNull(self.myRankBg) == false then
        self.myRankBg:removeFromParentAndCleanup(true)
        self.myRankBg = nil
    end

    local vo = acJtzgVoApi:getAcVo()
    local myRank = vo.currank
    local myScore = vo.score
    
    if myRank > 0 then
        self.myRankBg = G_addScale9Sp(self.bgLayer, ccp(G_SW*0.5, 10), "seaDrillWar_myRank.png", CCRect(320, 10, 1, 1), CCSizeMake(626, 240), {anchorCcp=ccp(0.5,0), childNum=1, touchNum=4, layerNum=self.layerNum, callFun=function()end})
        local cellSp = self:getCellSp(self.myRankBg, myRank, myScore, playerVoApi:getPlayerAname(), 5)
        cellSp:setPosition(8, 60)
        local tiplb = G_addWrapLb(self.myRankBg, ccp(20,30), getlocal("ac_jtzg_lab5",{vo.rLimit}), 20, 400, {anchorCcp=ccp(0,0.5), childNum=1, lbType="left", lbTypeV="center", fColor=G_ColorRed})

        local function onClick(tag,object)
            local function realSwitchSubTab(fn,data)
                local ret,sData=base:checkServerData(data)
                if ret==true and sData.data and sData.data.jtzg then
                    if vo.rt2>0 and tonumber(allianceVoApi:getSelfAlliance().role)==2 then
                        smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("ac_jtzg_lab9"),30)
                    end
                    acJtzgVoApi:updata(sData.data.jtzg)
                    local rdTb=sData.data.jtzg.reward
                    FormatItem2(rdTb,true,true)
                    self:updateUI()
                end
            end
            socketHelper:jtzg_rankingReward(vo.currank,realSwitchSubTab)
        end

        local buyItem=GetButtonItem("newUI_btn6.png","newUI_btn6.png","newUI_btn6.png",onClick,1,getlocal("ac_anniversary2_btn_get"),25)
        buyItem:setAnchorPoint(ccp(1,0.5))
        local buyBtn = CCMenu:createWithItem(buyItem)
        buyBtn:setPosition(G_SW-30, 30)
        buyBtn:setTouchPriority(-(self.layerNum-1)*20-7)
        self.myRankBg:addChild(buyBtn)

        local tipStr = ""
        if playerVoApi:getPlayerAid()==0 then
            tipStr="ac_allianceshare_lab5"
        elseif acJtzgVoApi:isOver()==false then
            tipStr="ac_Hfdz_task_tab2_lb7"
        elseif vo.score<vo.rLimit then
            tipStr="dimensionalWar_out_of_rank"
        elseif vo.rt1>=vo.rGetLimit and vo.rt2==1 then
            tipStr="ac_jtzg_lab13"
        elseif vo.r==1 then
            tipStr="ac_anniversary2_btn_got"
        end
        buyItem:setEnabled(tipStr=="")
        tiplb:setString(getlocal(tipStr))
        print("不能领取原因：".. getlocal(tipStr))
    else
        self.myRankBg = G_addSp(self.bgLayer, ccp(G_SW/2, 10), "seaDrillWar_myRank.png", {noTouch=true, anchorCcp=ccp(0.5, 0), childNum=5})
        local bgWidth,bgHeight = G_getW(self.myRankBg), G_getH(self.myRankBg)
        local powerLb = G_addWrapLb(self.myRankBg, ccp(15, bgHeight*3/4-5), getlocal("ac_jtzg_lab11",{myScore}), G_getLS(20,16), 300, {anchorCcp=ccp(0,0.5), childNum=1, lbType="left", lbTypeV="center"})
        local rankStr = getlocal("blueCave_rankDesc2",{myRank > 0 and myRank or getlocal("ac_qcbs_wsb")})
        local ranklLb = G_addWrapLb(self.myRankBg, ccp(G_getPx(powerLb), bgHeight/4+5), rankStr, G_getLS(20,16), 300, {anchorCcp=ccp(0,0.5), childNum=1, lbType="left", lbTypeV="center"})

        local rewardFunc = function()
            -- -- 奖励数据
            -- local vo = acJtzgVoApi:getAcVo()
            -- local rTb = {}
            -- for k, v in pairs(vo.section) do
            --     local temData = {rank=v, r=vo.rank[k]}
            --     table.insert(rTb, temData)
            -- end
            -- vo.acCfg={}
            -- vo.acCfg.rankList = rTb

            -- require "luascript/script/game/scene/gamedialog/activityAndNote/acFtyxRankRewardDialog"
            -- local td = acFtyxRankRewardDialog:new()
            -- local initData = {
            --     layerNum = self.layerNum+1,
            --     titleStr = getlocal("ac_jjhd_award"),
            --     noTouch = true,
            --     type = "jtzg",
            --     rankList = rTb,
            -- }
            -- td:init(initData)
            
            local sd=smallDialog:new()
            local rewardTip = self:getRankRewardStr()
            local tabStr={"\n",rewardTip,"\n",getlocal("award")}
            local dialogLayer=sd:init("TankInforPanel.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,true,true,self.layerNum+1,tabStr,G_getLS(20,16))
            sceneGame:addChild(dialogLayer,self.layerNum+1)
            dialogLayer:setPosition(ccp(0,0))
        end
        G_addBtn(self.myRankBg,self.layerNum,ccp(560,55),"","seaDrillWar_reward1.png","seaDrillWar_reward1.png",rewardFunc,{anchorCcp=ccp(0.5,0.5)})
    end
end

function acJtzgTab3:initTitle()
    local vo = acJtzgVoApi:getAcVo()

    local bannerBkg = G_addSp(self.bgLayer, ccp(G_SW/2,G_SH-80), "ac_jtzg_banner_tab3.png", {anchorCcp=ccp(0.5,1),childNum=0})
    local bw = G_getW(bannerBkg)
    local bh = G_getH(bannerBkg)

    local timeLb1,timeLb2 =G_addAcTime(self.bgLayer, vo.acEt-24*3600, vo.acEt, ccp(G_SW/2, G_SH - 160), {anchorCcp=ccp(0.5,1), type=1, fsize=22})
    timeLb1:setString(getlocal("ac_jtzg_lab4"))
    timeLb1:setColor(G_ColorBlue)
    timeLb2:setColor(G_attributeColor)

    local paramTb = {{vo.rLimit},{},{}}
    G_addInfoBtn(self.bgLayer, self.layerNum+1, ccp(G_SW - 35, G_SH-190), 3, "ac_jtzg_tab3_info",{touchNum=9, scale=1, paramTb=paramTb})

    self:initMyRank()
    
    self:initTv()

    self:updateUI()
end

function acJtzgTab3:initTv()
    if G_isNull(self.tvBg) == false then
        self.tvBg:removeFromParentAndCleanup(true)
        self.tvBg = nil
    end
    self.tvBg = CCNode:create()
    self.bgLayer:addChild(self.tvBg)

    local vo = acJtzgVoApi:getAcVo()
    local myRank = vo.currank
    local addH = myRank>0 and 240 or 110
    self.cellLen=SizeOfTable(vo.rankingList or {})
    local function callBack(...)
      return self:eventHandler(...)
    end
    local hd= LuaEventHandler:createHandler(callBack)
    self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(G_VisibleSizeWidth,G_SH-400-addH),nil)
    self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-3)
    self.tv:setAnchorPoint(ccp(0,0))
    self.tv:setPosition(ccp(0,addH))
    self.tv:setMaxDisToBottomOrTop(120)
    self.tvBg:addChild(self.tv,2)
end

function acJtzgTab3:eventHandler(handler,fn,idx,cel)
  if fn=="numberOfCellsInTableView" then
    return self.cellLen
  elseif fn=="tableCellSizeForIndex" then
    local tmpSize = CCSizeMake(G_VisibleSizeWidth,182)
    return  tmpSize
  elseif fn=="tableCellAtIndex" then
    local cell=CCTableViewCell:new()
    cell:autorelease()

    local vo=acJtzgVoApi:getAcVo()
    local cfg=vo.rankingList[idx+1]
    self:getCellSp(cell, idx+1, cfg[3], cfg[1].."-"..cfg[4])
    
    return cell
  elseif fn=="ccTouchBegan" then
    self.isMoved=false
    return true
  elseif fn=="ccTouchMoved" then
    self.isMoved=true
  elseif fn=="ccTouchEnded"  then
  end
end

function acJtzgTab3:getRankRewardStr()
    local vo=acJtzgVoApi:getAcVo()
    local rewardStr = ""
    for k,v in pairs(vo.section) do
        local str
        local awardStr=""
        local rank1
        local rank2
        if v[1] and v[2]  then
            rank1 = v[1]
            rank2 = v[2]
        end
        local award = FormatItem(vo.rank[k])
        for k1,v1 in pairs(award) do
            local nameStr=v1.name
            if k1==SizeOfTable(award) then
                awardStr = awardStr..nameStr .. " x" .. v1.num
            else
                awardStr = awardStr..nameStr .. " x" .. v1.num .. ","
            end
        end
        awardStr=awardStr.."\n"..getlocal("ac_jtzg_lab12")
        local award2 = FormatItem(vo.trank[k])
        for k2,v2 in pairs(award2) do
            local nameStr=v2.name
            if k2==SizeOfTable(award2) then
                awardStr = awardStr..nameStr .. " x" .. v2.num
            else
                awardStr = awardStr..nameStr .. " x" .. v2.num .. ","
            end
        end
        if rank1 == rank2 then
            str = getlocal("activity_cuikulaxiu_rankToReward",{rank1,awardStr})
        else
            str = getlocal("activity_cuikulaxiu_rankTorankReward",{rank1,rank2,awardStr})
        end
        rewardStr=rewardStr..str.."\n\n"
    end
    return rewardStr
end

function acJtzgTab3:getRankRd(rankNum)
    local vo=acJtzgVoApi:getAcVo()
    for k,v in pairs(vo.section) do
        for i=v[1],v[2] do
            if i==rankNum then
                return vo.rank[k] or {}
            end
        end
    end
    return {}
end

function acJtzgTab3:getRankRd2(rankNum)
    local vo=acJtzgVoApi:getAcVo()
    for k,v in pairs(vo.section) do
        for i=v[1],v[2] do
            if i==rankNum then
                return vo.trank[k] or {}
            end
        end
    end
    return {}
end

function acJtzgTab3:updateUI()
    local vo=acJtzgVoApi:getAcVo()

    self:initTv()

    self:initMyRank()
end

function acJtzgTab3:tick()
    
end

function acJtzgTab3:dispose()
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer=nil
    end
end
