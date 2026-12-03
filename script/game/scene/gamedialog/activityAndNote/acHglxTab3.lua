function acHglxDialog:update_tab3(tag)
    local function realSwitchSubTab(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true and sData.data.hglx then
            acHglxVoApi:updateData(sData.data.hglx)
            local vo=acHglxVoApi:getAcVo()
            local cfg=vo.acCfg

            self.sIdx_tab3=tag
            local isJt=self.sIdx_tab3==3
            if isJt then
                self.tab3_btn1:setOpacity(255)
                self.tab3_btn3:setOpacity(0)
            else
                self.tab3_btn1:setOpacity(0)
                self.tab3_btn3:setOpacity(255)
            end

            self.tv3:reloadData()
            local xxStr=isJt and getlocal("ac_hglx_lb23",{cfg.rLimit}) or getlocal("ac_hglx_lb24",{cfg.rLimit2})
            self.desLb:setString(xxStr)

            local xxStr2=isJt and getlocal("ac_hglx_lb20",{vo.ainfo[1]}) or getlocal("ac_hglx_lb30",{vo.s})
            self.curJFLb:setString(xxStr2)

            if isJt then
                self.drawLb:setString(getlocal("ac_redbagback_lb3",{vo.ainfo[2],cfg.rGetLimit}))
            else
                self.drawLb:setString("")
            end

            self.rankLb:setVisible(false)
            local canDraw,rankLbVis,tipStr=self:getTips()
            self.drawItem:setEnabled(canDraw)
            self.rankLb:setVisible(rankLbVis)
            self.statLb:setString(getlocal(tipStr))
            local curRank=acHglxVoApi:getRank(isJt)
            self.rankLb:setString(getlocal("activity_fqdzz_rank",{curRank>0 and curRank or getlocal("dimensionalWar_out_of_rank")}))
        end
    end
    self.tickNum=0
    socketHelper:hglx_rank(tag, realSwitchSubTab)
end

function acHglxDialog:showTab3(cell)

    local vo=acHglxVoApi:getAcVo()
    local cfg=vo.acCfg

    self.tickNum=0
    local contentH=180
    local function callBack(...)
      return self:tab3Tv(...)
    end
    local hd= LuaEventHandler:createHandler(callBack)
    local tv3=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(self.bkgW,self.tvH-contentH-200),nil)
    tv3:setTableViewTouchPriority(-(self.layerNum-1)*20-3)
    tv3:setMaxDisToBottomOrTop(120)
    tv3:setAnchorPoint(ccp(0,0))
    tv3:setPosition(ccp(0,contentH-20))
    cell:addChild(tv3)
    self.tv3=tv3

    local sy=self.tvH-165
    local function touch(tag,object)
        local rewardTip = ""--self:getRankRewardStr()
        tabStr={"\n",rewardTip,"\n",getlocal("ac_hglx_tab3_info5"),"",getlocal("ac_hglx_tab3_info4"),"",getlocal("ac_hglx_tab3_info3"),"",getlocal("ac_hglx_tab3_info2"),"",getlocal("ac_hglx_tab3_info1"),"\n"}

        local sd=smallDialog:new()
        local dialogLayer=sd:init("TankInforPanel.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,true,true,self.layerNum+1,tabStr,22)
        sceneGame:addChild(dialogLayer,self.layerNum+1)
        dialogLayer:setPosition(ccp(0,0))
    end
    local uiVersion = acHglxVoApi:getUiVersion()
    -- local menuItemDesc
    -- if uiVersion == 2 then
    --     menuItemDesc=GetButtonItem("yellow_info_btn.png","yellow_info_btnDown.png","yellow_info_btnDown.png",touch,nil,nil,0)
    -- else
    --     menuItemDesc=GetButtonItem("ac_common_info.png","ac_common_info_down.png","ac_common_info_down.png",touch,nil,nil,0)
    --     menuItemDesc:setScale(0.8)
    -- end
    -- menuItemDesc:setAnchorPoint(ccp(1,0.5))
    -- local menuDesc=CCMenu:createWithItem(menuItemDesc)
    -- menuDesc:setTouchPriority(-(self.layerNum-1)*20-6)
    -- menuDesc:setPosition(self.bkgW-35,sy-15)
    -- cell:addChild(menuDesc)

    local function clkRankHandler(tag)
        if self.sIdx_tab3==tag then
            do return end
        end
        self:update_tab3(tag)
    end
    local tabPic1,tabPic2 = "ac_cpem_tab1.png","ac_cpem_tab2.png"
    if uiVersion == 2 then
        tabPic2 = "newYear_btn_rect.png"
        tabPic1 = "newYear_btnDown_rect.png"
    elseif uiVersion == 3 then
        tabPic2 = "ac_hglx_rankTab2.png"
        tabPic1 = "ac_hglx_rankTab1.png"
    end
    self.tab3_btn1=G_addBtn(cell, self.layerNum, ccp(180,sy-15), getlocal("ac_hglx_lb14"), tabPic1,tabPic1, clkRankHandler, {touchNum=6, anchorCcp=ccp(0.5,0.5), tag=3, childNum=2, scaleX=1.1,ftag=11})
    self.tab3_btn2=G_addBtn(cell, self.layerNum, ccp(180,sy-15), getlocal("ac_hglx_lb14"), tabPic2,tabPic2, clkRankHandler, {touchNum=6, anchorCcp=ccp(0.5,0.5), tag=3, childNum=1, scaleX=1.1,ftag=11})
    self.tab3_btn3=G_addBtn(cell, self.layerNum, ccp(460,sy-15), getlocal("ac_hglx_lb15"), tabPic1,tabPic1, clkRankHandler, {touchNum=6, anchorCcp=ccp(0.5,0.5), tag=2, childNum=2, scaleX=1.1,ftag=11})
    self.tab3_btn4=G_addBtn(cell, self.layerNum, ccp(460,sy-15), getlocal("ac_hglx_lb15"), tabPic2,tabPic2, clkRankHandler, {touchNum=6, anchorCcp=ccp(0.5,0.5), tag=2, childNum=1, scaleX=1.1,ftag=11})
    self.tab3_btn3:setOpacity(0)

    if uiVersion == 2 then
        local btnLb = tolua.cast(self.tab3_btn2:getChildByTag(11),"CCLabelTTF")
        if btnLb then
            btnLb:setColor(ccc3(163,95,15))
        end

        local btnLb = tolua.cast(self.tab3_btn1:getChildByTag(11),"CCLabelTTF")
        if btnLb then
            btnLb:setColor(ccc3(243,209,92))
        end

        local btnLb = tolua.cast(self.tab3_btn4:getChildByTag(11),"CCLabelTTF")
        if btnLb then
            btnLb:setColor(ccc3(163,95,15))
        end

        local btnLb = tolua.cast(self.tab3_btn3:getChildByTag(11),"CCLabelTTF")
        if btnLb then
            btnLb:setColor(ccc3(243,209,92))
        end
    end
    if uiVersion == 3 then
        local btnLb = tolua.cast(self.tab3_btn2:getChildByTag(11),"CCLabelTTF")
        if btnLb then
            btnLb:setColor(ccc3(174,87,86))
        end

        local btnLb = tolua.cast(self.tab3_btn1:getChildByTag(11),"CCLabelTTF")
        if btnLb then
            btnLb:setColor(ccc3(255,196,182))
        end

        local btnLb = tolua.cast(self.tab3_btn4:getChildByTag(11),"CCLabelTTF")
        if btnLb then
            btnLb:setColor(ccc3(174,87,86))
        end

        local btnLb = tolua.cast(self.tab3_btn3:getChildByTag(11),"CCLabelTTF")
        if btnLb then
            btnLb:setColor(ccc3(255,196,182))
        end
    end

    local bkgW=self.bkgW
    local backSprie
    local posX
    if uiVersion == 2 then
        backSprie=LuaCCScale9Sprite:createWithSpriteFrameName("newYear_bar3.png", CCRect(22, 18, 2, 1),function () end)
        backSprie:setContentSize(CCSizeMake(bkgW-10,contentH))
        posX = 15
    elseif uiVersion == 3 then
        backSprie=LuaCCSprite:createWithSpriteFrameName("ac_hglx_rankDi.png", function () end)
        backSprie:setTouchPriority(-(self.layerNum-1)*20-5)
        posX = 15
    else
        backSprie=LuaCCScale9Sprite:createWithSpriteFrameName("ac_cpem_bkg2.png",CCRect(25, 25, 5, 5),function () end)
        backSprie:setContentSize(CCSizeMake(bkgW,contentH))
        posX = 10
    end
    backSprie:setPosition(ccp(self.bkgW*0.5,5))
    backSprie:setAnchorPoint(ccp(0.5,0))
    cell:addChild(backSprie)

    local timeStr=activityVoApi:getActivityTimeStr(vo.acEt-24*3600,vo.acEt)
    local timeTime = GetTTFLabel(getlocal("ac_jtzg_lab4")..":"..timeStr,G_getLS(22,18))
    timeTime:setAnchorPoint(ccp(0.5,1))
    timeTime:setPosition(ccp(320, contentH-50))
    backSprie:addChild(timeTime)

    local isJt=self.sIdx_tab3==3
    local xxStr=isJt and getlocal("ac_hglx_lb23",{cfg.rLimit}) or getlocal("ac_hglx_lb24",{cfg.rLimit2})
    local desLabel,xxlb = G_LabelTableView(CCSizeMake(self.bkgW-40,50),xxStr,G_getLS(20,16),kCCTextAlignmentCenter)
    desLabel:setTableViewTouchPriority(-(self.layerNum-1)*20-5)
    desLabel:setMaxDisToBottomOrTop(50)
    desLabel:setAnchorPoint(ccp(0,1))
    desLabel:setPosition(ccp(20, contentH-125))
    backSprie:addChild(desLabel,5)
    xxlb:setColor(ccc3(227,139,105))
    self.desLb=xxlb

    ------------------------

    local curRank=acHglxVoApi:getRank(isJt)
    local fontSize=G_getLS(20,16)
    local rankLb=GetTTFLabelWrap(getlocal("activity_fqdzz_rank",{curRank>0 and curRank or getlocal("dimensionalWar_out_of_rank")}),fontSize,CCSizeMake(220,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
    rankLb:setAnchorPoint(ccp(0,0.5))
    rankLb:setPosition(posX,50)
    backSprie:addChild(rankLb)

    local statLb=GetTTFLabel("",fontSize,kCCTextAlignmentLeft)
    statLb:setAnchorPoint(ccp(0,0.5))
    -- statLb:setColor(G_ColorRed)
    statLb:setPosition(rankLb:getPositionX(),rankLb:getPositionY())
    backSprie:addChild(statLb)

    local xxStr2=isJt and getlocal("ac_hglx_lb20",{vo.ainfo[1]}) or getlocal("ac_hglx_lb30",{vo.s})
    local curJFLb=GetTTFLabelWrap(xxStr2,fontSize,CCSizeMake(220,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
    curJFLb:setAnchorPoint(ccp(0, 0))
    -- curJFLb:setColor(ccc3(101,227,254))
    curJFLb:setPosition(ccp(rankLb:getPositionX(),10))
    backSprie:addChild(curJFLb)
    self.curJFLb=curJFLb

    local function refreshFun(tag,object)
        self:update_tab3(isJt and 3 or 2)
    end

    local refreshItem
    if uiVersion == 2 then
        refreshItem=GetButtonItem("newYear_btn_yellow.png","newYear_btnDown_yellow.png","newYear_btnDown_yellow.png",refreshFun,1,getlocal("activity_nationalDay_tab1_centerBtnLab"),25,11)
        local itemLb = tolua.cast(refreshItem:getChildByTag(11),"CCLabelTTF")
        if itemLb then
            itemLb:setColor(ccc3(112,55,55))
        end
    elseif uiVersion == 3 then
        refreshItem=GetButtonItem("newUI_btn6.png","newUI_btn6.png","newUI_btn6.png",refreshFun,1,getlocal("activity_nationalDay_tab1_centerBtnLab"),25)
    else
        refreshItem=GetButtonItem("BtnCancleSmall.png","BtnCancleSmall_Down.png","BtnCancleSmall.png",refreshFun,1,getlocal("activity_nationalDay_tab1_centerBtnLab"),25)
        refreshItem:setScale(0.8)
    end
    self.refreshItem=refreshItem
    refreshItem:setAnchorPoint(ccp(0,0))
    local refreshMenu = CCMenu:createWithItem(refreshItem)
    refreshMenu:setPosition(290,5)
    refreshMenu:setTouchPriority(-(self.layerNum-1)*20-6)
    backSprie:addChild(refreshMenu)

    local function drawFun(tag,object)
        local function realSwitchSubTab(fn,data)
            local ret,sData=base:checkServerData(data)
            if ret==true and sData.data.hglx then
                acHglxVoApi:updateData(sData.data.hglx)
                FormatItem2(sData.data.hglx.reward,true,true)
                self:update()
            end
        end
        self.tickNum=0
        socketHelper:hglx_rankreward(self.sIdx_tab3, realSwitchSubTab)
    end

    local drawItem
    if uiVersion == 2 then
        drawItem=GetButtonItem("newYear_btn_blue.png","newYear_btnDown_blue.png","newYear_btnDown_blue.png",drawFun,1,getlocal("ac_anniversary2_btn_get"),25)
    elseif uiVersion == 3 then
        drawItem=GetButtonItem("newUI_btn4.png","newUI_btn4.png","newUI_btn4.png",drawFun,1,getlocal("ac_anniversary2_btn_get"),25)
    else
        drawItem=GetButtonItem("BtnCancleSmall.png","BtnCancleSmall_Down.png","BtnCancleSmall.png",drawFun,1,getlocal("ac_anniversary2_btn_get"),25)
        drawItem:setScale(0.8)
    end

    drawItem:setAnchorPoint(ccp(0,0))
    local drawMenu = CCMenu:createWithItem(drawItem)
    drawMenu:setPosition(450,5)
    drawMenu:setTouchPriority(-(self.layerNum-1)*20-6)
    backSprie:addChild(drawMenu)

    local drawLb=GetTTFLabel("",fontSize)
    drawLb:setAnchorPoint(ccp(0.5,0))
    drawLb:setPosition(505,55)
    backSprie:addChild(drawLb)

    if uiVersion == 2 then
        refreshMenu:setPositionX(325)
        drawMenu:setPositionX(475)
        drawLb:setPositionX(485+drawItem:getContentSize().width*0.5)
    end


    if isJt then
        drawLb:setString(getlocal("ac_redbagback_lb3",{vo.ainfo[2],cfg.rGetLimit}))
    else
        drawLb:setString("")
    end

    self.drawLb=drawLb
    self.rankLb=rankLb
    self.drawItem=drawItem
    self.statLb=statLb

    rankLb:setVisible(false)
    local canDraw,rankLbVis,tipStr=self:getTips()
    drawItem:setEnabled(canDraw)
    rankLb:setVisible(rankLbVis)
    statLb:setString(getlocal(tipStr))
end

function acHglxDialog:getTips()
    local vo=acHglxVoApi:getAcVo()
    local cfg=vo.acCfg
    local canDraw,rankLbVis,tipStr
    local isJt=self.sIdx_tab3==3
    local curRank=acHglxVoApi:getRank(isJt)

    if isJt then
        if playerVoApi:getPlayerAid()==0 then
            tipStr="ac_allianceshare_lab5"
            canDraw=false
        elseif acHglxVoApi:isOver()==false then
            tipStr="ac_Hfdz_task_tab2_lb7"
            canDraw=false
        elseif curRank>cfg.rNumLimit or curRank<1 then
            tipStr="dimensionalWar_out_of_rank"
            canDraw=false
        elseif vo.ainfo[2]>=cfg.rGetLimit  then
            tipStr="ac_jtzg_lab13"
            canDraw=false
        elseif vo.ar==1 then
            tipStr="ac_anniversary2_btn_got"
            canDraw=false
        else
            tipStr=""
            rankLbVis=true
            canDraw=true
        end
    else
        if acHglxVoApi:isOver()==false then
            tipStr="ac_Hfdz_task_tab2_lb7"
            canDraw=false
        elseif curRank>cfg.rNumLimit2 or curRank<1 then
            tipStr="dimensionalWar_out_of_rank"
            canDraw=false
        elseif vo.pr==1 then
            tipStr="ac_anniversary2_btn_got"
            canDraw=false
        else
            tipStr=""
            rankLbVis=true
            canDraw=true
        end
    end

    return canDraw,rankLbVis,tipStr
end

function acHglxDialog:tab3Tv(handler,fn,idx,cel)
    local uiVersion = acHglxVoApi:getUiVersion()
  if fn=="numberOfCellsInTableView" then
    local vo=acHglxVoApi:getAcVo()
    return SizeOfTable(vo.rank or {})
  elseif fn=="tableCellSizeForIndex" then
    if uiVersion == 2 then
        return  CCSizeMake(self.bkgW,150)
    elseif uiVersion == 3 then
        return  CCSizeMake(self.bkgW,112)
    end
    return  CCSizeMake(self.bkgW,135)
  elseif fn=="tableCellAtIndex" then
    local cell=CCTableViewCell:new()
    cell:autorelease()
    local cH=107
    local backSprie
    if uiVersion == 2 then
        backSprie = LuaCCSprite:createWithSpriteFrameName("ac_hglx_bar1.png",function () end)
        cH = backSprie:getContentSize().height - 3
        backSprie:setPosition(self.bkgW*0.5,0)
    elseif uiVersion == 3 then
        backSprie = LuaCCScale9Sprite:createWithSpriteFrameName("ac_hglx_rankBg.png",CCRect(0, 0, 0, 0),function () end)
        backSprie:setContentSize(CCSizeMake(self.bkgW-20, cH))
        backSprie:setPosition(self.bkgW*0.5,5)
    else
        backSprie = LuaCCScale9Sprite:createWithSpriteFrameName("ac_hglx_img2.png",CCRect(125, 16, 5, 5),function () end)
        backSprie:setContentSize(CCSizeMake(self.bkgW-20, cH))
        backSprie:setPosition(self.bkgW*0.5,5)
    end
    backSprie:setAnchorPoint(ccp(0.5, 0))
    cell:addChild(backSprie)

    local titleBkg = CCSprite:createWithSpriteFrameName("ac_hglx_img3.png")
    titleBkg:setAnchorPoint(ccp(0, 1))
    titleBkg:setPosition(0,cH)
    backSprie:addChild(titleBkg)
    if uiVersion == 2 or uiVersion == 3 then
        titleBkg:setOpacity(0)
    end

    local cmSize=G_getLS(22,18)
    local vo=acHglxVoApi:getAcVo()
    local cfg=vo.acCfg
    local info=vo.rank[idx+1]
    local isJt=self.sIdx_tab3==3
    local bkgW=backSprie:getContentSize().width

    local nameX
    if (idx+1)<=3 then
        local titleBkg2 = CCSprite:createWithSpriteFrameName("ac_hglx_rank"..(idx+1)..".png")
        titleBkg2:setAnchorPoint(ccp(0, 0))
        titleBkg2:setPosition(0, 0)
        backSprie:addChild(titleBkg2)

        nameX = 180
    else
        local titleBkg2 = CCSprite:createWithSpriteFrameName("ac_hglx_rank4.png")
        titleBkg2:setAnchorPoint(ccp(0.5, 0.5))
        titleBkg2:setPosition(40, -20)
        titleBkg:addChild(titleBkg2)

        local rankLb=GetTTFLabel(idx+1,25)
        rankLb:setAnchorPoint(ccp(0.5, 0.5))
        rankLb:setPosition(40, -20)
        titleBkg:addChild(rankLb)
        nameX = 180
    end

    local nameStr=info[1]
    if isJt then
        nameStr=info[1].."  "..info[3]
    end
    local nameLb=GetTTFLabel(nameStr,cmSize)
    nameLb:setAnchorPoint(ccp(0.5, 1))
    nameLb:setPosition(ccp(nameX, cH-20))
    nameLb:setColor(ccc3(101,227,254))
    backSprie:addChild(nameLb)

    local jifenLb=GetTTFLabel(getlocal("ac_hglx_lb10",{info[2]}),cmSize)
    jifenLb:setAnchorPoint(ccp(1, 1))
    jifenLb:setPosition(ccp(bkgW-20, nameLb:getPositionY()))
    backSprie:addChild(jifenLb)
    if uiVersion == 2 then
        jifenLb:setColor(ccc3(244,135,57))
    end
    if uiVersion == 3 then
        jifenLb:setAnchorPoint(ccp(0.5, 0.5))
        jifenLb:setPosition(ccp(180,30))
    end

    -- local rdLb=GetTTFLabel(getlocal("ac_hglx_lb11"),cmSize-2)
    -- rdLb:setAnchorPoint(ccp(0, 0.5))
    -- rdLb:setPosition(20,35)
    -- rdLb:setColor(ccc3(101,227,254))
    -- backSprie:addChild(rdLb)

    local function checkTvScroll()
        if self.tv3:getScrollEnable()==true and self.tv3:getIsScrolled()==false then
            return true
        else
            return false
        end
    end
    local iconW=65
    local rd
    if isJt then
        rd=self:getRankRd(idx+1)
    else
        rd=self:getRankRd2(idx+1)
    end
    local rdTb=FormatItem(rd,true,true)
    local sx,sy=30,40
    if uiVersion == 2 then
        sy=50
    end
    if uiVersion == 3 then
        sx=300
        sy = 50
    end
    for k2,v2 in pairs(rdTb) do
      local icon,iconScale
      icon,iconScale=G_getItemIcon(v2,iconW,true,self.layerNum,checkTvScroll)
      icon:setTouchPriority(-(self.layerNum-1)*20-2)
      icon:setAnchorPoint(ccp(0,0.5))
      icon:setPosition(sx+(k2-1)*(iconW+10),sy)
      backSprie:addChild(icon)
      local numLb=GetTTFLabel("x"..FormatNumber(v2.num),20)
      numLb:setAnchorPoint(ccp(1,0))
      numLb:setScale(1/iconScale)
      numLb:setPosition(icon:getContentSize().width-5,5)
      icon:addChild(numLb)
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

-- function acHglxDialog:getRankRewardStr()
--     local vo=acHglxVoApi:getAcVo()
--     local cfg=vo.acCfg
--     local rewardStr = getlocal("ac_hglx_lb1").."\n"
--     for k,v in pairs(cfg.section) do
--         local str
--         local awardStr=""
--         local rank1
--         local rank2
--         if v[1] and v[2]  then
--             rank1 = v[1]
--             rank2 = v[2]
--         end
--         local award = FormatItem(cfg.rankList2[k].r)
--         for k1,v1 in pairs(award) do
--             local nameStr=v1.name
--             if k1==SizeOfTable(award) then
--                 awardStr = awardStr..nameStr .. " x" .. v1.num
--             else
--                 awardStr = awardStr..nameStr .. " x" .. v1.num .. ","
--             end
--         end
--         if rank1 == rank2 then
--             str = getlocal("activity_cuikulaxiu_rankToReward",{rank1,awardStr})
--         else
--             str = getlocal("activity_cuikulaxiu_rankTorankReward",{rank1,rank2,awardStr})
--         end
--         rewardStr=rewardStr..str.."\n"
--     end

--     rewardStr = rewardStr.."\n"..getlocal("ac_hglx_lb2").."\n"
--     for k,v in pairs(cfg.section2) do
--         local str
--         local awardStr=""
--         local rank1
--         local rank2
--         if v[1] and v[2]  then
--             rank1 = v[1]
--             rank2 = v[2]
--         end
--         local award = FormatItem(cfg.rankList3[k].r)
--         for k1,v1 in pairs(award) do
--             local nameStr=v1.name
--             if k1==SizeOfTable(award) then
--                 awardStr = awardStr..nameStr .. " x" .. v1.num
--             else
--                 awardStr = awardStr..nameStr .. " x" .. v1.num .. ","
--             end
--         end
--         if rank1 == rank2 then
--             str = getlocal("activity_cuikulaxiu_rankToReward",{rank1,awardStr})
--         else
--             str = getlocal("activity_cuikulaxiu_rankTorankReward",{rank1,rank2,awardStr})
--         end
--         rewardStr=rewardStr..str.."\n"
--     end
--     return rewardStr.."\n"
-- end

function acHglxDialog:getRankRd(rankNum)
    local vo=acHglxVoApi:getAcVo()
    local cfg=vo.acCfg
    for k,v in pairs(cfg.section) do
        for i=v[1],v[2] do
            if i==rankNum then
                return cfg.rankList2[k].r or {}
            end
        end
    end
    return {}
end

function acHglxDialog:getRankRd2(rankNum)
    local vo=acHglxVoApi:getAcVo()
    local cfg=vo.acCfg
    for k,v in pairs(cfg.section2) do
        for i=v[1],v[2] do
            if i==rankNum then
                return cfg.rankList3[k].r or {}
            end
        end
    end
    return {}
end