acTjlbDialog={}   --团结礼包

function acTjlbDialog:new()
    local nc={}
    setmetatable(nc, self)
    self.__index=self

    self.bgLayer = nil
    self.layerNum = nil
    self.rewardCfg = {}
    self.selectIndex = nil
    self.tabIndex = nil
    self.lastimeLbTb = {}
    self.isReloadata = nil

    G_ap("public/acTjlb/acTjlb")
    G_ap("public/acTjlb/acTjlb2")
    G_ap("public/acTjlb/acTjlb3")
    G_ap("public/acTjlb/acTjlb4")
    G_ap("public/acTjlb/acTjlb5")
    G_ap("public/allianceGiftImages/allianceGiftImages")
    G_ap("public/acdybjj",1,true)
    G_ap("public/acLzjs/acLzjsImages")
    G_ap("public/acLzjs/acLzjsImages_v3") --着急更 临时这样处理
    G_ap("public/acFhjtb/acFhjtbImages")
    G_ap("public/acZqjl")
    G_ap("public/acSzrh/acSzrh")
    G_ap("public/acYlc/acYlc")

    return nc
end 

function acTjlbDialog:init(layerNum,parent)
    self.bgLayer = CCLayer:create()
    self.bgLayer:setContentSize(CCSizeMake(G_SW,G_SH-80-140))
    self.layerNum = layerNum
    self.parent = parent

    local vo = acTjlbVoApi:getAcVo()
    if vo and vo.acCfg then
        self.cfg = vo.acCfg
    else
        self.cfg = tjlbCfg.cfg1
    end

    self.tabIndex = self.cfg.tabIndex[1]
    self.rewardCfg = G_clone(self.cfg.shopList[self.tabIndex])

    self:refreshData()
    return self.bgLayer
end

function acTjlbDialog:refreshData()
    local function ttcallFun(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true and sData.data then
            local acVo = acFFAcVoApi:getActivityVo("tjlb")
            acVo:updateSpecialData(sData.data)
            self:initTableView()
        end
    end
    socketHelper:tjlb_refresh(ttcallFun)
end

function acTjlbDialog:initTableView()
    if self.panelLineBg then
        self.panelLineBg:setVisible(false)
    end
    local vo = acTjlbVoApi:getAcVo()
    if vo and vo.acCfg then
        self.cfg = vo.acCfg
    else
        self.cfg = tjlbCfg.cfg1
    end

    self.rewardCfg = acTjlbVoApi:getGiftList(self.rewardCfg)
    self.rewardCfg = acTjlbVoApi:sortGiftList(self.rewardCfg)

    local infoKey="tjlb"
    local sy = G_getH(self.bgLayer)
    local vo = activityVoApi:getActivityVo(infoKey)

    -- banner 条
    local backSprie = G_addSp(self.bgLayer, ccp(0, sy), "ac_tjlb_banner.png", {anchorCcp=ccp(0,1)}) 
    -- info btn
    local infoBtn = G_addInfoBtn(backSprie, self.layerNum, ccp(G_getW(backSprie)-35, G_getH(backSprie)-35), 3, "ac_"..infoKey.."_info")
    infoBtn:setScale(0.8)

    --页签列表

    local len = self.cfg.showTabNums
    if len> 1 then
        local sy = G_getH(self.bgLayer)-155
        local function pagetvCallBack(...)
            return self:tvHandler(...)
        end
        local hdpage = LuaEventHandler:createHandler(pagetvCallBack)
        self.pagetv = LuaCCTableView:createHorizontalWithEventHandler(hdpage,CCSizeMake(G_VisibleSizeWidth - 20, 50),nil)
        self.pagetv:setTableViewTouchPriority(-(self.layerNum-1)*20-6)
        self.pagetv:setPosition(ccp(10, sy - 40))
        self.bgLayer:addChild(self.pagetv,5)
    end
    local function clkHandler3()
    end
    G_addScale9Sp(backSprie, ccp(0, -50), "BlackAlphaBg.png", CCRect(9, 9, 2, 2), CCSizeMake(G_getW(backSprie), G_getH(backSprie) + 50), {anchorCcp=ccp(0,0), opacity=0, callFun=clkHandler3, layerNum=self.layerNum, touchNum=3} )

    -- 礼包列表
    local sy = G_getH(self.bgLayer) - 155
    if self.cfg.showTabNums > 1 then
        sy = sy - 40
    end

    local function tvCallBack(...)
        return self:eventHandler(...)
    end
    local hd = LuaEventHandler:createHandler(tvCallBack)
    self.tv = LuaCCTableView:createWithEventHandler(hd,CCSizeMake(G_VisibleSizeWidth, sy-20),nil)
    self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-1)
    self.tv:setPosition(ccp(0,20))
    self.bgLayer:addChild(self.tv,5)

    self.emptyLb = G_addWrapLb(self.bgLayer, ccp(G_SW /2, G_SH / 2), getlocal("ac_tjlb_gift_empty"), 24, 0, {anchorCcp=ccp(0.5, 0.5), lbType="center"})
    
    if #self.rewardCfg > 0 then
        self.emptyLb:setVisible(false) 
    end
