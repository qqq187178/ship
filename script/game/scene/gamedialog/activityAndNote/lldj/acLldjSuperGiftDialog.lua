--[[
	特惠礼包
]]

acLldjSuperGiftDialog = commonDialog:new()
function acLldjSuperGiftDialog:new()
    local nc = {
    }
    setmetatable(nc, self)
    self.__index = self
    
    return nc
end

function acLldjSuperGiftDialog:initTableView()
    G_ap("public/acZzjx/acZzjx")
    G_ap("public/newYearImages_2021/newYearImages_2021")
    
    local openedTb = acLldjVoApi:getCurrentSysOpened() --已开放生效的系统
    for k, v in pairs(openedTb) do
        if v == true then
            if k == "minister" then
                G_ap("public/heroMinister",1)
            end
        end
    end

    --刷新页面
    self.refreshPageLis = function( eventKey, shopCfg )
        --刷新下排行榜
        self.isNeedRefresh = true
        self:initMain(shopCfg)
    end
    eventDispatcher:addEventListener("lldj.super.refresh", self.refreshPageLis)  

    self.closeLis = handler(self, self.close)
    eventDispatcher:addEventListener("lldj.page.close", self.closeLis)   

    self:initMain()       
end

-- function acLldjSuperGiftDialog:close()
--     eventDispatcher:dispatchEvent("lldj.task.refresh", nil) --任务页面
--     self.super.close()
-- end

function acLldjSuperGiftDialog:dispose()
     eventDispatcher:dispatchEvent("lldj.main.refresh", nil)
    eventDispatcher:removeEventListener("lldj.super.refresh", self.refreshPageLis)
    eventDispatcher:removeEventListener("lldj.page.close", self.closeLis)

    G_rp("public/acZzjx/acZzjx")
    G_rp("public/newYearImages_2021/newYearImages_2021")

    local openedTb = acLldjVoApi:getCurrentSysOpened() --已开放生效的系统
    for k, v in pairs(openedTb) do
        if v == true then
            if k == "minister" then
                G_rp("public/heroMinister",1)
            end
        end
    end
end

function acLldjSuperGiftDialog:initMain(shopCfg)
    self.panelLineBg:setVisible(false)

    self.bgSize=CCSizeMake(G_SW,G_SH)
    self.voApi = acLldjVoApi
    

    --首次进入的标记
    local uid = playerVoApi:getUid()
    local firstKey = "lldj_first" .. uid        
    CCUserDefault:sharedUserDefault():setIntegerForKey(firstKey,1)
    --切换主题
    local zhutiId =  self.voApi:getVo():getCurrentTheme()
    local zhutiKey = "lldj_zhuti" .. uid
    CCUserDefault:sharedUserDefault():setIntegerForKey(zhutiKey,zhutiId)

    CCUserDefault:sharedUserDefault():flush()  

    if shopCfg then
        self.shopCfg=shopCfg
    else
        self.shopCfg = self.voApi:getVo():getSuperGift() or {}
    end
    
    self.shopData = self.voApi:getVo():getShopData()
    --页面自定义UI放在 self.panel 上
    if self.panel and not tolua.isnull(self.panel) then
        self.panel:removeFromParentAndCleanup(true)
    end
    self.panel = CCNode:create()
    self.panel:setAnchorPoint(ccp(0.5, 0))
    self.panel:setContentSize(CCSizeMake(G_SW,G_SH))
    self.panel:setPosition( self.bgSize.width * 0.5, 0 )
    self.bgLayer:addChild(self.panel)

    local posY = self.bgSize.height - 80
    --创建页签
    self.tabClickMap = {} --记录点哪个按钮了

    local tableCellAtIndex = function(cell, cSize, idx, cellCount)
        local index = idx + 1
        local info = self.shopCfg[index]
        local btnPic = "acLldj_tabBtn2.png"
        local fColor = ccc3(93, 107, 113)
        if self.tabClickMap[index] then --选中
            btnPic = "ac_zzjx2_tabBtn_down.png"
            fColor = ccc3(255, 243, 205)
        end

        local btn = G_addSp(cell,ccp(cSize.width * 0.5, cSize.height * 0.5),btnPic, 
                { anchorCcp = ccp(0.5, 0.5), layerNum = self.layerNum, callFun = function()
                    if not G_checkClickEnable() then
                        do return end
                    else
                        base.setWaitTime = G_getCurDeviceMillTime()
                    end
                    PlayEffect(audioCfg.mouseClick)

                    self:onClickTab(index)
                end} )

        
        local payStr,isPay,costNum=acLldjVoApi:getBtnPrice(info) 
        if isPay==false then
            local bw=G_getW(btn)
            local by=G_getH(btn)*0.5
            G_addSp(btn, ccp(bw*0.5-20, by), "IconGold.png", {anchorCcp=ccp(1,0.5), childNum=1})
            G_addLb(btn, ccp(bw*0.5-15, by), payStr, 22, {anchorCcp=ccp(0,0.5), childNum=2})
        else
            G_addLb(btn, ccp(G_getW(btn)* 0.5, G_getH(btn) * 0.5),payStr, 22, { fColor = fColor, anchorCcp = ccp(0.5, 0.5)})
        end
    end

    self.startY = posY - 62

    --创建列表
    local cellNum = #self.shopCfg
    local tvWidth = self.bgSize.width
    local tvHeight = 62
    local tvSize = CCSizeMake(tvWidth, tvHeight)
    local cellSize = CCSizeMake(124, 62)
    self.maxTvWidth = cellSize.width * cellNum
    self.btntv = G_createTableView(tvSize, cellNum, cellSize , tableCellAtIndex, true)
    self.btntv:setAnchorPoint(ccp(0, 0))
    self.btntv:setPosition(0, self.startY)
    self.btntv:setMaxDisToBottomOrTop(0)
    self.btntv:setTableViewTouchPriority(-(self.layerNum - 1) * 20 - 4)
    self.panel:addChild(self.btntv,9)   

    local tabIdx = self.selectTabIdx or 1
    self:onClickTab(tabIdx)
