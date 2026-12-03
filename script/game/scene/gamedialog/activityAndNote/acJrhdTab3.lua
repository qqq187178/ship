acJrhdTab3 ={}
function acJrhdTab3:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    return nc;
end

function acJrhdTab3:init(layerNum,parent)
    self.bgLayer=CCLayer:create()
    self.layerNum=layerNum
    self.parent=parent
    G_ap("public/acBbw/acBbwImages2021")

    self:initTableView()
    return self.bgLayer
end

function acJrhdTab3:initTableView()
    self:initTitle()
end

function acJrhdTab3:initTitle()
    local titleW = G_VisibleSizeWidth-40
    local titleH = 150
    local vo = acJrhdVoApi:getAcVo()

    -- 描述
    -- local desLabel = G_LabelTableView(CCSizeMake(titleW-20,60),getlocal("ac_jrhd_tab3_desc"),22,kCCTextAlignmentLeft)
    -- desLabel:setTableViewTouchPriority(-(self.layerNum-1)*20-5)
    -- desLabel:setMaxDisToBottomOrTop(70)
    -- desLabel:setAnchorPoint(ccp(0,0))
    -- desLabel:setPosition(ccp(10, 5))
    -- backSprie:addChild(desLabel,5)

    -- i
    local function touch(tag,object)
        local sd=smallDialog:new()
        local rewardTip = self:getRankRewardStr()
        local tabStr={"\n",getlocal("ac_jrhd_tab3_info5"),"\n",getlocal("ac_jrhd_tab3_info4"),"\n",getlocal("ac_jrhd_tab3_info3"),"\n",getlocal("ac_jrhd_tab3_info2", {vo.acCfg.rNumLimit}),"\n",getlocal("ac_jrhd_tab3_info1",{vo.acCfg.rLimit})}
        local dialogLayer=sd:init("TankInforPanel.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,true,true,self.layerNum+1,tabStr,G_getLS(20,16))
        sceneGame:addChild(dialogLayer,self.layerNum+1)
        dialogLayer:setPosition(ccp(0,0))
    end
    local menuItemDesc=GetButtonItem("new_info_btn.png","new_info_btn_down.png","new_info_btn_down.png",touch,nil,nil,0)
    menuItemDesc:setAnchorPoint(ccp(0.5,0.5))
    local menuDesc=CCMenu:createWithItem(menuItemDesc)
    menuDesc:setTouchPriority(-(self.layerNum-1)*20-5)
    menuDesc:setPosition(ccp(G_SW - 25, G_SH-193))
    self.bgLayer:addChild(menuDesc,1)

    -- 排行榜标题
    local bgW = 613
    self.lbXTb = {45, 290, bgW-60}
    local titleStr = {getlocal("alliance_scene_rank"), getlocal("alliance_list_scene_name"), getlocal("serverwar_point")}
    local titleBkg = G_addScale9Sp(self.bgLayer, ccp(G_SW/2, G_SH-245), "newUI_bkg6.png", CCRect(15, 15, 1, 1), CCSizeMake(bgW, 35), {anchorCcp=ccp(0.5, 0.5), childNum=0})
    for i = 1, 3, 1 do
        G_addLb(titleBkg, ccp(self.lbXTb[i],G_getH(titleBkg)/2), titleStr[i], G_getLS(20,16), {anchorCcp=ccp(0.5,0.5),childNum=1})
    end
    -- 自己的积分以及排名信息
    local selfRankBg = LuaCCScale9Sprite:createWithSpriteFrameName("bagItemBg2.png",CCRect(285, 100, 10, 5),function()end)
    selfRankBg:setContentSize(CCSizeMake(G_SW-10, 110))
    selfRankBg:setAnchorPoint(ccp(0.5, 0))
    selfRankBg:setPosition(G_SW/2, 5)
    self.bgLayer:addChild(selfRankBg, 3)
    G_addSp(selfRankBg, ccp(G_getW(selfRankBg),0), "bagItemBg3.png", {anchorCcp=ccp(1,0), childNum=0})

    local yDiff = 5
    -- 积分值
    local cmSize=G_getLS(25,20)
    local curJFLb=G_addWrapLb(selfRankBg, ccp(22, G_getH(selfRankBg)-15), " ", G_getLS(20,16), G_getW(selfRankBg)-44, {anchorCcp=ccp(0, 1), childNum=5, lbType="left", fColor=G_subTitleColor})
    self.curJFLb=curJFLb
    self.rankLb = G_addWrapLb(selfRankBg, ccp(curJFLb:getPositionX(), curJFLb:getPositionY()-G_getH(curJFLb)-yDiff), " ", G_getLS(20,16), G_getW(curJFLb), {anchorCcp=ccp(0, 1), childNum=5, lbType="left"})

    -- 排行榜奖励状态
    local statLb=GetTTFLabel("",G_getLS(20,18))
    statLb:setAnchorPoint(ccp(0, 1))
    statLb:setColor(G_ColorRed)
    statLb:setPosition(curJFLb:getPositionX(), self.rankLb:getPositionY()-G_getH(self.rankLb)-yDiff)
    selfRankBg:addChild(statLb)
    self.statLb=statLb

    -- 领奖按钮
    local function onClick(tag,object)
        local function realSwitchSubTab(fn,data)
            local ret,sData=base:checkServerData(data)
            if ret==true and sData.data.jrhd and self and self.bgLayer then
                acJrhdVoApi:updata(sData.data.jrhd)
                FormatItem2(sData.data.jrhd.reward,true,true)
                self:updateUI()
            end
        end
        socketHelper:jrhd_rankingReward(vo.currank,realSwitchSubTab)
    end

    local buyItem=GetButtonItem("newUI_btn4.png","newUI_btn4.png","newUI_btn4.png",onClick,1,getlocal("ac_anniversary2_btn_get"),25)
    buyItem:setScale(0.9)
    buyItem:setAnchorPoint(ccp(0.5, 0.5))
    local buyBtn = CCMenu:createWithItem(buyItem)
    buyBtn:setPosition(ccp(G_getW(selfRankBg)-90, G_getH(selfRankBg)/2))
    buyBtn:setTouchPriority(-(self.layerNum-1)*20-6)
    selfRankBg:addChild(buyBtn, 1)
    self.btn1=buyItem

    -- 上榜条件
    G_addWrapLb(selfRankBg, ccp(buyBtn:getPositionX()+G_getW(buyItem)/2*0.9, buyBtn:getPositionY()-G_getH(buyItem)/2*0.9-3), getlocal("ac_jrhd_lb2",{vo.acCfg.rLimit}), G_getLS(20,16), 300, {anchorCcp=ccp(1, 1), childNum=5, lbType="right"})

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

        local section = vo.acCfg.section
        local rCfg = vo.rankList

        local rTb = {}
        for k, v in pairs(section) do
            table.insert(rTb, {range=v, r=rCfg[k].r})
        end
        -- local descStr = getlocal("ac_ylbd_lb_rankNeed1", {acYlbdVoApi:getAcCfg("getARankLimit")})
        local descStr = ""
        require "luascript/script/game/scene/gamedialog/activityAndNote/acJjjgRankRewardSD"
        local td = acJjjgRankRewardSD:new(rTb)
        local titleStr = getlocal("arena_rankReward")
        local params = {layerNum = self.layerNum+1, titleStr = titleStr, width = 550, height = 670, noTouch=true, botDesc=descStr}
        td:init(params)
    end
    local btnPreview = G_addBtn(selfRankBg, self.layerNum, ccp(buyBtn:getPositionX()-G_getW(buyItem)/2*0.9-20, buyBtn:getPositionY()), nil, "adj_icon_rewardPreview.png", "adj_icon_rewardPreview.png", showRFunc, {anchorCcp=ccp(1, 0.5), childNum=5, touchNum=7})

    -- 排行榜
    local tvY = 125
    local tvH = G_SH-tvY-265
    self.cellLen=SizeOfTable(vo.rankingList or {})
    local function callBack(...)
      return self:eventHandler(...)
    end
    local hd= LuaEventHandler:createHandler(callBack)
    self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(G_VisibleSizeWidth,tvH),nil)
    self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-3)
    self.tv:setAnchorPoint(ccp(0,0))
    self.tv:setPosition(ccp(0,125))
    self.tv:setMaxDisToBottomOrTop(120)
    self.bgLayer:addChild(self.tv,2)

    -- 没有排行数据的提示
    self.noDataLb = G_addLb(self.bgLayer, ccp(G_SW/2, tvY+tvH/2), getlocal("platWar_noRecord"), G_getLS(20,18), {anchorCcp=ccp(0.5, 0.5)})
    self.noDataLb:setVisible(false)

    self:updateUI()
