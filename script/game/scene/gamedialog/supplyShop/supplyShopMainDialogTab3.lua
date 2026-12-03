-- 火线补给 第3页（火线补给商店）
supplyShopMainDialogTab3=commonDialog:new()

function supplyShopMainDialogTab3:new()
    local nc={}
    setmetatable(nc, self)
    self.__index=self

    return nc
end 

function supplyShopMainDialogTab3:init(layerNum,parent)
    self.bgLayer=CCLayer:create()
    self.layerNum=layerNum
    self.parent=parent

    self.nextRT=supplyShopVoApi:getNextRefreshTime()

    -- banner
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    local topBg = CCSprite:create("public/supplyShop/supplyShop_banner.jpg")
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    G_ap("public/acXsdh/acXsdh")
    topBg:setAnchorPoint(ccp(0.5, 1))
    topBg:setPosition(G_VisibleSizeWidth/2, G_SH-80)
    self.bgLayer:addChild(topBg,2)
    local topW = G_getW(topBg)
    local topH = G_getH(topBg)

    self.topBg = topBg

    -- 防止点穿
    local function nilFunc()
    end
    local touchBlock = G_addScale9Sp(self.bgLayer, ccp(0, topBg:getPositionY() - topH), "BlackAlphaBg.png", CCRect(10,10,1,1), CCSizeMake(G_SW, G_SH), {anchorCcp=ccp(0, 0), childNum=1, touchNum=4, layerNum=self.layerNum, callFun=nilFunc, opacity=0})

    -- i
    local tb = {paramTb = {}, anchorCcp = ccp(1, 0.5)}
    local infoItem,infoMenu = G_addInfoBtn(topBg, self.layerNum, ccp(topW - 15, topH-105), 4, "supplyShop_info",tb)

    -- 刷新倒计时
    local timeStr = ""
    self.leftTimeLb = G_addLb(topBg, ccp(topW - 19, topH-215), timeStr, G_getLS(20, 18), {anchorCcp=ccp(1, 0.5)})


    self:initTableView()

    self:refreshFun()

    return self.bgLayer
end

function supplyShopMainDialogTab3:initTableView()
    local refreshTimes = supplyShopVoApi:getRefreshTimes() -- 已经刷新的次数
    local refreshCostCfg = supplyShopVoApi:getRefreshCostCfg()
    local refreshLimit = #refreshCostCfg -- 刷新次数上限
    local leftRefreshTime = 0
    local centerX = G_SW/2
    local costGem = supplyShopVoApi:getCostGem() -- 下次刷新需要的钻石数

     -- 添加兑换活动入口
    if self:checkXsdhOpen() == true then -- 判断活动开启
        --判断是否达到限制等级
        local vo = acXsdhVoApi:getAcVo()
        local cfg = vo.acCfg
        if cfg.levelLimit <= playerVoApi:getPlayerLevel() then
            local function enterCallBack()
                require "luascript/script/game/scene/gamedialog/activityAndNote/acXsdhSmallDialog"
                local sDialog = acXsdhSmallDialog:new()
                sDialog:init(self.layerNum + 1)
            end
            -- -- 拿一下数据
            -- local function realSwitchSubTab(fn, data)
            --     local ret, sData = base:checkServerData(data)
            --     if ret==true and sData.data.xsdh then
            --         acXsdhVoApi:updataData(sData.data.xsdh)
            --     end
            -- end
            --socketHelper:xsdh_refresh(realSwitchSubTab)
            self.enterBtn = G_addBtn(self.bgLayer, self.layerNum, ccp(70, G_SH-250) , "", "ac_xsdh_box_enter.png", "ac_xsdh_box_enter.png", enterCallBack, {anchorCcp=ccp(0.5,0.5), childNum=2,touchNum = 7})
            local namebg = G_addSp(self.enterBtn, ccp(self.enterBtn:getContentSize(). width/ 2,15), "ac_xsdh_lb_bg.png", {anchorCcp=ccp(0.5,0.5), childNum=2, layerNum = self.layerNum})
            G_addWrapLb(namebg, ccp(namebg:getContentSize().width/2, namebg:getContentSize().height/2), getlocal("ac_xsdh_shop_title"), G_getLS(20, 16), 100, {anchorCcp=ccp(0.5,0.5), childNum=2, lbType="center"})
        end
    end

    local btnStr = getlocal("dailyTaskFlush")
    local btnEnabled = true
    if refreshTimes then
        leftRefreshTime = math.max(0, refreshLimit - refreshTimes)
        if refreshTimes <= 0 then
            btnStr = getlocal("daily_lotto_tip_2")
        else
            btnStr = getlocal("dailyTaskFlush")
            if refreshTimes >= refreshLimit then
                btnEnabled = false
            end
        end
    end


    -- 刷新需要消耗的钻石数量及图标
    local goldY = 125
    local goldSp = G_addSp(self.bgLayer, ccp(centerX, goldY), "IconGold.png", {anchorCcp=ccp(1, 0.5), scale=1})
    local goldNumLb = G_addLb(self.bgLayer, ccp(centerX + 5, goldY), "", G_getLS(20, 18), {anchorCcp=ccp(0, 0.5)})
    if costGem > 0 then
        goldSp:setVisible(true)
        goldNumLb:setString(costGem)
    else
        goldSp:setVisible(false)
        goldNumLb:setString("")
    end
    self.goldSp = goldSp
    self.goldNumLb = goldNumLb
    
    -- 刷新按钮
    local function refresh()
        if G_checkClickEnable() == false then
            do return end
        else
            base.setWaitTime = G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        local cost = supplyShopVoApi:getCostGem()

        local function callBack()
            if self:checkCanRefresh() == true then
                self:updateUI()
            end
        end

        local function callFun()
            supplyShopVoApi:refreshShopItem(cost, callBack)
        end
        if cost > 0 then
            G_checkGem(cost,getlocal("championshipWar_second_tip_des",{cost}),self.layerNum,callFun)
        else
            callFun()
        end
    end
    local btnItem,btnMenu=G_addBtn(self.bgLayer, self.layerNum, ccp(centerX, 40), btnStr, "BtnRechargeSmall.png", "BtnRechargeSmall_Down.png", refresh, {touchNum=5, anchorCcp=ccp(0.5, 0), lbTag=1000})
    btnItem:setEnabled(btnEnabled)
    self.btnRefresh = btnItem
    self.btnRefreshLb = tolua.cast(btnItem:getChildByTag(1000),"CCLabelTTF")

    -- 剩余刷新次数
    local leftNumLb = G_addLb(self.bgLayer, ccp(centerX + 5, btnMenu:getPositionY() - 5), getlocal("alien_shop_buy_refresh_times", {leftRefreshTime.."/"..refreshLimit}), G_getLS(20, 18), {anchorCcp=ccp(0.5, 1), fColor=ccc3(231, 134, 128)})
    self.leftNumLb = leftNumLb

    local shopData = supplyShopVoApi:getShopItemInfo() -- 商品信息

    -- tv
    local tvY = goldY + G_getH(goldSp)/2 + 5
    local tvH = self.topBg:getPositionY() - G_getH(self.topBg) - 5 - tvY

    self:refreshCoinInfo(tvY+tvH)

    local shopGroupLen = SizeOfTable(shopData)
    self.tvW = G_SW

    local function callBack(...)
        return self:eventHandler(...)
    end
    local hd = LuaEventHandler:createHandler(callBack)
    self.tvShop = LuaCCTableView:createWithEventHandler(hd, CCSizeMake(self.tvW, tvH), nil)
    self.tvShop:setTableViewTouchPriority(-(self.layerNum - 1) * 20 - 3)
    self.tvShop:setAnchorPoint(ccp(0, 0))
    self.tvShop:setPosition(ccp(0, tvY))
    self.tvShop:setMaxDisToBottomOrTop(120)
    self.bgLayer:addChild(self.tvShop, 1)

    -- 没商品的提示
    local noDataLb = G_addLb(self.bgLayer, ccp(G_SW/2, tvY + tvH/2), getlocal("serverWarLocal_noData"), G_getLS(20, 18), {anchorCcp=ccp(0.5, 0.5), childNum=1})
    self.noDataLb = noDataLb
    self.noDataLb:setVisible(shopGroupLen <= 0)


    -- 防止点穿
    local function nilFunc()
    end
    local touchBlock = G_addScale9Sp(self.bgLayer, ccp(0, tvY), "BlackAlphaBg.png", CCRect(10,10,1,1), CCSizeMake(G_SW, tvY), {anchorCcp=ccp(0, 1), childNum=1, touchNum=4, layerNum=self.layerNum, callFun=nilFunc, opacity=0})
