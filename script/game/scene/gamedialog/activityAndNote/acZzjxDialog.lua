-- 至臻精选
acZzjxDialog=commonDialog:new(refreshCallFunc)

function acZzjxDialog:new()
    local nc={}
    setmetatable(nc, self)

    nc.refreshCallFunc=refreshCallFunc

    self.__index=self

    self.bgLayer = nil
    self.layerNum = nil
    self.sid = 1--第几页
    self.sidTb = {{{}, {}},{{}, {}},{{}, {}},{{}, {}},{{}, {}},{{}, {}},{{}, {}}}--选择的物品集合
    self.redPointTb = {}
    G_ap("public/allianceGiftImages/allianceGiftImages")

    G_ap("public/newYearImages_2021/newYearImages_2021")
    G_ap("public/acWyjz/acWyjz")
    G_ap("public/acZzjx/acZzjx")
    G_ap("public/achhjj")

    return nc
end 

function acZzjxDialog:initTableView()
    local function realSwitchSubTab(fn, data)
        local ret, sData = base:checkServerData(data)
        if ret == true and sData.data.zzjx then
            acZzjxVoApi:updateData(sData.data.zzjx)
            
            self:initTitle()
            -- self:updateUI()
        end
    end
    socketHelper:zzjx_refresh(realSwitchSubTab)
end

function acZzjxDialog:initTitle()
    if self.panelLineBg then
        self.panelLineBg:setVisible(false)
    end
 
    local vo=acZzjxVoApi:getAcVo()
    local cfg=vo.acCfg

    local sy=G_VisibleSizeHeight-80
    local fontSize = G_getLS(20, 18)
    -- 活动时间
	local timebg=G_addScale9Sp(self.bgLayer, ccp(G_VisibleSizeWidth / 2, sy -5), "acHhjj_kuang3.png", CCRect(15,23,1,1), CCSizeMake(G_VisibleSizeWidth - 40 , 60), {anchorCcp=ccp(0.5,1), childNum=2} )
    if vo and vo.acCfg and vo.acCfg.version == 2 then -- 夏日至臻
        timebg:setPosition(ccp(G_VisibleSizeWidth / 2, sy -60))
        timebg:setOpacity(0)
    elseif vo and vo.version == 19 then
        timebg:setOpacity(0)
    end

    G_addWrapLb(timebg, ccp(timebg:getContentSize().width/2, timebg:getContentSize().height - 5), getlocal("activity_timeLabel"), fontSize, timebg:getContentSize().width - 20, {anchorCcp=ccp(0.5, 1), lbType="center"})
    G_addWrapLb(timebg, ccp(timebg:getContentSize().width/2, 5), acZzjxVoApi:getTimeStr(), fontSize, timebg:getContentSize().width - 20, {anchorCcp=ccp(0.5, 0), lbType="center"})

    -- i
    G_addInfoBtn(timebg, self.layerNum, ccp(G_getW(timebg) - 25, G_getH(timebg)/2), 5, "ac_zzjx_info", {childNum=5, anchorCcp=ccp(1, 0.5), paramTb={}})

    -- 最底下的背景
    local bkg1Pic = "public/acZzjx/ac_zzjx_bkg.jpg"
    if vo and vo.acCfg and vo.acCfg.version == 2 then
        bkg1Pic = "public/acZzjx/ac_zzjx_bkg_v1.jpg" -- 夏日至臻
    elseif vo and vo.version == 19 then
        bkg1Pic = "public/acZzjx/ac_zzjx_bkg19.jpg" -- 万圣节版本
    end
    local bkg1=G_addSp_noPlist(self.bgLayer, bkg1Pic, ccp(G_SW*0.5, sy), {anchorCcp=ccp(0.5,1)})

    -- 页面底下适配的条
    local leftHeight = math.max(0, sy - 25 - G_getH(bkg1))   

    if vo and vo.acCfg and vo.acCfg.version == 1 then --夏日至臻
        G_addScale9Sp(self.bgLayer, ccp(G_SW*0.5, 25), "ac_zzjx_adjust.png", CCRect(300, 10, 1, 1), CCSizeMake(601, leftHeight), {anchorCcp=ccp(0.5, 0)} )
    elseif vo and vo.acCfg and vo.acCfg.version == 2 then
        G_addSp(self.bgLayer, ccp(G_SW*0.5, 0), "ac_zzjx_contentBg_v1.jpg", {anchorCcp=ccp(0.5, 0), childNum = 1})
    end

    -- 主体内容
    local cellH = sy - 70 - 25
    if vo and vo.acCfg and vo.acCfg.version == 2 then --夏日至臻改变cellH
        cellH = sy
    end
    
    local len=1
    local function callFun(cell,idx,cellH)
        self:tvHandler(cell,idx,cellH)
    end
    local function callFun2(isMoved)
        self.isMoved = isMoved
    end
    self.tv = G_addTv(self.bgLayer, ccp(0,25), nil, CCSizeMake(G_VisibleSizeWidth, cellH), callFun, callFun2, cellH, len)

    -- 一行说明
    G_addWrapLb(self.bgLayer, ccp(G_SW*0.5, 5), getlocal("ac_zzjx_lb3"), G_getLS(18,16), 600,{anchorCcp=ccp(0.5, 0), lbType="center", fColor=ccc3(255, 243, 205)})