end

function acJrhdTab3:eventHandler(handler,fn,idx,cel)
  if fn=="numberOfCellsInTableView" then
    return self.cellLen
  elseif fn=="tableCellSizeForIndex" then
    local tmpSize = CCSizeMake(G_VisibleSizeWidth,115)
    return  tmpSize
  elseif fn=="tableCellAtIndex" then
    local cell=CCTableViewCell:new()
    cell:autorelease()

    local cellIdx = idx + 1
    local cellH = 115
    -- 背景
    local bgStr = "ac_bbw_rank_bkg"..cellIdx..".png"
    if idx >= 3 then
        bgStr = "ac_bbw_rank_bkg4.png"
    end
    local backSprie = G_addSp(cell, ccp(G_SW/2, cellH), bgStr, {anchorCcp=ccp(0.5, 1), childNum=1})
    local bgWidth = backSprie:getContentSize().width
    local bgHeight = G_getH(backSprie)

    local cmSize=G_getLS(20,18)
    local vo=acJrhdVoApi:getAcVo()
    local cfg=vo.rankingList[idx+1]
    local bkgW=backSprie:getContentSize().width

    -- 排名值
    local rankSpX = self.lbXTb[1]
    local rankSpY = bgHeight/2
    if cellIdx >= 1 and cellIdx <= 3 then
        local rankicon = "common_rank"..cellIdx.."Icon.png"
        local rankNumIcon = G_addSp(backSprie, ccp(rankSpX, rankSpY), rankicon, {anchorCcp=ccp(0.5, 0.5), childNum=2})
    else
        local numBg = G_addSp(backSprie, ccp(rankSpX, rankSpY), "common_rank4Icon.png", {anchorCcp=ccp(0.5, 0.5), childNum=2})
        G_addWrapLb(numBg, getCenterPoint(numBg), cellIdx, 20, 60, {anchorCcp=ccp(0.5, 0.5), lbType="center", lbTypeV="center"})
    end

    -- 名字
    local nameLb=GetTTFLabel(cfg[2],cmSize)
    nameLb:setAnchorPoint(ccp(0.5, 0.5))
    nameLb:setPosition(ccp(self.lbXTb[2], rankSpY))
    backSprie:addChild(nameLb)

    -- 积分
    local jifenLb=GetTTFLabel(getlocal("ac_jrhd_lb4",{cfg[4]}),cmSize)
    jifenLb:setAnchorPoint(ccp(0.5, 0.5))
    jifenLb:setPosition(ccp(self.lbXTb[3], rankSpY))
    backSprie:addChild(jifenLb)

    -- 奖励
    -- local function checkTvScroll()
    --     if self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then
    --         return true
    --     else
    --         return false
    --     end
    -- end
    -- local iconW=80
    -- local rd=self:getRankRd(idx+1).r
    -- for k2,v2 in pairs(FormatItem(rd,true,true)) do
    --   local icon,iconScale
    --   icon,iconScale=G_getItemIcon(v2,iconW,true,self.layerNum,checkTvScroll)
    --   icon:setTouchPriority(-(self.layerNum-1)*20-2)
    --   icon:setAnchorPoint(ccp(0,0))
    --   icon:setPosition(20+(k2-1)*(iconW+10),10)
    --   backSprie:addChild(icon)
    --   local numLb=GetTTFLabel("x"..FormatNumber(v2.num),20)
    --   numLb:setAnchorPoint(ccp(1,0))
    --   -- numLb:setScale(1/iconScale*0.5)
    --   numLb:setPosition(icon:getPositionX()+icon:getContentSize().width-25,10)
    --   backSprie:addChild(numLb)
    -- end
    
    return cell
  elseif fn=="ccTouchBegan" then
    self.isMoved=false
    return true
  elseif fn=="ccTouchMoved" then
    self.isMoved=true
  elseif fn=="ccTouchEnded"  then
  end