end

-- 判断限时兑换是不是开启了
function supplyShopMainDialogTab3:checkXsdhOpen()
    local isOpen = false
    local vo = activityVoApi:getActivityVo("xsdh")
    if (vo and activityVoApi:isStart(vo) == true and vo.acCfg.levelLimit <= playerVoApi:getPlayerLevel()) then -- 判断活动开启
        isOpen = true
    end
    return isOpen
end


function supplyShopMainDialogTab3:eventHandler(handler,fn,idx,cel)
    if fn=="numberOfCellsInTableView" then
        if self:checkXsdhOpen() == true then -- 判断活动开启
            local vo = acXsdhVoApi:getAcVo()
            local cfg = vo.acCfg
            return self:getCellNum() + math.ceil(cfg.nums/4) + 2
        else
            return self:getCellNum()
        end
    elseif fn=="tableCellSizeForIndex" then
        local cellHeight = 190
        if self:checkXsdhOpen() == true then -- 判断活动开启
            local vo = acXsdhVoApi:getAcVo()
            local cfg = vo.acCfg
            if idx == 0 or idx == math.ceil(cfg.nums/4) + 1 then
                cellHeight = 60
            end
        end
        return CCSizeMake(G_VisibleSizeWidth,cellHeight)
    elseif fn=="tableCellAtIndex" then
        local cell=CCTableViewCell:new()
        cell:autorelease()

        if self:checkXsdhOpen() == true then -- 判断活动开启
            local vo = acXsdhVoApi:getAcVo()
            local cfg = vo.acCfg
            if idx == 0 then
                local cellSp = CCSprite:createWithSpriteFrameName("ac_xsdh_titlebg.png")
                cellSp:setAnchorPoint(ccp(0.5, 0.5))
                cellSp:setPosition(G_VisibleSizeWidth /2 , 40)
                cell:addChild(cellSp)
        
                local cellsinge = CCSprite:createWithSpriteFrameName("ac_xsdh_titleicon.png")
                cellsinge:setAnchorPoint(ccp(0.5, 0.5))
                cellsinge:setPosition(cellSp:getContentSize().width /2 , cellSp:getContentSize().height/2)
                cellSp:addChild(cellsinge)
                local titleLb = G_addLb(cellSp, ccp(cellSp:getContentSize().width /2 - 80 , cellSp:getContentSize().height/2), getlocal("ac_xsdh__small_title1"), G_getLS(22,16))
                titleLb:setDimensions(CCSizeMake(160,0))
                local time = vo.et - base.serverTime
                local timeStr = GetTimeStrWithMinUnit(time)
                if time < 0 then
                    timeStr = getlocal("serverwarteam_all_end")
                end

                self.acEndLb = G_addLb(cell, ccp(G_VisibleSizeWidth /2 - 40 , 10), timeStr, G_getLS(18,16))
                self.acEndLb:setColor(ccc3(249, 78, 65))
            elseif idx == math.ceil(cfg.nums/4) + 1 then
                local cellSp = CCSprite:createWithSpriteFrameName("ac_xsdh_titlebg.png")
                cellSp:setAnchorPoint(ccp(0.5, 0.5))
                cellSp:setPosition(G_VisibleSizeWidth /2 , 30)
                cell:addChild(cellSp)
        
                local cellsinge = CCSprite:createWithSpriteFrameName("ac_xsdh_titleicon.png")
                cellsinge:setAnchorPoint(ccp(0.5, 0.5))
                cellsinge:setPosition(cellSp:getContentSize().width /2 , cellSp:getContentSize().height/2)
                cellSp:addChild(cellsinge)
                local titleLb = G_addLb(cellSp, ccp(cellSp:getContentSize().width /2 - 80 , cellSp:getContentSize().height/2), getlocal("ac_xsdh__small_title2"), G_getLS(22,16))
                titleLb:setDimensions(CCSizeMake(160,0))
            elseif idx > 0 and math.ceil(cfg.nums/4) >= idx then
                for i = 1 , 4 do
                    if i == 1 then
                        posx = 80
                    elseif i == 2 then
                        posx = 240
                    elseif i == 3 then
                        posx =  400
                    else
                        posx = 560
                    end
                    if  (idx-1) *4  +i > cfg.nums then
                        break
                    end
                    
                    local bgsp =  G_addSp(cell, ccp(posx, 90), "ac_xsdh_itembg.png", {anchorCcp=ccp(0.5, 0.5)})


                    if vo.exc[i][3] < 1 then
                        -- 折扣背景
                        local discountType = supplyShopVoApi:getDiscountTypeByValue(vo.exc[i][3])
                        local spStr = "supplyShop_discount_"..discountType..".png"
                        local zheBg = G_addSp(bgsp, ccp(-5, G_getH(bgsp) - 15), spStr, {anchorCcp=ccp(0, 1)})

                        -- 折扣值
                        local disPer = 1 - vo.exc[i][3]
                        G_addLb(zheBg, ccp(10, G_getH(zheBg)/2), "-"..getlocal("ac_ghost_lb3", {disPer * 100}), G_getLS(20, 18), {anchorCcp=ccp(0, 0.5), childNum=1})
                    end

                    -- 添加商品 
                    local rd = FormatItem(vo.exc[i][6], nil, true)
                    local itemW1 = 80
                    local midW1 = 10
                    local sx = 60
        
                    for k,v in pairs(rd) do
                        local icon,iconScale
                        local function checkTvScroll()
                            if self.tvShop:getScrollEnable() == true and self.tvShop:getIsScrolled() == false then
                                return true
                            else
                                return false
                            end
                        end
                        icon,iconScale = G_getItemIcon(v,itemW1,true,self.layerNum,checkTvScroll)
                        icon:setTouchPriority(-(self.layerNum-1)*20-2)
                        icon:setAnchorPoint(ccp(0.5,0))
                        icon:setPosition(ccp(70,60))
                        bgsp:addChild(icon)
                        local numLb=GetTTFLabel("x"..FormatNumber(v.num),22/iconScale)
                        numLb:setAnchorPoint(ccp(1,0))
                        numLb:setTag(88)
                        numLb:setPosition(icon:getContentSize().width-5,5)
                        icon:addChild(numLb)
        
                        if v.type == "p" then
                            G_showPropDetail2(v.key,icon,nil,nil,self.layerNum,88,0)
                        end
                    end

                    local costrd = FormatItem(vo.exc[i][5], nil, true)

                    local function buyFunc()
                        if G_checkClickEnable() == false then
                            do return end
                        else
                            base.setWaitTime = G_getCurDeviceMillTime()
                        end
                        if costrd[1].key == "gems" then -- 钻石
                            local function confirmFunc()
                                local function realSwitchSubTab(fn,data)
                                    local ret,sData = base:checkServerData(data)
                                    if ret == true and sData.data.xsdh then
                                        acXsdhVoApi:updateData(sData.data.xsdh)
                                        G_dadian2("ac_xsdh_exc_"..((idx-1) *4  + i),1)
                                        FormatItem2(vo.exc[i][6], true ,true)
                                        self:updateUI()
                                    end
                                end
                                socketHelper:xsdh_exchange(realSwitchSubTab, (idx-1) *4  +i)
                            end
            
                            local costTb = {}
                            costTb["gem"] = costrd[1].num * vo.exc[i][3]
                            -- smallDialog:showBuyPropsDialogWithoutSlider(self.layerNum+1, rd[1], costTb, confirmFunc)
                            local params = {} -- newSmall的基础参数
                            params.layerNum = self.layerNum + 1
                            params.titleStr = " "
                            params.width = 540
                            params.height = 500
                            params.jpgBg = true
            
                            params.dataTb = {} -- newSmall的特殊处理参数
                            params.dataTb.selectCallBack = confirmFunc
                            params.dataTb.item = rd[1]
                            params.dataTb.btn = { pic = "newUI_btn5.png", str = getlocal("buy")}
                            params.dataTb.selectMax = 1
                            params.dataTb.selectMin = params.dataTb.selectMax > 0 and 1 or params.dataTb.selectMax
                            params.dataTb.costItem = { pic = costrd[1].pic, num = costrd[1].num, scale = 0.35}
                            G_showSelectNumNewSD(params)
                        else
                            local function callFun()
                                    local function realSwitchSubTab(fn,data)
                                        local ret,sData = base:checkServerData(data)
                                        if ret == true and sData.data.xsdh then
                                            acXsdhVoApi:updateData(sData.data.xsdh)
                                            if ret == true and sData.data.accessory then
                                                accessoryVoApi:onRefreshData(sData.data.accessory)
                                            end
                                            if ret == true and sData.data.alien then
                                                alienTechVoApi:setTechData(sData.data.alien)
                                            end

                                            if ret == true and sData.data.equip and heroEquipVoApi then
                                                heroEquipVoApi:formatData(sData.data.equip)
                                            end
                                            G_dadian2("ac_xsdh_exc_"..((idx-1) *4  + i),1)
                                            FormatItem2(vo.exc[i][6], true ,true)
                                            self:updateUI()
                                        end
                                    end
                                    socketHelper:xsdh_exchange(realSwitchSubTab, (idx-1) *4  +i)
                            end
                            smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),callFun,getlocal("dialog_title_prompt"),getlocal("supplyShop_lb2",{costrd[1].num * vo.exc[i][3], costrd[1].name}),nil,self.layerNum+1) 
                        end
                    end
        
                    local buyBtn = G_addBtn(bgsp, self.layerNum, ccp(G_getW(bgsp)/2, 0), "", "supplyShop_btn_itemBuy.png", "supplyShop_btn_itemBuy.png", buyFunc, {touchNum=2, anchorCcp=ccp(0.5, 0), childNum=1})
                    if vo.exc[i][4] >= 1 then
                        buyBtn:setEnabled(false)
                        G_addLb(buyBtn, ccp(buyBtn:getContentSize().width/2, buyBtn:getContentSize().height/2), getlocal("soldOut"), G_getLS(20, 18), {anchorCcp=ccp(0.5, 0.5), childNum=3})
                    else
                        local sp1 
                        if costrd[1].type == "u" and costrd[1].key == "gems" then
                            sp1 = G_addSp(buyBtn, ccp(60,buyBtn:getContentSize().height/2), "IconGold.png", {anchorCcp=ccp(0.5, 0.5)})
                        elseif costrd[1].type == "r" and costrd[1].key == "r1" then 
                            sp1 = G_addSp(buyBtn, ccp(60,buyBtn:getContentSize().height/2), "alien_mines1_1.png", {anchorCcp=ccp(0.5, 0.5)})
                        elseif costrd[1].type == "r" and costrd[1].key == "r2" then 
                            sp1 = G_addSp(buyBtn, ccp(60,buyBtn:getContentSize().height/2), "alien_mines2_2.png", {anchorCcp=ccp(0.5, 0.5)})
                        else
                            sp1 = G_addItem(buyBtn, self.layerNum, ccp(30,buyBtn:getContentSize().height/2), 40, costrd[1], {isNoBg=true, isShowTip = true})
                        end
                        local lb1 = G_addLb(buyBtn, ccp(sp1:getPositionX()+sp1:getContentSize().width*0.5,sp1:getPositionY()), FormatNumber(costrd[1].num * vo.exc[i][3]), 20)
                        if vo.exc[i][4] >= 1 then
                            buyBtn:setEnabled(false)
                        end
                        local num = 0
                        if costrd[1].type == "u" and costrd[1].key == "gems" then
                            num = playerVoApi:getGems()
                        elseif costrd[1].type == "r" then
                            num = alienTechVoApi:getAlienResByType(costrd[1].key)
                        elseif costrd[1].type == "f" then
                            num = heroEquipVoApi["xp_"..costrd[1].key]
                        elseif costrd[1].type == "am" then
                            num = armorMatrixVoApi:getArmorMatrixInfo().exp
                        elseif costrd[1].type == "aw" then
                            num = alienWeaponVoApi:getExp()
                        end
                        if num < costrd[1].num * vo.exc[i][3]  and vo.exc[i][4] < 1 then
                            buyBtn:setEnabled(false)
                            lb1:setColor(ccc3(249, 78 , 65))
                        end
                    end

                end
            else

                local cellH = 190

                local itemBgW = 150
                local itemW = 80
                local itemInterval = 10
                local cellIndex = idx + 1
                if self:checkXsdhOpen() == true then -- 判断活动开启
                    local vo = acXsdhVoApi:getAcVo()
                    local cfg = vo.acCfg
                    cellIndex = idx + 1 - math.ceil(cfg.nums/4) - 2
                end
                local shopData = supplyShopVoApi:getShopItemInfo()[cellIndex]
                local playerLv = playerVoApi:getPlayerLevel()
                if shopData then -- 某一组商品数据
                    local function checkTvScroll()
                        if self.tvShop:getScrollEnable() == true and self.tvShop:getIsScrolled() == false then
                            return true
                        else
                            return false
                        end
                    end
            
                    local shopNum = supplyShopVoApi:getItemNumByGroup(cellIndex)
                    local beginX = (self.tvW - itemBgW * shopNum - itemInterval * (shopNum - 1))/2 + itemBgW/2
                    for i = 1, shopNum do
                        local itemData = shopData[i]
                        if itemData then -- 某一个商品数据
                            -- 配置
                            local group = itemData[1]
                            local iType = itemData[2]
                            local sid = itemData[3]   
                            local disCount = itemData[4] -- 折扣值
                            local buyFlag = itemData[5] -- 1 已购买
            
                            local shopCfg = supplyShopVoApi:getShopCfg(group, iType, sid)
                            if shopCfg then
                                -- 奖励道具
                                local itemCfg = FormatItem(shopCfg.r)[1]
                                -- 需要花费的资源
                                local needRes = FormatItem(shopCfg.needProp)[1]
                                -- 等级限制
                                local needMinLv = shopCfg.lvLimit[1]
                                local needMaxLv = shopCfg.lvLimit[2]
                                -- 拥有资源的数量
                                local ownRes = 0
                                if needRes.key == "gems" then -- 钻石
                                    ownRes = playerVoApi:getGems()
                                else -- 普通资源
                                    local resTb = supplyShopVoApi:getResNumNow(needRes.key)
                                    ownRes = resTb.ownNum
                                end
            
                                -- 实际需要花费的资源的数量
                                local costRes = math.ceil(needRes.num * disCount)
            
                                -- 道具背景
                                local itemBg = G_addSp(cell, ccp(beginX,cellH), "supplyShop_itemBg.png", {anchorCcp=ccp(0.5, 1)})
                                
                                -- 道具图标
                                local icon, iconScale = G_getItemIcon(itemCfg, itemW, true, self.layerNum, checkTvScroll)
                                icon:setTouchPriority(-(self.layerNum - 1) * 20 - 2)
                                icon:setAnchorPoint(ccp(0.5, 1))
                                icon:setPosition(ccp(itemBgW/2, G_getH(itemBg) - 40))
                                itemBg:addChild(icon, 1)
                                if itemCfg.type == "p" then
                                    G_showPropDetail2(itemCfg.key,icon,nil,nil,self.layerNum+1,88,0)
                                end
                        
                                local numLabel = GetTTFLabel("x"..FormatNumber(itemCfg.num), 20/iconScale)
                                numLabel:setAnchorPoint(ccp(1, 0))
                                numLabel:setPosition(icon:getContentSize().width - 10, 5)
                                icon:addChild(numLabel, 1)
            
                                -- 折扣值显示
                                if disCount < 1 then
                                    -- 折扣背景
                                    local discountType = supplyShopVoApi:getDiscountTypeByValue(disCount)
                                    local spStr = "supplyShop_discount_"..discountType..".png"
                                    local zheBg = G_addSp(itemBg, ccp(-5, G_getH(itemBg) - 15), spStr, {anchorCcp=ccp(0, 1)})
            
                                    -- 折扣值
                                    local disPer = 1 - disCount
                                    G_addLb(zheBg, ccp(10, G_getH(zheBg)/2), "-"..getlocal("ac_ghost_lb3", {disPer * 100}), G_getLS(20, 18), {anchorCcp=ccp(0, 0.5), childNum=1})
                                end
            
                                -- 消耗资源
                                local btnY = 18
                                if buyFlag == 1 then
                                    G_addLb(itemBg, ccp(itemBgW/2, btnY), getlocal("soldOut"), G_getLS(20, 18), {anchorCcp=ccp(0.5, 0.5), childNum=3})
                                else
                                    local needX = itemBgW/2 - 5
                                    local picStr = G_getResourceIcon(needRes.key)
                                    local iconNeed = G_addSp(itemBg, ccp(needX, btnY), picStr, {anchorCcp = ccp(1, 0.5), childNum = 3})
                                    iconNeed:setScale(40/G_getW(iconNeed))
                                    local needNumLabel = G_addLb(itemBg, ccp(needX, btnY), FormatNumber(costRes), G_getLS(20, 18), {anchorCcp=ccp(0, 0.5), childNum=3})
                                    if costRes > ownRes then
                                        needNumLabel:setColor(G_ColorRed)
                                    end
                                end
            
                                -- 按钮
                                local function buyFunc()
                                    if G_checkClickEnable() == false then
                                        do return end
                                    else
                                        base.setWaitTime = G_getCurDeviceMillTime()
                                    end
                                    PlayEffect(audioCfg.mouseClick)
                                    
                                    -- 已经买了
                                    if buyFlag == 1 then
                                        smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("hasBuy"),30)
                                        do return end
                                    end
            
                                    -- 等级限制
                                    -- if (playerLv < needMinLv) or (playerLv > needMaxLv) then
                                    -- end
            
                                    if(checkTvScroll() == false)then
                                        return
                                    end
            
                                    local function callBack()
                                        if self:checkCanRefresh() == true then
                                            self:updateUI()
                                        end
                                    end
                            
                                    local function callFun()
                                        local costTb = {}
                                        if needRes and needRes.key then
                                            local key = needRes.key
                                            if key=="r1" then
                                                costTb.r1 = costRes
                                            elseif key=="r2" then
                                                costTb.r2 = costRes
                                            elseif key=="r3" then
                                                costTb.r3 = costRes
                                            elseif key=="r4" then
                                                costTb.r4 = costRes
                                            elseif key=="gems" then
                                                costTb.gems = costRes
                                            end
                                        end
                                        supplyShopVoApi:exchangeItem(cellIndex, i, callBack, shopCfg, costTb)   
                                    end
                                    if costRes > 0 then
                                        if needRes.key == "gems" then -- 钻石
                                            local function confirmFunc()
                                                G_checkGem(costRes,getlocal("supplyShop_lb2",{costRes, needRes.name}),self.layerNum,callFun)
                                            end
                            
                                            local costTb = {}
                                            costTb["gem"] = costRes
                                            -- smallDialog:showBuyPropsDialogWithoutSlider(self.layerNum+1, itemCfg, costTb, confirmFunc)
                                            local params = {} -- newSmall的基础参数
                                            params.layerNum = self.layerNum + 1
                                            params.titleStr = " "
                                            params.width = 540
                                            params.height = 500
                                            params.jpgBg = true
                            
                                            params.dataTb = {} -- newSmall的特殊处理参数
                                            params.dataTb.selectCallBack = confirmFunc
                                            params.dataTb.item = itemCfg
                                            params.dataTb.btn = { pic = "newUI_btn5.png", str = getlocal("buy")}
                                            params.dataTb.selectMax = 1
                                            params.dataTb.selectMin = params.dataTb.selectMax > 0 and 1 or params.dataTb.selectMax
                                            params.dataTb.costItem = { pic = needRes.pic, num = costRes, scale = 0.35}
                                            G_showSelectNumNewSD(params)
                                        else -- 普通资源
                                            -- 当前拥有的资源数量
                                            local resTb = supplyShopVoApi:getResNumNow(needRes.key)
                                            local rType = resTb.type
                                            if ownRes < costRes then -- 资源不够
                                                G_showBuyResDialog(self.layerNum + 1, rType, costRes, callBack)
                                            else
                                                smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),callFun,getlocal("dialog_title_prompt"),getlocal("supplyShop_lb2",{costRes, needRes.name}),nil,self.layerNum+1)
                                            end
                                        end
            
                                    else
                                        callFun()
                                    end
                                end
                                local buyItem, buyMenu = G_addBtn(itemBg, self.layerNum, ccp(G_getW(itemBg)/2, 0), "", "supplyShop_btn_itemBuy.png", "supplyShop_btn_itemBuy.png", buyFunc, {touchNum=2, anchorCcp=ccp(0.5, 0), childNum=1})
                                buyItem:setEnabled(buyFlag ~= 1)
            
                                beginX = beginX + (itemBgW + itemInterval)
                            end
            
                        end
            
                    end
                end
            end
        else
            local cellH = 190

            local itemBgW = 150
            local itemW = 80
            local itemInterval = 10
            local cellIndex = idx + 1
            local shopData = supplyShopVoApi:getShopItemInfo()[cellIndex]
            local playerLv = playerVoApi:getPlayerLevel()
            if shopData then -- 某一组商品数据
                local function checkTvScroll()
                    if self.tvShop:getScrollEnable() == true and self.tvShop:getIsScrolled() == false then
                        return true
                    else
                        return false
                    end
                end
        
                local shopNum = supplyShopVoApi:getItemNumByGroup(cellIndex)
                local beginX = (self.tvW - itemBgW * shopNum - itemInterval * (shopNum - 1))/2 + itemBgW/2
                for i = 1, shopNum do
                    local itemData = shopData[i]
                    if itemData then -- 某一个商品数据
                        -- 配置
                        local group = itemData[1]
                        local iType = itemData[2]
                        local sid = itemData[3]   
                        local disCount = itemData[4] -- 折扣值
                        local buyFlag = itemData[5] -- 1 已购买
        
                        local shopCfg = supplyShopVoApi:getShopCfg(group, iType, sid)
                        if shopCfg then
                            -- 奖励道具
                            local itemCfg = FormatItem(shopCfg.r)[1]
                            -- 需要花费的资源
                            local needRes = FormatItem(shopCfg.needProp)[1]
                            -- 等级限制
                            local needMinLv = shopCfg.lvLimit[1]
                            local needMaxLv = shopCfg.lvLimit[2]
                            -- 拥有资源的数量
                            local ownRes = 0
                            if needRes.key == "gems" then -- 钻石
                                ownRes = playerVoApi:getGems()
                            else -- 普通资源
                                local resTb = supplyShopVoApi:getResNumNow(needRes.key)
                                ownRes = resTb.ownNum
                            end
        
                            -- 实际需要花费的资源的数量
                            local costRes = math.ceil(needRes.num * disCount)
        
                            -- 道具背景
                            local itemBg = G_addSp(cell, ccp(beginX,cellH), "supplyShop_itemBg.png", {anchorCcp=ccp(0.5, 1)})
                            
                            -- 道具图标
                            local icon, iconScale = G_getItemIcon(itemCfg, itemW, true, self.layerNum, checkTvScroll)
                            icon:setTouchPriority(-(self.layerNum - 1) * 20 - 2)
                            icon:setAnchorPoint(ccp(0.5, 1))
                            icon:setPosition(ccp(itemBgW/2, G_getH(itemBg) - 40))
                            itemBg:addChild(icon, 1)
                            if itemCfg.type == "p" then
                                G_showPropDetail2(itemCfg.key,icon,nil,nil,self.layerNum+1,88,0)
                            end
                    
                            local numLabel = GetTTFLabel("x"..FormatNumber(itemCfg.num), 20/iconScale)
                            numLabel:setAnchorPoint(ccp(1, 0))
                            numLabel:setPosition(icon:getContentSize().width - 10, 5)
                            icon:addChild(numLabel, 1)
        
                            -- 折扣值显示
                            if disCount < 1 then
                                -- 折扣背景
                                local discountType = supplyShopVoApi:getDiscountTypeByValue(disCount)
                                local spStr = "supplyShop_discount_"..discountType..".png"
                                local zheBg = G_addSp(itemBg, ccp(-5, G_getH(itemBg) - 15), spStr, {anchorCcp=ccp(0, 1)})
        
                                -- 折扣值
                                local disPer = 1 - disCount
                                G_addLb(zheBg, ccp(10, G_getH(zheBg)/2), "-"..getlocal("ac_ghost_lb3", {disPer * 100}), G_getLS(20, 18), {anchorCcp=ccp(0, 0.5), childNum=1})
                            end
        
                            -- 消耗资源
                            local btnY = 18
                            if buyFlag == 1 then
                                G_addLb(itemBg, ccp(itemBgW/2, btnY), getlocal("soldOut"), G_getLS(20, 18), {anchorCcp=ccp(0.5, 0.5), childNum=3})
                            else
                                local needX = itemBgW/2 - 5
                                local picStr = G_getResourceIcon(needRes.key)
                                local iconNeed = G_addSp(itemBg, ccp(needX, btnY), picStr, {anchorCcp = ccp(1, 0.5), childNum = 3})
                                iconNeed:setScale(40/G_getW(iconNeed))
                                local needNumLabel = G_addLb(itemBg, ccp(needX, btnY), FormatNumber(costRes), G_getLS(20, 18), {anchorCcp=ccp(0, 0.5), childNum=3})
                                if costRes > ownRes then
                                    needNumLabel:setColor(G_ColorRed)
                                end
                            end
        
                            -- 按钮
                            local function buyFunc()
                                if G_checkClickEnable() == false then
                                    do return end
                                else
                                    base.setWaitTime = G_getCurDeviceMillTime()
                                end
                                PlayEffect(audioCfg.mouseClick)
                                
                                -- 已经买了
                                if buyFlag == 1 then
                                    smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("hasBuy"),30)
                                    do return end
                                end
        
                                -- 等级限制
                                -- if (playerLv < needMinLv) or (playerLv > needMaxLv) then
                                -- end
        
                                if(checkTvScroll() == false)then
                                    return
                                end
        
                                local function callBack()
                                    if self:checkCanRefresh() == true then
                                        self:updateUI()
                                    end
                                end
                        
                                local function callFun()
                                    local costTb = {}
                                    if needRes and needRes.key then
                                        local key = needRes.key
                                        if key=="r1" then
                                            costTb.r1 = costRes
                                        elseif key=="r2" then
                                            costTb.r2 = costRes
                                        elseif key=="r3" then
                                            costTb.r3 = costRes
                                        elseif key=="r4" then
                                            costTb.r4 = costRes
                                        elseif key=="gems" then
                                            costTb.gems = costRes
                                        end
                                    end
                                    supplyShopVoApi:exchangeItem(cellIndex, i, callBack, shopCfg, costTb)   
                                end
                                if costRes > 0 then
                                    if needRes.key == "gems" then -- 钻石
                                        local function confirmFunc()
                                            G_checkGem(costRes,getlocal("supplyShop_lb2",{costRes, needRes.name}),self.layerNum,callFun)
                                        end
                        
                                        local costTb = {}
                                        costTb["gem"] = costRes
                                        -- smallDialog:showBuyPropsDialogWithoutSlider(self.layerNum+1, itemCfg, costTb, confirmFunc)
                                        local params = {} -- newSmall的基础参数
                                        params.layerNum = self.layerNum + 1
                                        params.titleStr = " "
                                        params.width = 540
                                        params.height = 500
                                        params.jpgBg = true
                        
                                        params.dataTb = {} -- newSmall的特殊处理参数
                                        params.dataTb.selectCallBack = confirmFunc
                                        params.dataTb.item = itemCfg
                                        params.dataTb.btn = { pic = "newUI_btn5.png", str = getlocal("buy")}
                                        params.dataTb.selectMax = 1
                                        params.dataTb.selectMin = params.dataTb.selectMax > 0 and 1 or params.dataTb.selectMax
                                        params.dataTb.costItem = { pic = needRes.pic, num = costRes, scale = 0.35}
                                        G_showSelectNumNewSD(params)
                                    else -- 普通资源
                                        -- 当前拥有的资源数量
                                        local resTb = supplyShopVoApi:getResNumNow(needRes.key)
                                        local rType = resTb.type
                                        if ownRes < costRes then -- 资源不够
                                            G_showBuyResDialog(self.layerNum + 1, rType, costRes, callBack)
                                        else
                                            smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),callFun,getlocal("dialog_title_prompt"),getlocal("supplyShop_lb2",{costRes, needRes.name}),nil,self.layerNum+1)
                                        end
                                    end
        
                                else
                                    callFun()
                                end
                            end
                            local buyItem, buyMenu = G_addBtn(itemBg, self.layerNum, ccp(G_getW(itemBg)/2, 0), "", "supplyShop_btn_itemBuy.png", "supplyShop_btn_itemBuy.png", buyFunc, {touchNum=2, anchorCcp=ccp(0.5, 0), childNum=1})
                            buyItem:setEnabled(buyFlag ~= 1)
        
                            beginX = beginX + (itemBgW + itemInterval)
                        end
        
                    end
        
                end
            end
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