end

function acTjlbDialog:tvHandler(handler,fn,idx,cel)
    local len = self.cfg.showTabNums
    if fn=="numberOfCellsInTableView" then
        return len
    elseif fn=="tableCellSizeForIndex" then
        return  CCSizeMake(200, 50)
    elseif fn=="tableCellAtIndex" then
        local cell=CCTableViewCell:new()
        cell:autorelease()

        local tabBtn = CCMenu:create()
        local tabBtnItem
        tabBtnItem = CCMenuItemImage:create("ac_tjlb_tbBtn.png", "ac_tjlb_tbBtn.png","ac_tjlb_tbBtn_on.png")
        tabBtnItem:setPosition(0,0)
        tabBtnItem:setScaleX(0.6)
        tabBtn:addChild(tabBtnItem)
        tabBtnItem:setAnchorPoint(CCPointMake(0,0))
	    local function tabClick()
            if  self.pagetv:getScrollEnable() == true and self.pagetv:getIsScrolled() == false then
                if G_checkClickEnable() == false then
                    do
                        return
                    end
                else
                    self.isReloadata = true
                    self.selectIndex = -1
                    self.rewardCfg = G_clone(self.cfg.shopList[self.cfg.tabIndex[idx + 1]])
                    self.rewardCfg = acTjlbVoApi:getGiftList(self.rewardCfg)
                    self.rewardCfg = acTjlbVoApi:sortGiftList(self.rewardCfg)
                    if #self.rewardCfg > 0  then
                        self.emptyLb:setVisible(false)
                    else
                        self.emptyLb:setVisible(true)
                    end
                    self.tabIndex = self.cfg.tabIndex[idx + 1]
                    self:updateUI() 
                end
            end    
	    end
        tabBtnItem:registerScriptTapHandler(tabClick)
        local btnstr = "ac_tjlb_tab_"..self.cfg.tabIndex[idx + 1]
        local nums = acTjlbVoApi:getGiftInformation(self.cfg.tabIndex[idx + 1])
        if nums ~= nil and nums > 0 then 
            --local red = G_addSp(tabBtnItem, ccp(tabBtnItem:getContentSize().width - 25, tabBtnItem:getContentSize().height -15), "newNumBg.png",{scale=1})
            --red:setScaleX(1/0.6)
        end
        local btnlb = G_addWrapLb(tabBtnItem, ccp(tabBtnItem:getContentSize().width /2, tabBtnItem:getContentSize().height /2), getlocal(btnstr), G_getLS(22, 18), tabBtnItem:getContentSize().width, {anchorCcp=ccp(0.5, 0.5), lbType="center"})
        btnlb:setScaleX(1/0.6)
        tabBtn:setPosition(cell:getContentSize().width/2, cell:getContentSize().height/2)
        tabBtn:setTouchPriority(-(self.layerNum - 1) * 20 - 5)
        tabBtn:setBSwallowsTouches(true)
        if self.tabIndex == self.cfg.tabIndex[idx + 1] then
            tabBtnItem:setEnabled(false)
        end
        cell:addChild(tabBtn)
        return cell
    elseif fn=="ccTouchBegan" then
        isMoved=false
        return true
    elseif fn=="ccTouchMoved" then
        isMoved=true
    elseif fn=="ccTouchEnded"  then

    end
end