end

function acJrhdTab3:getRankRewardStr()
    local vo=acJrhdVoApi:getAcVo()
    local rewardStr = ""
    for k,v in pairs(vo.acCfg.section) do
        local str
        local awardStr=""
        local rank1
        local rank2
        if v[1] and v[2]  then
            rank1 = v[1]
            rank2 = v[2]
        end
        local award = FormatItem(vo.rankList[k].r)
        for k1,v1 in pairs(award) do
            local nameStr=v1.name
            if k1==SizeOfTable(award) then
                awardStr = awardStr..nameStr .. " x" .. v1.num
            else
                awardStr = awardStr..nameStr .. " x" .. v1.num .. ","
            end
        end
        if rank1 == rank2 then
            str = getlocal("activity_cuikulaxiu_rankToReward",{rank1,awardStr})
        else
            str = getlocal("activity_cuikulaxiu_rankTorankReward",{rank1,rank2,awardStr})
        end
        rewardStr=rewardStr..str.."\n\n"
    end
    return rewardStr.."\n"
end

function acJrhdTab3:getRankRd(rankNum)
    local vo=acJrhdVoApi:getAcVo()
    for k,v in pairs(vo.acCfg.section) do
        for i=v[1],v[2] do
            if i==rankNum then
                return vo.rankList[k] or {}
            end
        end
    end
    return {}