function supplyShopMainDialogTab3:tick()

    if self.initFlag ~= true then
        do return end
    end

    -- 下次刷新剩余时间
    local nextRT = supplyShopVoApi:getNextRefreshTime()
    if nextRT then

        if nextRT ~= self.nextRT then
            self:refreshFun()
        end

        local leftTime = nextRT - base.serverTime
        if self.leftTimeLb then
            local timeStr = getlocal("ac_gpsj_lb10", {G_getCountdownTimeStr(leftTime)})
            self.leftTimeLb:setString(timeStr)
        end
    end
    self.nextRT = nextRT


    if self.acEndLb and tolua.cast(self.acEndLb, "CCLabelTTF") then
        local vo = acXsdhVoApi:getAcVo()
        local time = vo.et - base.serverTime
        local timeStr = GetTimeStrWithMinUnit(time)
        if time < 0 then
            timeStr = getlocal("serverwarteam_all_end")
            if self ~= nil and self.tvShop ~= nil then
                --local recordPoint = self.tvShop:getRecordPoint()
                self.tvShop:reloadData()
                --self.tvShop:recoverToRecordPoint(recordPoint)
            end

            if self.enterBtn then
                self.enterBtn:setVisible(false)
            end
        end
        self.acEndLb:setString(timeStr)
    end
