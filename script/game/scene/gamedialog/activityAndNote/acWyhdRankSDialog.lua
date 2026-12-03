--五一活动 排行榜
acWyhdRankSDialog=smallDialog:new()
function acWyhdRankSDialog:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self
    return nc
end
--[[rankTb: {top1.png
 [1] => {
          [1] => "爱尔格拉伦特"   玩家id
          [2] => 8423           贡献值
          [3] => 201            头像
          [4] => 261031828      玩家Uid
          [5] => ""
          [6] => ""
        }
}]]

function acWyhdRankSDialog:init(layerNum,rankTb)
    local vo = acWyhdVoApi:getAcVo()
    self.isTouch=nil
    self.layerNum=layerNum
    self.bgSize=CCSizeMake(600,860)
    self.dialogLayer=CCLayer:create()
    self.curTab = 1
    local myRank = getlocal("backstage30816")

    local uid = playerVoApi:getUid()

    for k, v in pairs(rankTb) do
        if v[2] < vo.acCfg.rankLimit then
            rankTb[k] = nil
        end
        if k > vo.acCfg.rankNums then
            rankTb[k] = nil
        end
        if (v[4] == uid) and (v[2] > vo.acCfg.rankLimit)then
            myRank = k
        end
    end

    local function nilFun()
        -- body
    end
    local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackBg.png",CCRect(0,0,10,10),nilFun)
    touchDialogBg:setTouchPriority(-(self.layerNum-1)*20-1)
    touchDialogBg:setContentSize(CCSizeMake(G_VisibleSizeWidth,G_VisibleSizeHeight-200))
    touchDialogBg:setOpacity(0)
    touchDialogBg:setPosition(G_VisibleSizeWidth/2,G_VisibleSizeHeight/2)
    self.dialogLayer:addChild(touchDialogBg,1)

    local function close()
        self:close()
    end

    local titleStr = getlocal("ac_wyhd_rankTitle")
    if vo and vo.version == 2 then
        titleStr = getlocal("ac_wyhd_rankTitle_v2")
    elseif vo and vo.version == 3 then
        titleStr = getlocal("ac_wyhd_rankTitle_v3")
    end
    self.bgLayer = G_getNewDialogBg(self.bgSize,titleStr,G_getLS(24,20),nil,self.layerNum,true,close)
    self.bgLayer:setPosition(G_VisibleSizeWidth/2,G_VisibleSizeHeight/2)
    self.bgLayer:setTouchPriority(-(layerNum-1)*20-2)
    self.dialogLayer:addChild(self.bgLayer,2)
    self.dialogLayer:setTouchPriority(-(layerNum-1)*20-1)
    
    local tvBg = LuaCCScale9Sprite:createWithSpriteFrameName("new_content_black.png",CCRect(9,9,2,2),function ()end)
    tvBg:setContentSize(CCSizeMake(self.bgSize.width-4,self.bgSize.height - 50 - 20 - 180))
    tvBg:setAnchorPoint(ccp(0.5,0))
    tvBg:setPosition(ccp(self.bgSize.width*0.5, 10-80 + 180))
    tvBg:setOpacity(180)
    self.bgLayer:addChild(tvBg)
    self.tvBg = tvBg

    local tvBg2 = LuaCCScale9Sprite:createWithSpriteFrameName("new_content_black.png",CCRect(9,9,2,2),function ()end)
    tvBg2:setContentSize(CCSizeMake(self.bgSize.width-4,self.bgSize.height - 50 - 20 - 180))
    tvBg2:setAnchorPoint(ccp(0.5,0))
    tvBg2:setPosition(ccp(self.bgSize.width*0.5, 10-80 + 180))
    tvBg2:setOpacity(180)
    self.bgLayer:addChild(tvBg2)
    self.tvBg2 = tvBg2

    local contentBg = LuaCCScale9Sprite:createWithSpriteFrameName("new_content_black.png",CCRect(1,1,2,2),function ()end)
    contentBg:setContentSize(CCSizeMake(G_SW+100,G_SH))
    contentBg:setAnchorPoint(ccp(0,0))
    contentBg:setPosition(ccp(-50, 0))
    contentBg:setOpacity(180)
    self.dialogLayer:addChild(contentBg,1)

    self.tvH=100
    self.tvLen=#vo.acCfg.rankList
    local function callFun(cell,idx,cellH)
        self:tvHandler(cell,idx,cellH)
    end
    local function callFun2(isMoved)
        self.isMoved = isMoved
    end
    self.tv = G_addTv(tvBg2, ccp(0,0), self.layerNum+1, CCSizeMake(tvBg2:getContentSize().width,tvBg2:getContentSize().height-15), callFun, callFun2, self.tvH, self.tvLen)
    self.tv:setTableViewTouchPriority(-(layerNum-1)*20-4)
    self.tv:setPosition(ccp(0,5))
    self.tv:setMaxDisToBottomOrTop(80)

    -- rankTb = {{2000,123456,"WANJIA1","p6"},{1500,23456,"WANJIA2","p8"}}
    if rankTb and SizeOfTable(rankTb) > 0 then
        local cellH = 100
        local function tvCallBack(handler,fn,idx,cel)
            if fn=="numberOfCellsInTableView" then
                if rankTb then
                    return SizeOfTable(rankTb)
                end
                return 0
            elseif fn=="tableCellSizeForIndex" then
                return  CCSizeMake(self.bgSize.width,cellH)
            elseif fn=="tableCellAtIndex" then
                local cell=CCTableViewCell:new()
                cell:autorelease()
                local luckerData = rankTb[idx+1]
                local uid = luckerData[4] or 0
                local uName = luckerData[1] or ""
                local pic = luckerData[3] or playerVoApi:getDefaultPic(1)
                local apic = luckerData[5] or ""
                local bpic = luckerData[6] or ""

                local rankPic = "top"..(idx+1)..".png"
                local rankPicX = 0
                if idx > 2 then
                    rankPic = "acWyjz_rank4.png"
                    rankPicX = 15
                end
                

                local cellBg=LuaCCScale9Sprite:createWithSpriteFrameName("ac_wyhd_opaBkg.png", CCRect(20,20,5,5),function ( ... ) end)
                cellBg:setAnchorPoint(ccp(0.5,1))
                cellBg:setContentSize(CCSizeMake(self.bgSize.width-20,cellH-5))
                cellBg:setPosition(ccp(self.bgSize.width *0.5,cellH))
                cell:addChild(cellBg)

                local rankBkg = G_addSp(cellBg, ccp(rankPicX,G_getH(cellBg)/2), rankPic, {anchorCcp=ccp(0,0.5)})
                if idx > 2 then
                    G_addLb(rankBkg, ccp(G_getW(rankBkg)/2,G_getW(rankBkg)/2+5), idx+1, 22, {anchorCcp=ccp(0.5,0.5)})
                end
                
                if(idx + 1 < 4)then
                    local rankBg = LuaCCScale9Sprite:createWithSpriteFrameName("ac_wyjz_rank"..(idx+1)..".png", CCRect(40,15,1,1),function ( ... ) end)
                    rankBg:setAnchorPoint(ccp(0,1))
                    rankBg:setPosition(ccp(0,cellBg:getContentSize().height))
                    rankBg:setContentSize(CCSizeMake(250,cellH-5))
                    cellBg:addChild(rankBg)
                end
 
                local playerPic = playerVoApi:getPlayerPhotoSpGroup(pic,{apic,bpic},"Icon_BG.png",nil,uid)
                playerPic:setAnchorPoint(ccp(0.5,0.5))
                playerPic:setPosition(ccp(140,G_getH(cellBg)/2))
                cellBg:addChild(playerPic)

                -- 姓名
                local nameTitle = GetTTFLabel(uName,G_t4)
                nameTitle:setAnchorPoint(ccp(0,0.5))
                cellBg:addChild(nameTitle)
                nameTitle:setPosition(220,G_getH(cellBg)/2)

                local valueLbStr = getlocal("ac_wyhd_lb13",{})
                if vo and vo.version == 2 then
                    valueLbStr = getlocal("ac_wyhd_lb13_v2",{})
                elseif vo and vo.version == 3 then
                    valueLbStr = getlocal("ac_wyhd_lb13_v3",{})
                end
                local valueLb = GetTTFLabel(valueLbStr,G_t5)
                valueLb:setAnchorPoint(ccp(0.5,0.5))
                valueLb:setPosition(G_getW(cellBg)-100,G_getH(cellBg)/2+15)

                local valueLbStr2 = getlocal("ac_docksupervisor_tab1_xiaohao",{tostring(luckerData[2])})
                local valueLb2 = GetTTFLabel(valueLbStr2,G_t5)
                valueLb2:setAnchorPoint(ccp(0.5,0.5))
                valueLb2:setPosition(G_getW(cellBg)-100,G_getH(cellBg)/2-15)

                cellBg:addChild(valueLb)
                cellBg:addChild(valueLb2)
                return cell
            elseif fn=="ccTouchBegan" then
                isMoved=false
                return true
            elseif fn=="ccTouchMoved" then
                isMoved=true
            elseif fn=="ccTouchEnded"  then

            end
        end
        local hd= LuaEventHandler:createHandler(tvCallBack)
        local tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(tvBg:getContentSize().width,tvBg:getContentSize().height-15),nil)
        tv:setTableViewTouchPriority(-(layerNum-1)*20-4)
        tv:setPosition(ccp(0,5))
        tvBg:addChild(tv)
        tv:setMaxDisToBottomOrTop(80)
    else
        local noRankLb = GetTTFLabelWrap(getlocal("killRace_rank_no_player"),G_t5,CCSizeMake(tvBg:getContentSize().width-80,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
        noRankLb:setPosition(ccp(tvBg:getContentSize().width/2,tvBg:getContentSize().height/2))
        tvBg:addChild(noRankLb)
    end

    self:show()
    sceneGame:addChild(self.dialogLayer,self.layerNum)

    self:showTab()
    if self.curTab == 1 then
        tvBg:setVisible(true)
        tvBg2:setVisible(false)
        self.tvBg2:setPositionY(12345)
    else
        tvBg:setVisible(false)
        tvBg2:setVisible(true)
    end
    local lbstr = "ac_wyhd_lb14"
    local lbstr2 = "ac_wyhd_lb15"
    if vo and vo.version == 2 then
        lbstr = "ac_wyhd_lb14_v2"
        lbstr2 = "ac_wyhd_lb15_v2"
    else
        lbstr = "ac_wyhd_lb14_v3"
        lbstr2 = "ac_wyhd_lb15_v3"
    end
    G_addLb(self.bgLayer, ccp(G_getW(self.bgLayer)/2,85), getlocal(lbstr,{vo.acCfg.rankLimit}), G_getLS(20,14), {anchorCcp=ccp(0.5,0),fColor=G_ColorYellowPro})
    local btnEnable = false
    if ((vo.st + 24*60*60*vo.acCfg.donationDays) < base.serverTime) and (myRank ~= getlocal("backstage30816")) and vo.rr == 0 then
        btnEnable = true
    end

    G_addLb(self.bgLayer, ccp(20,40), getlocal("ac_smpm_lb2",{myRank}), G_getLS(20,14), {anchorCcp=ccp(0,0),fColor=G_littleBtnColor})
    G_addLb(self.bgLayer, ccp(20,10), getlocal(lbstr2,{vo.con}), G_getLS(20,14), {anchorCcp=ccp(0,0),fColor=G_littleBtnColor})
    local function getRankRe()
        self.reBtn:setEnabled(false)
        local function realSwitchSubTab(fn,data)
            local ret,sData=base:checkServerData(data)
            if ret==true and sData.data.wyhd then
                acWyhdVoApi:updateData(sData.data.wyhd) 
                FormatItem2(sData.data.wyhd.reward, true, true)
                self:close()
            end
        end 
        socketHelper:wyhd_reward(realSwitchSubTab)
    end
    self.reBtn = G_addBtn(self.bgLayer, self.layerNum, ccp(G_getW(self.bgLayer)-10,10), getlocal("daily_scene_get"), "BtnOkSmall.png", "BtnOkSmall_Down.png", getRankRe, {anchorCcp=ccp(1,0),enabled=btnEnable})

    return self.dialogLayer
end

function acWyhdRankSDialog:tvHandler(cell,idx,cellH)
    local vo = acWyhdVoApi:getAcVo()
    
    local rankPic = "top"..(idx+1)..".png"
    local rankPicX = 0
    if idx > 2 then
        rankPic = "acWyjz_rank4.png"
        rankPicX = 15
    end             

    local cellBg=LuaCCScale9Sprite:createWithSpriteFrameName("ac_wyhd_opaBkg.png", CCRect(20,20,5,5),function ( ... ) end)
    cellBg:setAnchorPoint(ccp(0.5,1))
    cellBg:setContentSize(CCSizeMake(self.bgSize.width-20,cellH-5))
    cellBg:setPosition(ccp(self.bgSize.width *0.5,cellH))
    cell:addChild(cellBg)
    local rankBkg = G_addSp(cellBg, ccp(rankPicX,G_getH(cellBg)/2), rankPic, {anchorCcp=ccp(0,0.5)})
    if idx > 2 then
        if vo.acCfg.rankList[idx + 1].rank[1] == vo.acCfg.rankList[idx + 1].rank[2] then
            G_addLb(rankBkg, ccp(G_getW(rankBkg)/2,G_getW(rankBkg)/2+5), idx+1, 22, {anchorCcp=ccp(0.5,0.5)})
        else
            G_addLb(rankBkg, ccp(G_getW(rankBkg)/2,G_getW(rankBkg)/2+5), getlocal("local_war_time",{vo.acCfg.rankList[idx + 1].rank[1],vo.acCfg.rankList[idx + 1].rank[2]}), 22, {anchorCcp=ccp(0.5,0.5)})
        end
    end
                
    if(idx + 1 < 4)then
        local rankBg = LuaCCScale9Sprite:createWithSpriteFrameName("ac_wyjz_rank"..(idx+1)..".png", CCRect(40,15,1,1),function ( ... ) end)
        rankBg:setAnchorPoint(ccp(0,1))
        rankBg:setPosition(ccp(0,cellBg:getContentSize().height))
        rankBg:setContentSize(CCSizeMake(250,cellH-5))
        cellBg:addChild(rankBg)
    end

    for k, v in pairs(vo.acCfg.rankList) do
        local rewardItemTb = FormatItem(vo.acCfg.rankList[idx + 1].r,nil,true)
        for keyz, value in pairs(rewardItemTb) do
            local reward = G_addItem(cellBg, self.layerNum, ccp(140+(keyz - 1)*90,G_getH(cellBg)/2), 80, value, {isShowNum=true,touchNum=3})
            if value.type == "p" then
                G_showPropDetail2(value.key,reward,nil,nil,self.layerNum+1,nil,0,nil,-(self.layerNum-1)*20-4)--宝箱
            end
        end
    end


    return cell
end

function acWyhdRankSDialog:showTab()
    local vo = acWyhdVoApi:getAcVo()
    if self.UIBkg ~= nil then
        self.UIBkg:removeFromParentAndCleanup(true)
    end

    self.UIBkg = CCNode:create()
    self.UIBkg:setAnchorPoint(ccp(0.5,1))
    self.UIBkg:setPosition(G_SW/2-20,850-135)
    self.bgLayer:addChild(self.UIBkg,4)

    G_addLb(self.UIBkg, ccp(G_getW(self.UIBkg)/2, 70), getlocal("ac_wyhd_getRTime",{activityVoApi:getActivityTimeStr(vo.st + 24*60*60*vo.acCfg.donationDays, vo.acEt)}), G_getLS(20,14), {anchorCcp=ccp(0.5,0)})

    local tab1Pic = "tabBtnBig_Selected.png"
    local tab2Pic = "tabBtnBig.png"
    local lb1Color = G_tabTitleColorSelected
    local lb2Color = G_tabTitleColorUnselected
    if self.curTab == 2 then
        tab1Pic = "tabBtnBig.png"
        tab2Pic = "tabBtnBig_Selected.png"
        lb1Color = G_tabTitleColorUnselected
        lb2Color = G_tabTitleColorSelected
    end

    local function switchTab(idx)
        if idx == 1 then
            self.tvBg:setVisible(true)
            self.tvBg2:setVisible(false)
            self.curTab = 1
            self.tvBg2:setPositionY(12345)
        else
            self.tvBg:setVisible(false)
            self.tvBg2:setVisible(true)
            self.curTab = 2
            self.tvBg2:setPositionY(110)
        end
        self:showTab()
    end
    local function touchTab1()
        switchTab(1)
    end
    local function touchTab2()
        switchTab(2)
    end
    local btnScale = 0.9
    local tab1Btn = G_addSp(self.UIBkg, ccp(-2,0), tab1Pic, {anchorCcp=ccp(1,0),scale=btnScale,callFun=touchTab1,layerNum=self.layerNum})
    G_addLb(tab1Btn, ccp(G_getW(tab1Btn)/2,G_getH(tab1Btn)/2), getlocal("rank"), G_getLS(25,16), {anchorCcp=ccp(0.5,0.5),scale=1/btnScale,fColor=lb1Color})
    local tab2Btn = G_addSp(self.UIBkg, ccp(2,0), tab2Pic, {anchorCcp=ccp(0,0),scale=btnScale,callFun=touchTab2,layerNum=self.layerNum})
    G_addLb(tab2Btn, ccp(G_getW(tab2Btn)/2,G_getH(tab2Btn)/2), getlocal("award"), G_getLS(25,16), {anchorCcp=ccp(0.5,0.5),scale=1/btnScale,fColor=lb2Color})
end

function acWyhdRankSDialog:dispose()
    self = nil
end