end

function acLldjSuperGiftDialog:onClickTab(tabIdx)
    if self.btntv and not tolua.isnull(self.btntv) then 
        if not self.isNeedRefresh and self.selectTabIdx and self.selectTabIdx == tabIdx then
            --这次选择与上次一样
            return
        end
        self.rechargeId = nil
        self.tabClickMap = {}
        self.tabClickMap[tabIdx] = true
        self.isNeedRefresh = false
        self.selectTabIdx = tabIdx
        --刷新按钮
        local recordPoint=self.btntv:getRecordPoint()
        if recordPoint.x > 0 then 
            recordPoint.x = 0
        end
        if recordPoint.x < ( -1 * self.maxTvWidth) then 
            recordPoint.x = -1 * self.maxTvWidth
        end
        self.btntv:reloadData()
        self.btntv:recoverToRecordPoint(recordPoint)

        if self.showPage and not tolua.isnull(self.showPage) then
            self.showPage:removeFromParentAndCleanup(true)
        end
        self.showPage = self:refreshPage(tabIdx)
    end
end

--更新页面
function acLldjSuperGiftDialog:refreshPage(idx)
    local zgrTb=acLldjVoApi:getZgr()
    local preItemTb=nil
    local preIdx=nil
    local preItemTb2=nil
    for k,v in pairs(zgrTb) do
        if v[1]==idx then
            preIdx=k
            preItemTb=FormatItem(v[2])
            preItemTb2=v[2]
        end
    end
    
    local info = self.shopCfg[idx]
    local posY = self.startY
    local centerX = self.bgSize.width * 0.5


    local page = CCNode:create()
    page:setAnchorPoint(ccp(0.5, 0))
    page:setContentSize(CCSizeMake(self.bgSize.width, posY))
    page:setPosition( centerX, 0  )
    self.panel:addChild(page,9)
    --banner
    local bannerSp = G_addSp_noPlist(page, "public/lldj/lldj_gift_banner.jpg", ccp(centerX, posY), {anchorCcp=ccp(0.5,1)})
    
    --倒计时背景
    local timeBg = G_addScale9Sp(bannerSp, ccp(0, G_getH(bannerSp)), "BlackAlphaBg.png", CCRect(3, 3, 1, 1), 
            CCSizeMake(G_getW(bannerSp), 50) ,{opacity = 120, anchorCcp=ccp(0, 1)} )
    --倒计时
    self.leftTime = G_addLb(timeBg, ccp( G_getW(timeBg) * 0.5, G_getH(timeBg) * 0.5),
                "", G_getLS(22, 17),{ anchorCcp = ccp(0.5, 0.5)})      
    self:refreshTime()
    --提示
    local function showRuleInfo()
        G_showInfoTips(self.layerNum, 4, "lldj_super_i_")
    end
    G_createBotton(bannerSp,ccp( G_getW(bannerSp) - 30, G_getH(bannerSp) - 80 ),nil,"new_info_btn.png","new_info_btn.png","new_info_btn.png",showRuleInfo, 
                        1, -(self.layerNum - 1) * 20 - 5, 10, nil, ccp(1, 1))

    G_addSp(self.panel, ccp(G_SW*0.5, 0), "ac_zzjx_contentBg_v1.jpg", {anchorCcp=ccp(0.5, 0), childNum = 1})

    --折扣图标 
    if info.tj then 
        local lbBkg=G_addSp(bannerSp, ccp(G_SW-10, G_getH(bannerSp) * 0.5 + 40), "acLldj_gift_lbBkg.png", {anchorCcp=ccp(1, 0), childNum = 1})
        G_addSp(lbBkg, ccp(10, G_getH(lbBkg) * 0.5), "lldj_super_gift_icon.png",{ anchorCcp=ccp(0.5, 0.5), scale=0.7})
        G_addWrapLb(lbBkg, ccp(50, G_getH(lbBkg) * 0.5), getlocal("lldj_superGift_sale"), G_getLS(26, 20), G_getW(lbBkg)-50, {lbType = "left", bold = true, anchorCcp = ccp(0, 0.5)} )
        --获取条件
        local lbPosY = G_getPy(lbBkg) - 10
        local desKey = "lldj_superGift_" .. info.tj
        local saleLbStr2 = getlocal(desKey, { info.value })
        if info.tj == "sc" then 
            local showStr = (info.win or 0) .. "/" .. info.value
            saleLbStr2 = getlocal(desKey, { showStr })
        end

        G_addWrapLb(bannerSp, ccp(G_getW(bannerSp) - 10,lbPosY ), saleLbStr2, G_getLS(22, 18),G_getW(bannerSp) * 0.8, {lbType = "right", bold = true, anchorCcp = ccp(1, 1)} )

        --激活标志
        if info.isActive then 
            local btnShowStr = getlocal("serverwarteam_activated")
            G_addLb(bannerSp, ccp(G_getW(bannerSp)-25,lbPosY-50 ), getlocal("serverwarteam_activated"), G_getLS(22, 18),{ anchorCcp = ccp(1, 0.5), fColor=G_ColorEquipGreen})  
        end
    else 
        -- G_addWrapLb(bannerSp, ccp(G_getW(bannerSp) * 0.5 + 30 , G_getH(bannerSp) * 0.5 + 35), getlocal("lldj_superGift_no"), G_getLS(25, 20),
        --     G_getW(bannerSp) * 0.4, {lbType = "left", fColor = ccc3(240,241,210), bold = true, anchorCcp = ccp(0, 0.5)} )
    end





    local centerBg = G_addSp(page, ccp(G_SW*0.5, G_SH-600), "ac_zzjx_v1_itemBg.png", {anchorCcp=ccp(0.5, 1), childNum = 2})
    --一行描述
    G_addWrapLb(centerBg, ccp(G_getW(centerBg) * 0.5, G_getH(centerBg)+5 ), getlocal("lldj_superGift_des"), G_getLS(20, 18),G_getW(bannerSp) * 0.9, {lbType = "center", anchorCcp = ccp(0.5, 0)} )

    --选择的背景
    local bgPos = ccp(centerX, self.bgSize.height * 0.5 + 40 )
    -- 标题
    local titleBg = G_addSp(centerBg, ccp(G_getW(centerBg)*0.5, G_getH(centerBg)-8), "ac_zzjx_titleBg_v1.png", {anchorCcp=ccp(0.5, 1), childNum = 3})
    local titleLb = G_addLb(titleBg, ccp(G_getW(titleBg) * 0.5, G_getH(titleBg) * 0.5), getlocal("lldj_superGift_title"), G_getLS(20,18), {anchorCcp=ccp(0.5,0.5)})
    
    --创建选择列表
    local cenBgCenterX = G_getW(centerBg) * 0.5
    local posXMap = {}
    posXMap[1] = { cenBgCenterX  }
    posXMap[2] = { cenBgCenterX - 100, cenBgCenterX + 100}
    posXMap[3] = {cenBgCenterX - 150, cenBgCenterX, cenBgCenterX + 150}
    posXMap[4] = {cenBgCenterX - 200, cenBgCenterX - 50, cenBgCenterX + 50, cenBgCenterX + 200}
    local posY = G_getH(centerBg) * 0.5
    local iconSize = 80
    local selectNum = #info.select
    local posXM = posXMap[selectNum]

    local curSelectNum=0
    local selTb={}
    for key, seInfo in ipairs(info.select) do
        local posX = posXM[key]
        local function openSelectGiftDialog()
            -- if #seInfo.rewardlist == 1 then   return  end --只有一个就默认显示
            if preItemTb then return end

            if not G_checkClickEnable() then
                do return end
            else
                base.setWaitTime = G_getCurDeviceMillTime()
            end
            PlayEffect(audioCfg.mouseClick)

            --打开选择界面
            acLldjVoApi:openSelectGift(self.layerNum + 1,seInfo, self.shopCfg)
        end
        --选择按钮
        local btn = G_addScale9Sp(centerBg, ccp(posX, posY), "acLldj_gift_iconBkg.png", 
                    CCRect(4, 4, 1, 1), CCSizeMake(141,124) ,{anchorCcp=ccp(0.5, 0.5)})
        G_addBtn(btn, self.layerNum, ccp(0,0), payStr, "acLldj_gift_iconBkg.png", "acLldj_gift_iconBkg.png", openSelectGiftDialog, {anchorCcp=ccp(0,0)})

        if preItemTb then
            seInfo.showItem=preItemTb[key]
        end

        if seInfo.showItem then --有选中的
            curSelectNum=curSelectNum+1
            local icon=G_addItem(btn, self.layerNum, G_getC(btn), iconSize, seInfo.showItem, {anchorCcp=ccp(0.5,0.5),isShowNum=true,touchNum=2})

            G_addSp(btn, ccp(G_getW(btn)-2, G_getH(btn)-2), "ac_zzjx_btnRefresh.png",{anchorCcp=ccp(1, 1)})
            table.insert(selTb, seInfo.showItem.index)
        end
    end

    
    local payStr,isPay,costNum=acLldjVoApi:getBtnPrice(info) 

    local function onClickBtn()
        local themeInfo = acLldjVoApi:getCurrentTheme()
        local selectThemeIdx = themeInfo.selectThemeIdx
        local curSelectIdx=self.selectTabIdx
        local isActive = self.shopCfg[curSelectIdx].isActive

        if isPay then
            local parStr=(zgmatchCfg.lldj+costNum-1).."_"..selectThemeIdx.."_"..curSelectIdx.."_"..(isActive and "1" or "0").."_"
            for k,v in pairs(selTb) do
                if k==#selTb then
                    parStr=parStr..v
                else
                    parStr=parStr..v.."-"
                end
            end
            print("==================="..parStr)
            if G_curPlatName()=="0" then
                ------- 直购测试接口 --------
                G_testPay(parStr)
                ----- 直购测试接口 --------
            else
                G_gotoPay(costNum,parStr,self.layerNum)
                G_closeAllCommonDialog()
            end
            self:close()
        else
            local function buyFun()
                local function sendRequestCallBack(fn,data)
                    local ret,sData=base:checkServerData(data)
                    if ret==true then
                        acLldjVoApi:getVo():refreshData(sData.data.experi)
                        --加上奖励
                        if sData.data and sData.data.reward then
                            FormatItem2(sData.data.reward, true, true)
                        end            

                        eventDispatcher:dispatchEvent("lldj.super.refresh", nil) --特惠礼包
                    end
                end
                socketHelper:lldj_buyGift(selectThemeIdx,curSelectIdx,isActive, selTb, costNum, sendRequestCallBack)
            end
            local function gotoChargeFun()
                self:close()
                G_goToDialog("gb",self.layerNum,true)
            end
            if playerVoApi:getGems()<costNum then
                smallDialog:initSureAndCancle("PanelHeaderPopup.png", CCSizeMake(550, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), gotoChargeFun, getlocal("dialog_title_prompt"), getlocal("ac_xrqd_lab24",{costNum}), nil, self.layerNum + 1)
            else
                buyFun()
            end
        end
    end

    local function drawRewardFun()
        local function sendRequestCallBack(fn,data)
            local ret,sData=base:checkServerData(data)
            if ret==true then
                acLldjVoApi:getVo():refreshData(sData.data.experi)
                FormatItem2(preItemTb2, true, true)
                self.isNeedRefresh = true
                self:initMain(shopCfg)
            end
        end
        socketHelper:experi_getzgr(preIdx, sendRequestCallBack)
    end

    if preItemTb then
        G_addBtn(centerBg, self.layerNum, ccp(centerX, G_is5x(-120, -100)), getlocal("play_lottery"), "acLldj_gift_btn.png", "acLldj_gift_btn.png", drawRewardFun, {anchorCcp=ccp(0.5,0), touchNum=5, childNum=20})
    end
    local buyBtn=G_addBtn(centerBg, self.layerNum, ccp(centerX, G_is5x(-120, -100)), "", "acLldj_gift_btn.png", "acLldj_gift_btn.png", onClickBtn, {anchorCcp=ccp(0.5,0)})
    self.btnBuy = buyBtn
    self.btnStr = payStr
    --当前购买次数/总次数
    local desStr = getlocal("lldj_superGift_des2", {info.buyNum, info.max} )
    G_addWrapLb(centerBg, ccp(centerX , G_is5x(-35, -15)), desStr, 20, G_SW-20, {lbType = "center", anchorCcp = ccp(0.5, 1)} )

    local bw=G_getW(buyBtn)
    local by=G_getH(buyBtn)*0.5
    if isPay==false then
        G_addSp(buyBtn, ccp(bw*0.5-20, by), "IconGold.png", {anchorCcp=ccp(1,0.5), childNum=1})
        G_addLb(buyBtn, ccp(bw*0.5-15, by), payStr, 22, {anchorCcp=ccp(0,0.5), childNum=2})
    else
        G_addLb(buyBtn, ccp(bw*0.5, by),payStr, 22, { fColor = fColor, anchorCcp = ccp(0.5, 0.5)})
    end

    if curSelectNum<selectNum or info.status == 0 or info.status == 4 or info.status == 5 then -- 0没激活不可以买 --4折扣和普通都买满了
        buyBtn:setEnabled(false)
    end

    return page
end

--任务的倒计时
function acLldjSuperGiftDialog:refreshTime()
    if self.leftTime and not tolua.isnull(self.leftTime) then
        --排行榜倒计时
        local timeStr = self.voApi:getVo():getSuperGiftTime()
        self.leftTime:setString(timeStr)
    end
end


function acLldjSuperGiftDialog:checkPurchaseCooling(rechargeId)
    if self.btnBuy and not tolua.isnull(self.btnBuy) then 
        local rid = tostring(rechargeId)
        local btnLb = tolua.cast(self.btnBuy:getChildByTag(101), "CCLabelTTF")
        if btnLb then
            local purchaseCT = G_getMoneyPurchaseCT("LldjSuperGift", rid)
            if base.serverTime < purchaseCT then
                btnLb:setString(GetTimeStr(purchaseCT - base.serverTime))
                self.btnBuy:setEnabled(false)
                --冷却中
            else
                btnLb:setString(self.btnStr)
                self.btnBuy:setEnabled(true)
                --结束
                self.rechargeId = nil
            end
        end
    end
end

function acLldjSuperGiftDialog:tick()
    if self and self.rechargeId then
        self:checkPurchaseCooling(self.rechargeId)
    end

    self:refreshTime()
end

return acLldjSuperGiftDialog