end

-- 商品组数
function supplyShopMainDialogTab3:getCellNum()
    return supplyShopVoApi:getMaxGroupNum()
end

function supplyShopMainDialogTab3:updateUI()
    -- 刷新按钮点击状态以及按钮文字
    local freeTimes = supplyShopVoApi:getRefreshFreeTimes()
    local refreshTimes = supplyShopVoApi:getRefreshTimes() -- 已经刷新的次数
    local refreshCostCfg = supplyShopVoApi:getRefreshCostCfg()
    local refreshLimit = #refreshCostCfg -- 刷新次数上限
    local leftRefreshTime = 0
    local costGem = supplyShopVoApi:getCostGem() -- 下次刷新需要的钻石数
    local shopData = supplyShopVoApi:getShopItemInfo() -- 商品信息
    local len = SizeOfTable(shopData)

    if self.noDataLb then
        if len > 0 then
            self.noDataLb:setVisible(false)
        else
            self.noDataLb:setVisible(true)
        end
    end

    -- tv
    if self ~= nil and self.tvShop ~= nil then
        local recordPoint = self.tvShop:getRecordPoint()
        self.tvShop:reloadData()
        self.tvShop:recoverToRecordPoint(recordPoint)
    end


    local btnStr = getlocal("dailyTaskFlush")
    local btnEnabled = true
    if refreshTimes then
        leftRefreshTime = math.max(0, refreshLimit - refreshTimes)
        if refreshTimes < freeTimes then
            btnStr = getlocal("daily_lotto_tip_2")
        else
            btnStr = getlocal("dailyTaskFlush")
            if refreshTimes >= refreshLimit then
                btnEnabled = false
            end
        end
    end

    if self.btnRefresh then
        self.btnRefresh:setEnabled(btnEnabled)
    end

    if self.btnRefreshLb then
        self.btnRefreshLb:setString(btnStr)
    end

    -- 刷新花费的钻石数量提示
    if costGem > 0 then
        self.goldSp:setVisible(true)
        self.goldNumLb:setString(costGem)
    else
        self.goldSp:setVisible(false)
        self.goldNumLb:setString("")
    end

    -- 剩余刷新次数
    self.leftNumLb:setString(getlocal("alien_shop_buy_refresh_times", {leftRefreshTime.."/"..refreshLimit}))

    self:refreshCoinInfo()