end

function acJrhdTab3:updateUI()
    local vo=acJrhdVoApi:getAcVo()

    if self.tv then
      self.cellLen=SizeOfTable(vo.rankingList or {})
      self.tv:reloadData()
    end
    if self.rankLb then
        self.rankLb:setString(getlocal("shanBattle_rank", {vo.currank}))
    end

    if self.noDataLb then
        if vo.rankingList == nil or SizeOfTable(vo.rankingList) <= 0 then
            self.noDataLb:setVisible(true)
        else
            self.noDataLb:setVisible(false)
        end
    end

    if self.curJFLb then
        self.curJFLb:setString(getlocal("peakArena_score",{vo.score}))

        self.btn1:setEnabled(true)
        self.statLb:setVisible(true)
        local tipStr=""
        if playerVoApi:getPlayerAid()==0 then
            tipStr="ac_allianceshare_lab5"
            self.btn1:setEnabled(false)
        elseif acJrhdVoApi:isOver()==false then
            tipStr="ac_Hfdz_task_tab2_lb7"
            self.btn1:setEnabled(false)
        elseif vo.score<vo.acCfg.rLimit then
            tipStr="dimensionalWar_out_of_rank"
            self.btn1:setEnabled(false)
        elseif vo.rt>=vo.acCfg.rGetLimit then
            tipStr="ac_jtzg_lab13"
            self.btn1:setEnabled(false)
        elseif vo.rw==1 then
            tipStr="ac_anniversary2_btn_got"
            self.btn1:setEnabled(false)
        else
            self.statLb:setVisible(false)
        end
        self.statLb:setString(getlocal(tipStr))
    end
end

function acJrhdTab3:dispose()
    G_rp("public/acBbw/acBbwImages2021")

    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer=nil
    end
end