end

function acZzjxDialog:tvHandler(cell,idx,cellH)
    local vo=acZzjxVoApi:getAcVo()
    local cfg=vo.acCfg
    local function btnHandler(a,b,tag)
        self.sid=tag
        self:updateUI()
    end
    local fontSize = G_getLS(20, 16)

    for k,v in pairs(cfg.chargeList) do -- tabBtn 
        local btnColor=ccc3(165, 127, 88)
        local btnH=46
        local btnPic="ac_zzjx_tabBtn.png"
        if self.sid==k then
            btnColor=ccc3(255, 243, 205)
            btnPic="ac_zzjx_tabBtn_down.png"
        end

        if vo and vo.acCfg and vo.acCfg.version == 2 then -- 夏日至臻采用至臻精选2的按钮样式
            btnColor=ccc3(93, 107, 113)
            btnPic="ac_zzjx2_tabBtn.png"  
            if self.sid==k then
                btnColor=ccc3(255, 243, 205)
                btnPic="ac_zzjx2_tabBtn_down.png"
            end
        end

        if vo and vo.version == 19 then -- 万圣节版本
            btnColor=ccc3(93, 107, 113)
            btnPic="ac_zzjx_tabBtn19.png"  
            if self.sid==k then
                btnColor=ccc3(255, 243, 205)
                btnPic="ac_zzjx_tabBtn19_down.png"
            end
        end

        local btnW=590/(#cfg.chargeList) - 6
        local sx=25
        local btn= G_addScale9Sp(cell, ccp(sx+(k-1)*(btnW+6),cellH-10), btnPic, CCRect(48,1,1,1), CCSizeMake(btnW,btnH), {tag=k,anchorCcp=ccp(0,1), layerNum=self.layerNum, callFun=btnHandler, childNum=5})
        local btnPrice = acZzjxVoApi:getBtnPrice(v[1].price)
        G_addLb(btn, ccp(btn:getContentSize().width*0.5, btn:getContentSize().height*0.5), btnPrice, fontSize, {anchorCcp=ccp(0.5,0.5), fColor=btnColor})
        if vo and vo.acCfg and vo.acCfg.version == 2 then --夏日至臻
            btn:setPosition(ccp(sx+(k-1)*(btnW+6),cellH-30))
        end
        -- 红点
        local redPointIcon = G_addSp(btn, ccp(G_getW(btn) - 2, G_getH(btn)-5), "NumBg.png", {anchorCcp=ccp(0.5, 0.5), childNum = 1})
        redPointIcon:setScale(0.8)
        redPointIcon:setVisible(acZzjxVoApi:checkCanGetAward(k))
        self.redPointTb[k] = redPointIcon
    end

    local singleContentHeight = 300
    local centerX = G_SW * 0.5
    -- 可以拉伸的那个底板
    local backSprie = LuaCCScale9Sprite:createWithSpriteFrameName("ac_zzjx_contentBg.png", CCRect(10, 10, 1, 1), function () end)
    backSprie:setContentSize(CCSizeMake(601, 512 + (#cfg.chargeList[self.sid] - 1) * singleContentHeight))
    backSprie:setPosition(ccp(centerX, 0))
    backSprie:setAnchorPoint(ccp(0.5, 0))
    cell:addChild(backSprie, 1)
    if vo and vo.acCfg and vo.acCfg.version == 2 then -- 夏日至臻
        backSprie:setOpacity(0)
    elseif vo and vo.version == 19 then
        backSprie:setOpacity(0)
        G_addSp_noPlist(cell, "public/acZzjx/ac_zzjx_contentBkg19.png", ccp(centerX, 140), {anchorCcp=ccp(0.5, 0), childNum=1})
    end

    -- 礼包内容
    local beginY = G_getH(backSprie)- 120 -- 起始位置
    if  vo and vo.acCfg and vo.acCfg.version == 2 then -- 夏日至臻
        beginY = G_getH(backSprie) + 20
    end

    for i = 1, #cfg.chargeList[self.sid] do
        local singleCfg = cfg.chargeList[self.sid][i]
        local function addFunc(a,b,tag)
            -- 选择奖励的弹板
            self:showRewardSelectDialog(self.sid, i, tag)
        end

        local contentY = beginY - (i - 1) * singleContentHeight
        -- 标题
        local titleBkgPic = "ac_zzjx_titleBg.png"
        if vo and vo.acCfg and vo.acCfg.version == 2 then --夏日至臻标题底框
            titleBkgPic = "ac_zzjx_titleBg_v1.png"
        end

        local titleBkg = G_addSp(cell, ccp(centerX, contentY), titleBkgPic, {anchorCcp=ccp(0.5, 1), childNum = 3})
        if vo and vo.acCfg and vo.acCfg.version == 2 then --夏日至臻内容底板
            titleBkg:setPosition(ccp(centerX, contentY - 20))
        elseif vo and vo.version == 19 then
            titleBkg:setOpacity(0)
            titleBkg:setPosition(ccp(centerX, contentY - 15))
        end
        local titleLb = G_addLb(titleBkg, ccp(titleBkg:getContentSize().width * 0.5, titleBkg:getContentSize().height * 0.5), getlocal("ac_zzjx_giftName_"..self.sid.."_"..i), fontSize, {anchorCcp=ccp(0.5,0.5), fColor=ccc3(255, 243, 205)})

        if vo and ((vo.acCfg and vo.acCfg.version == 2) or vo.version == 19) then --夏日至臻内容底板
            titleLb:setColor(ccc3(255, 255, 255))
        end

        -- 内容
        local contentBkgPic = "ac_zzjx_itemBg.png"
        if vo and vo.acCfg and vo.acCfg.version == 2 then --夏日至臻内容底板
            contentBkgPic = "ac_zzjx_v1_itemBg.png"
        end

        local contentBkg = nil
        if vo and vo.acCfg and vo.acCfg.version == 1 then --夏日至臻内容底板
            contentBkg = G_addSp(cell, ccp(centerX, titleBkg:getPositionY() - G_getH(titleBkg) - 10), contentBkgPic, {anchorCcp=ccp(0.5, 1), childNum = 2})
        elseif vo and vo.acCfg and vo.acCfg.version == 2 then
            contentBkg = G_addSp(cell, ccp(centerX, titleBkg:getPositionY()+ 10), contentBkgPic, {anchorCcp=ccp(0.5, 1), childNum = 2})
        end

        if contentBkg and vo and vo.version == 19 then
            contentBkg:setOpacity(0)
        end

        local showNum = singleCfg.choiceNum
        local haveGid = false
        if singleCfg.gid then
            showNum = showNum + 1
            haveGid = true
        end
        local itemWidth = 115
        local midW1=20
        local sx=G_getCenterSx(G_getW(contentBkg), itemWidth, showNum, midW1)
        local abPosX = 0
        
        for ii = 1, showNum do
            -- 带加号的道具图标底
            if ii ~= showNum or haveGid == false then
                local itemAddBgPic = "ac_zzjx_iconAdd.jpg"
                if vo and vo.acCfg and vo.acCfg.version == 2 then -- 夏日至臻
                    itemAddBgPic = "ac_zzjx_iconAdd_v1.png"
                end

                local itemAddBg = nil
                if vo and vo.acCfg and vo.acCfg.version == 1 then--夏日至臻
                    itemAddBg = G_addSp(contentBkg, ccp(sx + (ii-1)*(itemWidth + midW1), G_getH(contentBkg) * 0.5), itemAddBgPic, {anchorCcp=ccp(0.5, 0.5), childNum = 1, layerNum=self.layerNum, touchNum=2, callFun=addFunc, tag=ii})
                elseif vo and vo.acCfg and vo.acCfg.version == 2 then
                    itemAddBg = G_addSp(contentBkg, ccp(sx + (ii-1)*(itemWidth + midW1), G_getH(contentBkg) * 0.5), itemAddBgPic, {anchorCcp=ccp(0.5, 0.5), childNum = 1, layerNum=self.layerNum, touchNum=2, callFun=addFunc, tag=ii})
                    itemAddBg:setScale(0.85)
                end

                if vo.charge then
                    self.sidTb[self.sid][i][ii] = vo.charge[self.sid][i][4][ii]
                end
                if self.sidTb[self.sid][i][ii] ~= nil and self.sidTb[self.sid][i][ii] ~= 0 then
                    local key = singleCfg.choiceR[ii]
                    local reward = FormatItem(cfg.rewardList[key], true, true)[self.sidTb[self.sid][i][ii]]
                    if reward then
                        -- 道具图标
                        local icon, iconScale = G_getItemIcon(reward, 80, true, self.layerNum)
                        icon:setTouchPriority(-(self.layerNum - 1) * 20 - 3)
                        icon:setAnchorPoint(ccp(0.5, 0.5))
                        icon:setPosition(ccp(G_getW(itemAddBg)/2, G_getH(itemAddBg)/2))
                        if vo and vo.acCfg and vo.acCfg.version == 2 then
                            icon:setScale(1/0.9)
                        end
                        itemAddBg:addChild(icon, 1)

                        -- 数量标签
                        local numLabel = GetTTFLabel("x"..FormatNumber(reward.num), 20 / iconScale)
                        numLabel:setAnchorPoint(ccp(1, 0))
                        numLabel:setPosition(icon:getContentSize().width - 10, 5)
                        icon:addChild(numLabel, 1)

                        if reward.type == "p" then
                            G_showPropDetail2(reward.key, icon, nil, nil, self.layerNum, nil, -326, nil, -(self.layerNum - 1) * 20 - 4)
                        end

                        -- 更换按钮
                        G_addSp(itemAddBg, ccp(G_getW(itemAddBg) + 5, G_getH(itemAddBg) + 5), "ac_zzjx_btnRefresh.png", {anchorCcp=ccp(1, 1), childNum = 2, layerNum=self.layerNum, touchNum=3, callFun=addFunc, tag=ii})
                    end
                end
            else
                local function abCallFun()
                    acZzjxVoApi:showallianceBox(self.layerNum,singleCfg.gid)
                end
                local itemAddBg = G_addSp(contentBkg, ccp(sx + (ii-1)*(itemWidth + midW1), G_getH(contentBkg) * 0.5), "ac_zzjx_abAdd.jpg", {anchorCcp=ccp(0.5, 0.5), childNum = 1, layerNum=self.layerNum, touchNum=2, callFun=abCallFun})
                if singleCfg.gid then
                    G_addSp(itemAddBg, ccp(G_getW(itemAddBg) * 0.5, G_getH(itemAddBg) * 0.5), allianceGiftVoApi:getGiftBoxIcon(singleCfg.gid), {anchorCcp=ccp(0.5, 0.5), childNum = 2, layerNum=self.layerNum, touchNum=3, callFun=abCallFun})
                end
            end
        end
        

        -- 数量标签
        local curBuyNum = vo.charge[self.sid][i][1] -- 已经购买的次数
        local curGetNum = vo.charge[self.sid][i][2] -- 奖励已经领取的次数
        local buyLimit = singleCfg.limit-- 购买次数上限
        local numLb = nil 
        if vo and vo.acCfg and vo.acCfg.version  == 1 then  --夏日至臻
            if vo and vo.version == 19 then
                numLb = G_addLb(cell, ccp(centerX, contentBkg:getPositionY() - G_getH(contentBkg) - 15), getlocal("ac_zzjx_lb1", {math.max(buyLimit - curBuyNum, 0), buyLimit}), fontSize, {anchorCcp=ccp(0.5, 1)})
            else
                numLb = G_addLb(cell, ccp(centerX, contentBkg:getPositionY() - G_getH(contentBkg) + 15), getlocal("ac_zzjx_lb1", {math.max(buyLimit - curBuyNum, 0), buyLimit}), fontSize, {anchorCcp=ccp(0.5, 1)})
            end
        elseif vo and vo.acCfg and vo.acCfg.version  == 2 then
            numLb = G_addLb(cell, ccp(centerX, contentBkg:getPositionY() - G_getH(contentBkg) - 15), getlocal("ac_zzjx_lb1", {math.max(buyLimit - curBuyNum, 0), buyLimit}), fontSize, {anchorCcp=ccp(0.5, 1)})
        end
        -- 按钮
        local six=self:getPayData()
        local moneyNum=G_getMoney_ac(six)
        local getGoldNum=G_getGold_ac(six)
        local canGetAward = (curBuyNum > 0 and curGetNum < curBuyNum) or (six == 0 and curGetNum < curBuyNum)
        local function clkHandler()
            local six=self:getPayData()
            if canGetAward then -- 买完了并且可领取奖励
                local function getFunc()
                    local function realSwitchSubTab(fn, data)
                        local ret, sData = base:checkServerData(data)
                        if ret == true and sData.data.zzjx then
                            acZzjxVoApi:updateData(sData.data.zzjx)
                            FormatItem2(sData.data.zzjx.reward, true ,true)
        
                            G_dadian2("ac_zzjx_get_"..self.sid.."_"..i, 1) -- 领奖打点
                            self.sidTb[self.sid][i]={}
                            self:updateUI()
                        end
                    end
                    socketHelper:zzjx_get(self.sid, i, realSwitchSubTab) -- 选择奖励tb  第几个档位  第几组奖励
                end
                
                local needChooseNum = cfg.chargeList[self.sid][i].choiceNum
                local hasLeft = false
                for j = 1, #self.sidTb[self.sid][i] do
                    if self.sidTb[self.sid][i][j] == 0 then
                        hasLeft = true
                    end
                end
                if hasLeft then -- 没选够数量
                    smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("ac_zzjx_lb4",{needChooseNum}),30)
                else
                    smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getFunc,getlocal("dialog_title_prompt"),getlocal("ac_zzjx_lb2"),nil,self.layerNum+1,nil,nil,nil,getlocal("confirm"),getlocal("cancel"))
                end
            elseif curBuyNum < buyLimit then -- 买礼包
                local parStr=(zgmatchCfg.zzjx+six-1).."_"..self.sid.."_"..i
                if G_curPlatName()=="0" then
                    ------- 直购测试接口 --------
                    local function callBack()
                        G_closeAllCommonDialog()
                    end

                    acZzjxVoApi:zgTest(parStr, callBack)
                    ----- 直购测试接口 --------
                else
                    G_goZeroPay(six,parStr,self.layerNum)
                    G_closeAllCommonDialog()
                end
            end
        end
        local payCfg=G_getPayCfg("platCfgStoreCfg")
        local mType=payCfg.moneyType[GetMoneyName()]
        local btnStr=getlocal("ac_dybjj_lb1",{moneyNum,mType})
        if six == 0 then
            btnStr=getlocal("daily_lotto_tip_2")
        elseif canGetAward then -- 领取
            btnStr=getlocal("ac_anniversary2_btn_get")
        elseif curBuyNum >= buyLimit and curGetNum >= curBuyNum then -- 都领完了
            btnStr=getlocal("ac_anniversary2_btn_got")
        end
        local btn = nil
        if vo and vo.acCfg and vo.acCfg.version  == 1 then  --夏日至臻
            local btnPic, btnPicDown = "ac_common_btn3.png", "ac_common_btn4.png"
            if vo.version == 19 then
                btnPic, btnPicDown = "newUI_btn8.png", "newUI_btn8.png"
            end
            btn = G_addBtn(cell, self.layerNum, ccp(centerX, numLb:getPositionY() - G_getH(numLb) - 10), btnStr, btnPic, btnPicDown, clkHandler,{anchorCcp=ccp(0.5,1)})
        elseif  vo and vo.acCfg and vo.acCfg.version  == 2 then
            btn = G_addBtn(cell, self.layerNum, ccp(centerX, numLb:getPositionY() - G_getH(numLb) - 50), btnStr, "BtnRecharge.png", "BtnRecharge_Down.png", clkHandler,{anchorCcp=ccp(0.5,1)})
        end
        btn:setEnabled((curBuyNum < buyLimit) or canGetAward)

        -- 可获得的钻石数量
        if tonumber(getGoldNum)>0 and (vo and vo.acCfg and vo.acCfg.version  == 1) then --夏日至臻
            local gemLb=G_addLb(cell, ccp(50, numLb:getPositionY() - G_getH(numLb) - 40), getlocal("ac_zglb_lb9",{getGoldNum}), G_getLS(22,18), {anchorCcp=ccp(0,0.5)})
            local addSpCcp=ccp(gemLb:getPositionX()+gemLb:getContentSize().width, gemLb:getPositionY())
            G_addSp(cell, addSpCcp, "IconGold.png", {anchorCcp=ccp(0,0.5), scale=1})
        end
    end

end

-- 选择大奖的弹板 sid 第几个页签   group 第几组   posId 第几个位置
function acZzjxDialog:showRewardSelectDialog(sid, group, posId)
    local function sureFun(tag)
        if tag == nil then
            do return end
        end
        
        local function realSwitchSubTab(fn,data)
            local ret,sData=base:checkServerData(data)
            if ret==true and sData.data.zzjx then
                acZzjxVoApi:updateData(sData.data.zzjx)
                self:updateUI()
            end
        end

        socketHelper:zzjx_set(sid, group, posId, tag, realSwitchSubTab)
    end
    local sd=acZzjxRewardSelectDialog:new()
    sd:init(self.layerNum+1, CCSizeMake(540, 750), sid, group, posId, self.sidTb[sid][group][posId], sureFun)
end

function acZzjxDialog:getPayData()
    local vo=acZzjxVoApi:getAcVo()
    local cfg=vo.acCfg
    local payIdx=1
    for k,v in pairs(cfg.chargeList) do
        if k==self.sid then
            payIdx=cfg.chargeList[k][1].price
        end
    end
    return payIdx
end

function acZzjxDialog:updateUI()
    if self.refreshCallFunc then
        self.refreshCallFunc()
    end

    local vo = acZzjxVoApi:getAcVo()
    local cfg = vo.acCfg
    if self.tv then
        self.tv:reloadData()
    end
end

function acZzjxDialog:dispose()

    G_rp("public/newYearImages_2021/newYearImages_2021")
    G_rp("public/acWyjz/acWyjz")
    G_rp("public/acZzjx/acZzjx")
    G_rp("public/achhjj")
    G_rp("public/allianceGiftImages/allianceGiftImages")


    self.layerNum = nil
    self.sid = nil
    self.sidTb = nil
    self.redPointTb = nil
    self.tv = nil
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer=nil
    end
    if self.refreshCallFunc then
        self.refreshCallFunc()
    end
    self = nil
    
end