end

function supplyShopMainDialogTab3:refreshFun()
    local function callBackFunc()
        if self and self:checkCanRefresh() == true then
            self:updateUI()
            self.initFlag = true
        end
    end
    supplyShopVoApi:refreshData(callBackFunc)
end

-- 刷新四种资源的库存量 r1 r2 r3 gems
function supplyShopMainDialogTab3:refreshCoinInfo(posY)
    if self.coinContentBg == nil and posY then

        self.coinNumTb = {}

        self.coinContentBg = LuaCCScale9Sprite:createWithSpriteFrameName("new_content_black.png",CCRect(9,9,2,2),function()end)
        self.coinContentBg:setContentSize(CCSizeMake(G_VisibleSizeWidth,40))
        self.coinContentBg:setAnchorPoint(ccp(0,0))
        self.coinContentBg:setPosition(ccp(0,posY + 5))
        -- self.coinContentBg:setOpacity(0)
        self.bgLayer:addChild(self.coinContentBg,2)

        local bgWidth = self.coinContentBg:getContentSize().width
        local bgHeight = self.coinContentBg:getContentSize().height

        local cellWidth = (G_VisibleSizeWidth - 30)/4
        local posXTb = G_getIconSequencePosx(1,cellWidth,30,4)
        local resNumTb = {playerVoApi:getR1(),playerVoApi:getR2(),playerVoApi:getR3()}

        local function operateCallBack()
            self:refreshCoinInfo()
        end

        local function clickResSpHandler(p1,p2,tag)
            if tag < 4 then
                G_showBuyResDialog(self.layerNum + 1, tag, 0, operateCallBack)
            else
                vipVoApi:showRechargeDialog(self.layerNum + 1, nil, operateCallBack)
            end
        end

        for k = 1, 4, 1 do
            local resSp = LuaCCSprite:createWithSpriteFrameName(k == 4 and "IconGold.png" or "resource_r"..k..".png",clickResSpHandler)
            resSp:setAnchorPoint(ccp(0,0.5))
            resSp:setPosition(posXTb[k], bgHeight/2)
            resSp:setTag(k)
            resSp:setTouchPriority(-(self.layerNum-1)*20-6)
            self.coinContentBg:addChild(resSp,2)

            local numLb = GetTTFLabelWrap(FormatNumber(k==4 and playerVoApi:getGems() or resNumTb[k]),20,CCSizeMake(100,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
            numLb:setAnchorPoint(ccp(0,0.5))
            numLb:setPosition(resSp:getPositionX()+resSp:getContentSize().width*resSp:getScale()+5,resSp:getPositionY())
            self.coinContentBg:addChild(numLb,2)
            self.coinNumTb[k] = numLb

            local touchSp = LuaCCScale9Sprite:createWithSpriteFrameName("BlackBg.png",CCRect(2,2,1,1),clickResSpHandler)
            touchSp:setContentSize(CCSizeMake(cellWidth-10,40))
            touchSp:setAnchorPoint(ccp(0,0.5))
            touchSp:setPosition(posXTb[k], bgHeight/2)
            touchSp:setTouchPriority(-(self.layerNum-1)*20-6)
            touchSp:setTag(k)
            touchSp:setOpacity(0)
            self.coinContentBg:addChild(touchSp,1)
        end
    else
        if self.coinNumTb then
            local resNumTb = {playerVoApi:getR1(),playerVoApi:getR2(),playerVoApi:getR3()}
            for k, v in pairs(self.coinNumTb) do
                v:setString(FormatNumber(k==4 and playerVoApi:getGems() or resNumTb[k]))
            end
        end
    end
end

function supplyShopMainDialogTab3:dispose()
    self.tvW = nil
    self.leftTimeLb = nil
    self.topBg = nil
    self.tvShop = nil
    self.noDataLb = nil
    self.goldSp = nil
    self.goldNumLb = nil
    self.btnRefresh = nil
    self.btnRefreshLb = nil
    self.leftNumLb = nil
    self.nextRT = nil
    self.acEndLb = nil 
    self.enterBtn = nil
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer=nil
    end

    spriteController:removeTexture("public/supplyShop/supplyShop_banner.jpg")
    G_rp("public/acXsdh/acXsdh")

end