function acTjlbDialog:eventHandler(handler,fn,idx,cel)
    local len = #self.rewardCfg
    local cellHeight = 400
    if self.selectIndex ~= nil and self.selectIndex == idx then
        local tb = FormatItem(self.rewardCfg[idx+1].r, nil, true)
        local longth = #tb - 3
        if longth < 0 then
            longth = 0
        end
        cellHeight = 400 + longth * 58
    end
    if fn=="numberOfCellsInTableView" then
        return len
    elseif fn=="tableCellSizeForIndex" then
        if self.selectIndex == nil or self.selectIndex ~= idx then
            return  CCSizeMake(G_VisibleSizeWidth, 400)
        end
        return  CCSizeMake(G_VisibleSizeWidth, cellHeight)
    elseif fn=="tableCellAtIndex" then
        local cell=CCTableViewCell:new()
        cell:autorelease()

        local vo = acTjlbVoApi:getAcVo()
        -- 背景
        local function touchLuaSpr()    
        end
        local backBgStr = "ac_tjlb_cellBg_blue.png"
        if self.rewardCfg[idx+1].showType == 1 then 
            backBgStr = "ac_tjlb_cellBg_yellow.png"
        elseif self.rewardCfg[idx+1].showType == 3 then 
                backBgStr = "ac_tjlb_cellBg_red.png"
        elseif self.rewardCfg[idx+1].showType == 4 then 
                backBgStr = "ac_tjlb_cellBg_green.png"
        end


        local backBg =LuaCCScale9Sprite:createWithSpriteFrameName(backBgStr,CCRect(110, 50, 1, 1),touchLuaSpr)
        backBg:setContentSize(CCSizeMake(backBg:getContentSize().width, cellHeight - 15))
        backBg:setPosition(ccp(G_VisibleSizeWidth / 2 , (cellHeight - 10) / 2));
        cell:addChild(backBg)

        --标题背景 以及 标题
        local titleBgstr= "ac_tjlb_cellTop_blue.png"
        if self.rewardCfg[idx+1].showType == 1 then 
            titleBgstr = "ac_tjlb_celltop_yellow.png"
        elseif self.rewardCfg[idx+1].showType == 3 then 
            titleBgstr = "ac_tjlb_celltop_red.png"
        elseif self.rewardCfg[idx+1].showType == 4 then 
            titleBgstr = "ac_tjlb_celltop_green.png"
        end

        local  giftid = self.rewardCfg[idx+1].gfId
        local titleBg = G_addSp(backBg, ccp(backBg:getContentSize().width + 2, backBg:getContentSize().height + 8), titleBgstr, {anchorCcp=ccp(1, 1)})
        G_addWrapLb(titleBg, ccp(50, 18), getlocal("ac_tjlb_"..giftid), 20, backBg:getContentSize().width/2 - 40, {anchorCcp=ccp(0, 0.5), lbType="left"})

        -- 溢价百分比 
        if self.rewardCfg[idx+1].rebate > 0 then
            local percentBg = G_addSp(backBg, ccp(95, backBg:getContentSize().height- 5), "ac_tjlb_recherge_bg.png", {anchorCcp=ccp(1, 1)})
            local percent = self.rewardCfg[idx+1].rebate * 100
            local percentLb= G_addWrapLb(percentBg, ccp(36, 57), getlocal("ac_tjlb_resetme", {percent}), G_getLS(18, 14), 0, {anchorCcp=ccp(0.5, 0.5), lbType="center"})
            percentLb:setRotation(-45)
        end

        --刷新间隔
        if self.rewardCfg[idx+1].resetDays ~= nil then
            --local refreshBg = G_addSp(backBg, ccp(130, backBg:getContentSize().height - 80), "ac_tjlb_day_by_day.png", {anchorCcp=ccp(0.5, 0.5)})

            local function touchLuaSpr()    
            end
            local refreshBg = LuaCCScale9Sprite:createWithSpriteFrameName("ac_tjlb_day_by_day.png",CCRect(5, 5, 1, 1),touchLuaSpr)
            refreshBg:setContentSize(CCSizeMake(160, 31))
            refreshBg:setPosition(ccp(130, backBg:getContentSize().height - 80))
            backBg:addChild(refreshBg)
    
            local percentLb= G_addWrapLb(refreshBg, ccp(refreshBg:getContentSize().width/2, 5), getlocal("ac_tjlb_refreshTime", {self.rewardCfg[idx+1].resetDays}), G_getLS(20, 16), refreshBg:getContentSize().width, {anchorCcp=ccp(0.5, 0), lbType="center"})
            if self.rewardCfg[idx+1].resetDays == 7 then
                percentLb:setString(getlocal("ac_tjlb_refreshweek")) 
            end
            if percentLb:getContentSize().height > 31 then
                refreshBg:setContentSize(CCSizeMake(160, percentLb:getContentSize().height + 5))
            end 
        end

        -- 宝箱以及宝箱底板 
        local boxBgstr = "ac_tjlb_box_bg_blue.png"
        if self.rewardCfg[idx+1].showType == 1 then 
            boxBgstr = "ac_tjlb_box_bg_yellow.png"
        elseif self.rewardCfg[idx+1].showType == 3 then 
                boxBgstr = "ac_tjlb_box_bg_red.png"
        elseif self.rewardCfg[idx+1].showType == 4 then 
                boxBgstr = "ac_tjlb_box_bg_green.png"
        end
        local boxBg = G_addSp(backBg, ccp(130,backBg:getContentSize().height- 320), boxBgstr, {anchorCcp=ccp(0.5, 0)})
        local boxstr = "ac_tjlb_gift_"..self.rewardCfg[idx+1].showPic..".png"
        local sy=40
        if tonumber(self.rewardCfg[idx+1].showPic)>=68 and tonumber(self.rewardCfg[idx+1].showPic)<=72 then
            sy=20
        end
        -- if tonumber(self.rewardCfg[idx+1].showPic)>=392 and tonumber(self.rewardCfg[idx+1].showPic)<=396 then
        --     sy=20
        -- end
        if tonumber(self.rewardCfg[idx+1].showPic)>=131 and tonumber(self.rewardCfg[idx+1].showPic)<=135 then
            G_addSp(boxBg, ccp(boxBg:getContentSize().width / 2, sy), "ac_tjlb_bottom.png", {anchorCcp=ccp(0.5, 0)})
            sy=60
        end
        if tonumber(self.rewardCfg[idx+1].showPic)>=158 and tonumber(self.rewardCfg[idx+1].showPic)<=163 then
            G_addSp(boxBg, ccp(boxBg:getContentSize().width / 2, sy), "ac_tjlb_bottom.png", {anchorCcp=ccp(0.5, 0)})
            sy=40
        end
        local boxsp = G_addSp(boxBg, ccp(boxBg:getContentSize().width / 2, sy), boxstr, {anchorCcp=ccp(0.5, 0)})
        G_addOneEff(boxBg, ccp(boxBg:getContentSize().width / 2, 100), 15, "ac_dybjj_le",{delay=0.07, isblend=true})

        -- 右侧背景
        local itemBg =LuaCCScale9Sprite:createWithSpriteFrameName("ac_tjlb_totalitem_bg.png",CCRect(10, 10, 1, 1),touchLuaSpr)
        itemBg:setContentSize(CCSizeMake(itemBg:getContentSize().width, cellHeight - 135))
        itemBg:setAnchorPoint(ccp(1, 1))
        itemBg:setPosition(ccp(G_VisibleSizeWidth - 20 , backBg:getContentSize().height - 40));
        backBg:addChild(itemBg)

        --右侧背景里 按钮 打开礼包
        local function handsel()
            local lastIndex = -1 
            if self.selectIndex ~= nil and  self.selectIndex == idx then
                lastIndex = self.selectIndex
                self.selectIndex = -1
            else
                self.selectIndex = idx
            end
            self.isReloadata = true
            self.lastimeLbTb = {}
            if self.tv then
                local recordPoint = self.tv:getRecordPoint()
                local rewardTb = FormatItem(self.rewardCfg[idx+1].r, nil, true)
                if  self.selectIndex >= 0 and  #rewardTb >= 3 then 
                    local totalheight = (#rewardTb - 3) * 58 + 400
                    recordPoint.y = recordPoint.y - totalheight + 400
                else
                    local reduceLen = 400
                    if lastIndex >= 0 then
                        local lastrewardTb = FormatItem(self.rewardCfg[lastIndex+1].r, nil, true)
                        if  #lastrewardTb >= 3 then
                            reduceLen = reduceLen + (#lastrewardTb - 3) * 58
                        end
                    end
                    if recordPoint.y == 0 then
                        recordPoint.y = 0 
                    else
                        recordPoint.y = recordPoint.y + reduceLen - 400
                    end
                end
                self.tv:reloadData()
                self.tv:recoverToRecordPoint(recordPoint)
                self.isReloadata = false
            end

        end
        local showallBtn = G_addBtn(itemBg, self.layerNum, ccp(itemBg:getContentSize().width/2, 13), "", "ac_tjlb_show_all.png", "ac_tjlb_show_all.png", handsel, {anchorCcp=ccp(0.5,0.5), tag=0, childNum=2, touchNum = 15})
        if self.selectIndex ~= nil and  self.selectIndex == idx then
            showallBtn:setRotation(180)
        end

        -- 购买按钮
        local function touchBuy()
            local nums = acTjlbVoApi:getGiftInformation(self.tabIndex)
            if nums == nil or nums == "" then 
                acTjlbVoApi:setGiftInformation(self.tabIndex, 1)
            else
                acTjlbVoApi:setGiftInformation(self.tabIndex, nums + 1)
            end
            if G_curPlatName()=="0" then 
                -- ------- 直购测试接口 --------
                local function realSwitchSubTab(fn,data)
                    local ret,sData=base:checkServerData(data)
                    if ret==true and sData.data.tjlb then
                        self.parent:close()
                    end
                end
                socketHelper:tjlb_tzg(realSwitchSubTab, self.rewardCfg[idx+1].gfId)
                ----- 直购测试接口 --------
            else
                local parStr=(zgmatchCfg.tjlb + self.rewardCfg[idx+1].rechargeCN - 1).."_"..self.rewardCfg[idx+1].gfId
                if G_checkPlatIsUs()==true then
                    parStr=(zgmatchCfg.tjlb + self.rewardCfg[idx+1].rechargeNA - 1).."_"..self.rewardCfg[idx+1].gfId
                    G_goZeroPay(self.rewardCfg[idx+1].rechargeNA, parStr, self.layerNum) 
                elseif G_isZhCN() == false then
                    parStr=(zgmatchCfg.tjlb + self.rewardCfg[idx+1].rechargeGER - 1).."_"..self.rewardCfg[idx+1].gfId
                    G_goZeroPay(self.rewardCfg[idx+1].rechargeGER, parStr, self.layerNum)
                else
                    vipVoApi:gotoRecharge_forZeroPay(self.rewardCfg[idx+1].rechargeCN, parStr)
                end
                self.parent:close()
            end
        end

        local function takeBuy()
            local function ttcallFun(fn,data)
                local ret,sData=base:checkServerData(data)
                if ret==true and sData.data.rewards then
                    local nums = acTjlbVoApi:getGiftInformation(self.tabIndex)
                    if nums == nil or nums == "" then 
                        acTjlbVoApi:setGiftInformation(self.tabIndex, 0)
                    else
                        acTjlbVoApi:setGiftInformation(self.tabIndex, nums - 1)
                    end

                    -- 奖励提示 --                    
                    local itemInfo = FormatItem(sData.data.rewards)
                    -- G_dayin(itemInfo)
                    local showTb = {}
                    for k, v in pairs(itemInfo) do
                        if v.type == "jszlg" then
                            local acVo = activityVoApi:getActivityVo("jszlg")
                            if acVo and activityVoApi:isStart(acVo) == true then
                                if v.key == "p98" or v.key == "p99" then
                                else
                                    local keyLen = string.len(v.key)
                                    if keyLen >= 4 then
                                        acJszlgVoApi:showFormulaDialog(self.layerNum+1, v.key)
                                    else
                                        table.insert(showTb, v)
                                        G_addPlayerAward(v.type,v.key,v.id,v.num,nil,true)
                                    end
                                end
                            end
                        else
                            table.insert(showTb, v)
                            G_addPlayerAward(v.type,v.key,v.id,v.num,nil,true)
                        end
                    end
                    -- G_dayin(showTb)
                    G_showRewardTip(showTb,true)
                    -------------
                    G_dadian2("ac_tjlb_giftId_"..self.rewardCfg[idx+1].gfId,1)
                    self.parent:checkredPoint()
                    local acVo = acFFAcVoApi:getActivityVo("tjlb")
                    acVo:updateSpecialData(sData.data) 
                    self.isReloadata = true
                    self.selectIndex = -1 
                    self.rewardCfg = G_clone(self.cfg.shopList[self.tabIndex])
                    self.rewardCfg = acTjlbVoApi:getGiftList(self.rewardCfg)
                    self.rewardCfg = acTjlbVoApi:sortGiftList(self.rewardCfg)
                    self:updateUI()

                    -- todo


                end
            end
            socketHelper:tjlb_take(ttcallFun, self.rewardCfg[idx+1].gfId)
        end
        local RMBTb = vipVoApi:gotoRecharge_forZeroPay(nil, nil,true)
        local buybtn
        if self.rewardCfg[idx+1].rechargeCN > 0 then
            local moneyNum = RMBTb[self.rewardCfg[idx+1].rechargeCN].rmb
            local payCfg=G_getPayCfg("platCfgStoreCfg")
            local mType=payCfg.moneyType[GetMoneyName()]
            if G_checkPlatIsUs()==true then
                moneyNum=G_getMoneyName(self.rewardCfg[idx+1].rechargeNA)
            elseif G_isZhCN() == false then
                moneyNum=G_getMoney_new(self.rewardCfg[idx+1].rechargeGER)
            end
            local mType = payCfg.moneyType[GetMoneyName()]
            local costStr = getlocal("ac_dybjj_lb1",{moneyNum,mType})

            if vo.record[self.rewardCfg[idx+1].gfId] ~= nil and vo.record[self.rewardCfg[idx+1].gfId][2] > vo.record[self.rewardCfg[idx+1].gfId][3] then
                buybtn = G_addBtn(backBg, self.layerNum, ccp(backBg:getContentSize().width/2, 10), "", "ac_tjlb_btn_take.png", "ac_tjlb_btn_take_down.png", takeBuy, {anchorCcp=ccp(0.5,0), tag=0, childNum=2, touchNum = 4})
                local btnLb = G_addWrapLb(buybtn, ccp(buybtn:getContentSize().width/ 2, buybtn:getContentSize().height/ 2), getlocal("aiTroops_lb16"), 20, buybtn:getContentSize().width, {anchorCcp=ccp(0.5, 0.5), lbType="center"})
                btnLb:setColor(ccc3(51, 34, 27))
            else
                buybtn = G_addBtn(backBg, self.layerNum, ccp(backBg:getContentSize().width/2, 10), "", "ac_tjlb_btn_buy.png", "ac_tjlb_btn_buydown.png", touchBuy, {anchorCcp=ccp(0.5,0), tag=0, childNum=2, touchNum = 4})
                local btnLb = G_addWrapLb(buybtn, ccp(buybtn:getContentSize().width/ 2, buybtn:getContentSize().height/ 2), costStr, 20, buybtn:getContentSize().width, {anchorCcp=ccp(0.5, 0.5), lbType="center"})
                btnLb:setColor(ccc3(51, 34, 27))
            end
            --vip点
            local vipPic = G_addSp(buybtn, ccp(buybtn:getContentSize().width + 10, 0), "vipPoint.png",{scale=0.5})
            if G_checkPlatIsUs()==true then
                G_addLb(vipPic, ccp(G_getW(vipPic) + 10 , 50 ), self.rewardCfg[idx+1].vipPointNA, 40)
            elseif G_isZhCN() == false then
                G_addLb(vipPic, ccp(G_getW(vipPic) + 10 , 50 ), self.rewardCfg[idx+1].vipPointGem, 40)
            else
                G_addLb(vipPic, ccp(G_getW(vipPic) + 10 , 50 ), self.rewardCfg[idx+1].vipPointCN, 40)
            end
        else
            -- 免费的
            buybtn = G_addBtn(backBg, self.layerNum, ccp(backBg:getContentSize().width/2, 10), "", "ac_tjlb_btn_take.png", "ac_tjlb_btn_take_down.png", takeBuy, {anchorCcp=ccp(0.5,0), tag=0, childNum=2, touchNum = 4})
            local btnLb = G_addWrapLb(buybtn, ccp(buybtn:getContentSize().width/ 2, buybtn:getContentSize().height/ 2), getlocal("daily_lotto_tip_2"), 20, buybtn:getContentSize().width, {anchorCcp=ccp(0.5, 0.5), lbType="center"})
            btnLb:setColor(ccc3(51, 34, 27))
        end

         --限购文本描述
        if self.rewardCfg[idx+1].limit ~= nil then
            local alreaybuy = 0
            if  vo.record[self.rewardCfg[idx+1].gfId] ~= nil then
                alreaybuy = vo.record[self.rewardCfg[idx+1].gfId][3]
                if vo.record[self.rewardCfg[idx+1].gfId][3] >= self.rewardCfg[idx+1].limit then
                    buybtn:setEnabled(false)
                end
            end
            local lastNum = self.rewardCfg[idx+1].limit - alreaybuy

            local limitLb = G_addWrapLb(backBg, ccp(backBg:getContentSize().width/2, 70), getlocal(lastNum.."/"..self.rewardCfg[idx+1].limit), 22, backBg:getContentSize().width, {anchorCcp=ccp(0.5, 0.5), lbType="center"})
            if  lastNum <= 0 then
                limitLb:setColor(ccc3(249, 78, 65))
            end
        end

        --倒计时描述
        if self.rewardCfg[idx+1].isGMopen == 1 then
            if vo.gmGift ~= nil and vo.gmGift[self.rewardCfg[idx+1].gfId] ~= nil then
                local lastTimeDes = G_addWrapLb(backBg, ccp(130, 20), getlocal("ac_tjlb_lastTime"), 20, 0, {anchorCcp=ccp(0.5, 0.5), lbType="center"})
                local lastTimestr = GetTimeStrForFleetSlot(vo.gmGift[self.rewardCfg[idx+1].gfId].et - base.serverTime)
                local lastTimeLb = G_addWrapLb(backBg, ccp(130, 40), lastTimestr, 20, backBg:getContentSize().width/2, {anchorCcp=ccp(0.5, 0.5), lbType="center"})
                table.insert(self.lastimeLbTb, {lastTimeLb, vo.gmGift[self.rewardCfg[idx+1].gfId].et})
            end
        end

        if self.rewardCfg[idx+1].activeId ~= nil then
            local flag, et = activityVoApi:checkActivityEffective(self.rewardCfg[idx+1].activeId,self.rewardCfg[idx+1])
            if flag == true then 
                local endTime = 0
                if self.rewardCfg[idx+1].activeId == "kingBattle" then
                    if et == nil then
                        endTime = kingBattleVoApi:getMatchEt()
                    else
                        endTime = et
                    end
                elseif self.rewardCfg[idx+1].activeId == "xwlk" then
                    local st,et = acXwlkVoApi:getActiveDate()
                    endTime = et
                elseif self.rewardCfg[idx+1].activeId == "warLand" then -- 常驻功能，没有结束时间
                else
                    local vo = activityVoApi:getActivityVo(self.rewardCfg[idx+1].activeId)
                    endTime = vo.acEt
                end
                if endTime > 0 then
                    local lastTimestr = GetTimeStrForFleetSlot(endTime - base.serverTime)
                    local lastTimeDes = G_addWrapLb(backBg, ccp(130, 20), getlocal("ac_tjlb_lastTime"), 20, 0, {anchorCcp=ccp(0.5, 0.5), lbType="center"})
                    local lastTimeLb = G_addWrapLb(backBg, ccp(130, 40), lastTimestr, 20, backBg:getContentSize().width/2, {anchorCcp=ccp(0.5, 0.5), lbType="center"})
                    table.insert(self.lastimeLbTb, {lastTimeLb, endTime})
                end
            end
        end

        local rd = FormatItem(self.rewardCfg[idx+1].r, nil, true)
        local itemW1 = 50
        local midW1 = 10
        local sx = itemBg:getContentSize().height - 10 

        local function abCallFun()
            acTjlbVoApi:showallianceBox(self.layerNum, self.rewardCfg[idx+1].gid)
        end
        if self.rewardCfg[idx+1].gid then
            local spShowstr = "ac_tjlb_item_bg_1.png"
            local spshowBg = G_addSp(itemBg, ccp(5, sx), spShowstr, {anchorCcp=ccp(0, 1)})
            local allGift = G_addSp(spshowBg, ccp(50, spshowBg:getContentSize().height / 2), allianceGiftVoApi:getGiftBoxIcon(self.rewardCfg[idx+1].gid), {anchorCcp=ccp(0.5, 0.5), childNum = 2, layerNum=self.layerNum, touchNum=2, callFun=abCallFun})
            allGift:setScale(0.5)

            require "luascript/script/config/gameconfig/allianceGiftCfg"
            local namestr = getlocal("alliance_gift_name_"..allianceGiftCfg.giftList[self.rewardCfg[idx+1].gid].quality)
            local nameLb = GetTTFLabel(namestr, G_getLS(20, 16)/0.5)
            nameLb:setAnchorPoint(ccp(0,0.5))
            nameLb:setTag(88)
            nameLb:setDimensions(CCSizeMake(400,0))
            nameLb:setHorizontalAlignment(kCCTextAlignmentLeft)
            nameLb:setPosition(allGift:getContentSize().width*1 +5, 50)
            allGift:addChild(nameLb)

            local numLb=GetTTFLabel("x1", 22/0.5)
            numLb:setAnchorPoint(ccp(1,0))
            numLb:setTag(88)
            numLb:setPosition(allGift:getContentSize().width*6 - 5, 25)
            allGift:addChild(numLb)
        end


        local itemcells = 3
        if #rd < 3 then
            itemcells = #rd
        end
        if self.selectIndex ~= nil and self.selectIndex == idx then
            itemcells = #rd
        end
        for i = 1, itemcells do
            local icon,iconScale
            local function checkTvScroll()
                if self.tv:getScrollEnable() == true and self.tv:getIsScrolled() == false then
                    return true
                else
                    return false
                end
            end
            local spShowstr = "ac_tjlb_item_bg_"..rd[i].spShow..".png"
            local spshowBg = G_addSp(itemBg, ccp(5, sx-(i)*(58)), spShowstr, {anchorCcp=ccp(0, 1)})

            icon,iconScale = G_getItemIcon(rd[i],itemW1,true,self.layerNum,checkTvScroll)
            icon:setTouchPriority(-(self.layerNum-1)*20-2)
            icon:setAnchorPoint(ccp(0,0.5))
            icon:setPosition(ccp(20, spshowBg:getContentSize().height / 2))
            spshowBg:addChild(icon)

            local nameLb = GetTTFLabel(rd[i].name,G_getLS(20, 16)/iconScale)
            nameLb:setAnchorPoint(ccp(0,0.5))
            nameLb:setTag(88)
            nameLb:setDimensions(CCSizeMake(400,0))
            nameLb:setHorizontalAlignment(kCCTextAlignmentLeft)
            nameLb:setPosition(icon:getContentSize().width*1 + 20, G_getH(icon)/2)
            icon:addChild(nameLb)

            local numLb=GetTTFLabel("x"..FormatNumber(rd[i].num),22/iconScale)
            numLb:setAnchorPoint(ccp(1,0))
            numLb:setTag(88)
            numLb:setPosition(icon:getContentSize().width*6, 25)
            icon:addChild(numLb)

            if rd[i].type == "p" then
                G_showPropDetail2(rd[i].key,icon,nil,nil,self.layerNum,88,0)
            end
        end


        return cell
    elseif fn=="ccTouchBegan" then
        isMoved=false
        return true
    elseif fn=="ccTouchMoved" then
        isMoved=true
    elseif fn=="ccTouchEnded"  then
    end
end

function acTjlbDialog:tick()
    if self.isReloadata ~= nil and self.isReloadata == true then
        return
    end
    if self.lastimeLbTb ~= nil and #self.lastimeLbTb > 0 then
        for k,v in pairs(self.lastimeLbTb) do
            if v[1] then
                v[1]:setString(GetTimeStrForFleetSlot(v[2] - base.serverTime))
                if v[2] - base.serverTime <= 0 then
                    v[1]:setString("")
                end
            end
            
        end
    end    
end

function acTjlbDialog:updateUI()
    if  self and self.pagetv ~= nil then
        self.pagetv:reloadData()
    end
    if self and self.tv ~= nil then 
        self.lastimeLbTb = {}
        self.tv:reloadData()
    end
    self.isReloadata = false
end

function acTjlbDialog:dispose()
    self.isReloadata = nil
    self.layerNum = nil
    self.selectIndex = nil
    self.tabIndex = nil
    self.pagetv = nil 
    self.tv = nil 
    self.lastimeLbTb = nil
    self.rewardCfg = nil
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer=nil
    end
    self = nil
    G_rp("public/acTjlb/acTjlb")
    G_rp("public/acTjlb/acTjlb2")
    G_rp("public/acTjlb/acTjlb3")
    G_rp("public/acTjlb/acTjlb4")
    G_rp("public/acTjlb/acTjlb5")
    G_rp("public/allianceGiftImages/allianceGiftImages")
    G_rp("public/acdybjj",2)
    G_rp("public/acLzjs/acLzjsImages")
    G_rp("public/acLzjs/acLzjsImages_v3") --着急更 临时这样处理
    G_rp("public/acFhjtb/acFhjtbImages")
    G_rp("public/acZqjl")
    G_rp("public/acSzrh/acSzrh")
    G_rp("public/acYlc/acYlc")

end
