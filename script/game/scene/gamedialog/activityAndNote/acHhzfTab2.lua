acHhzfTab2=commonDialog:new()

function acHhzfTab2:new()
    local nc={}
    setmetatable(nc, self)
    self.__index=self

    return nc
end


function acHhzfTab2:dispose()


    self.layerNum = nil
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer=nil
    end
    self = nil
end

function acHhzfTab2:init(layerNum,parent)
    self.bgLayer=CCLayer:create()
    self.layerNum=layerNum
    self.parent=parent

    self:initTableView()

    return self.bgLayer
end

function acHhzfTab2:initTableView()
    local vo = acHhzfVoApi:getAcVo()
    local cfg = acHhzfVoApi:getCfg()

    local bannerBkg = G_addSp(self.bgLayer, ccp(G_SW/2,G_SH-80), "ac_hhzf_tab2_banner.png", {anchorCcp=ccp(0.5,1),childNum=0})
    local bw = G_getW(bannerBkg)
    local bh = G_getH(bannerBkg)

    local timeLb1,timeLb2 =G_addAcTime(self.bgLayer, vo.st, vo.acEt, ccp(G_SW*0.5, G_SH - 160), {anchorCcp=ccp(0.5,1), type=1, fsize=22})
    timeLb2:setColor(G_ColorWhite)

    -- local paramTb = {{},{},{},{},{},{vo.acCfg.rankLimit}}
    -- G_addInfoBtn(self.bgLayer, self.layerNum+1, ccp(G_SW - 35, G_SH-190), 3, "activity_hhzf_tab2_info",{touchNum=9, scale=1, paramTb=paramTb})
    -- 帮助
    local backBtn = G_addSp(self.bgLayer, ccp(G_SW - 35, G_SH-180), "new_info_btn.png", {anchorCcp=ccp(0.5,0.5), layerNum=self.layerNum, touchNum=3, callFun=function()
        require "luascript/script/game/scene/gamedialog/activityAndNote/acHhzfInfoSD"
        local td = acHhzfInfoSD:new()
        local titleStr = getlocal("ac_hhzf_fight_btn_zn")
        local params = {layerNum = layerNum, titleStr = titleStr, width = 540, height = 680}
        td:init(params)
    end})

    G_addSp(self.bgLayer, ccp(G_SW*0.5, G_SH-240), "ac_hhzf_tab2_titleBkg.png", {anchorCcp=ccp(0.5,0.5),childNum=0})
    local itemData = FormatItem(cfg.shopProp, true, true)[1]
    G_addItem(self.bgLayer, self.layerNum, ccp(20, G_SH-240), 50, itemData, {anchorCcp=ccp(0,0.5), touchNum=5, isNoBg=true})
    self.p1Lb = G_addLb(self.bgLayer, ccp(70, G_SH-240), 999, 22, {anchorCcp=ccp(0, 0.5), childNum=3})

    local itemData = {p={p15=1}}
    local itemData = FormatItem(itemData, true, true)[1]
    G_addItem(self.bgLayer, self.layerNum, ccp(170, G_SH-240), 50, itemData, {anchorCcp=ccp(0,0.5), touchNum=5, isNoBg=true})
    self.p2Lb = G_addLb(self.bgLayer, ccp(220, G_SH-240), 999, 22, {anchorCcp=ccp(0, 0.5), childNum=3})

    local itemData = {p={p16=1}}
    local itemData = FormatItem(itemData, true, true)[1]
    G_addItem(self.bgLayer, self.layerNum, ccp(320, G_SH-240), 50, itemData, {anchorCcp=ccp(0,0.5), touchNum=5, isNoBg=true})
    self.p3Lb = G_addLb(self.bgLayer, ccp(370, G_SH-240), 999, 22, {anchorCcp=ccp(0, 0.5), childNum=3})

    local function callBack(...)
        return self:eventHandler(...)
    end
    local hd = LuaEventHandler:createHandler(callBack)
    self.tvShop = LuaCCTableView:createWithEventHandler(hd, CCSizeMake(G_SW, G_SH-280), nil)
    self.tvShop:setTableViewTouchPriority(-(self.layerNum - 1) * 20 - 3)
    self.tvShop:setAnchorPoint(ccp(0, 0))
    self.tvShop:setPosition(ccp(0, 20))
    self.tvShop:setMaxDisToBottomOrTop(120)
    self.bgLayer:addChild(self.tvShop, 1)
end

function acHhzfTab2:eventHandler(handler,fn,idx,cel)
    if fn=="numberOfCellsInTableView" then
        return math.ceil(SizeOfTable(acHhzfVoApi:getCfg().shopList)/4)
    elseif fn=="tableCellSizeForIndex" then
        return CCSizeMake(G_SW,190)
    elseif fn=="tableCellAtIndex" then
        local cell=CCTableViewCell:new()
        cell:autorelease()

        local vo = acHhzfVoApi:getAcVo()
        local shopList = acHhzfVoApi:getCfg().shopList

        local cellH = 190
        local itemBgW = 150
        local itemW = 90
        local itemInterval = 10

        local function checkTvScroll()
            if self.tvShop:getScrollEnable() == true and self.tvShop:getIsScrolled() == false then
                return true
            else
                return false
            end
        end

        local shopNum = 4
        local beginX = (G_SW - itemBgW * shopNum - itemInterval * (shopNum - 1))/2 + itemBgW/2
        for i = 1, shopNum do
            
            local cellIndex = idx*shopNum+i
            local shopCfg = shopList[cellIndex]
            local buyNum = vo.b["i"..cellIndex] or 0
            local hasResNum = vo.costNum

            if shopCfg then -- 某一个商品数据
                -- 奖励道具
                local itemCfg = FormatItem(shopCfg.r)[1]
                -- 需要花费的资源
                local needRes = FormatItem(shopCfg.c)[1]
                if needRes.type=="p" then
                    hasResNum = bagVoApi:getItemNumId(needRes.id)
                elseif needRes.type=="u" then
                    hasResNum = playerVoApi:getGems()
                elseif needRes.type=="seawars" then
                    hasResNum = vo.costNum
                end

                -- 道具背景
                local itemBg = G_addSp(cell, ccp(beginX,cellH), "ac_hhzf_shop_item_bkg.png", {anchorCcp=ccp(0.5, 1)})
                
                -- 道具图标
                local icon, iconScale = G_getItemIcon(itemCfg, itemW, true, self.layerNum, checkTvScroll)
                icon:setTouchPriority(-(self.layerNum - 1) * 20 - 2)
                icon:setAnchorPoint(ccp(0.5, 1))
                icon:setPosition(ccp(itemBgW/2, G_getH(itemBg) - 25))
                itemBg:addChild(icon, 1)
                if itemCfg.type == "p" then
                    G_showPropDetail2(itemCfg.key,icon,nil,nil,self.layerNum+1,88,0)
                end
        
                local numLabel = GetTTFLabel("x"..FormatNumber(itemCfg.num), 20/iconScale)
                numLabel:setAnchorPoint(ccp(1, 0))
                numLabel:setPosition(icon:getContentSize().width - 10, 5)
                icon:addChild(numLabel, 1)


                -- 消耗资源
                local btnY = 18
                if shopCfg.l and buyNum>=shopCfg.l then
                    G_addLb(itemBg, ccp(itemBgW/2, btnY), getlocal("soldOut"), G_getLS(20, 18), {anchorCcp=ccp(0.5, 0.5), childNum=3})
                else
                    local needX = itemBgW/2 - 5
                    local iconNeed = G_addSp(itemBg, ccp(needX, btnY), needRes.pic, {anchorCcp = ccp(1, 0.5), childNum = 3})
                    iconNeed:setScale(40/G_getW(iconNeed))
                    local needNumLabel = G_addLb(itemBg, ccp(needX, btnY), FormatNumber(needRes.num), G_getLS(20, 18), {anchorCcp=ccp(0, 0.5), childNum=3})
                    if needRes.num > hasResNum then
                        needNumLabel:setColor(G_ColorRed)
                    end
                    if shopCfg.l then
                        G_addLb(itemBg, ccp(itemBgW*0.5, 50), (shopCfg.l-buyNum).."/"..shopCfg.l, 20, {anchorCcp=ccp(0.5, 0.5), childNum=3})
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

                    local vo = acHhzfVoApi:getAcVo()
                    if vo.ast==nil or vo.ast<=0 then
                        smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("ac_hhzf_shop_buy_tips1"),30)
                        return
                    end

                    local fightState = acHhzfVoApi:curFightState()
                    
                    if itemCfg.type=="seawars" and (fightState==1 or fightState==2 or fightState==3) then
                        smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("ac_hhzf_no_buy"),30)
                        return
                    end
                    
                    
                    local function secondConfirm(num)
                        local function realShow(fn,data)
                            local ret,sData = base:checkServerData(data)
                            if ret==true then
                                if sData and sData.data then
                                    acHhzfVoApi:updateSpecialData(sData.data)
                                    FormatItem2(sData.data.reward, true, true)
                                    if needRes.type=="u" then
                                        playerVoApi:setGems(playerVoApi:getGems()-needRes.num*num)
                                    elseif needRes.type=="p" then
                                        bagVoApi:useItemNumId(needRes.id, needRes.num*num)
                                    end
                                    self:updateUI()
                                end
                            end
                        end
                        socketHelper:seawar_buy(realShow, cellIndex, num)
                    end
                   
                    -- 批量购买弹板 
                    local costTb = {}
                    local params = {}
                    params.layerNum = self.layerNum + 1
                    params.titleStr = ""
                    params.width = 540
                    params.height = 500
                    params.jpgBg = true

                    params.dataTb = {} -- newSmall的特殊处理参数
                    params.dataTb.selectCallBack = secondConfirm
                    params.dataTb.item = itemCfg
                    params.dataTb.btn = { pic = "newUI_btn5.png", str = getlocal("buy")}
                    params.dataTb.selectMax = math.min(shopCfg.l and shopCfg.l-buyNum or 999, math.floor(hasResNum/needRes.num))
                    params.dataTb.selectMin = 1
                    params.dataTb.costItem = { pic = needRes.pic, num = needRes.num, scale=0.4}
                    G_showSelectNumNewSD(params)
                end
                local buyItem, buyMenu, btnLb = G_addBtn(itemBg, self.layerNum, ccp(G_getW(itemBg)/2, 0), "", "ac_hhzf_shop_buy_btn.png", "ac_hhzf_shop_buy_btn.png", buyFunc, {touchNum=2, anchorCcp=ccp(0.5, 0), childNum=1})
                buyItem:setEnabled(shopCfg.l==nil or shopCfg.l>buyNum)
                if hasResNum<needRes.num then
                    buyItem:setEnabled(false)
                    btnLb:setColor(G_ColorRed)
                end

                beginX = beginX + (itemBgW + itemInterval)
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

function acHhzfTab2:updateUI()
    local acVo = acHhzfVoApi:getAcVo()
    if acVo ~= nil and activityVoApi:isStart(acVo) == true then
        if G_checkCanRrefreshAfterRequest(self,{layerType="CCLayer"}) == true then
            if self.tvShop then
                local recordPoint=self.tvShop:getRecordPoint()
                self.tvShop:reloadData()
                self.tvShop:recoverToRecordPoint(recordPoint)
            end
            if self.p1Lb then
                self.p1Lb:setString(acVo.costNum)
            end
            if self.p2Lb then
                self.p2Lb:setString(bagVoApi:getItemNumId(15))
            end
            if self.p3Lb then
                self.p3Lb:setString(bagVoApi:getItemNumId(16))
            end
        end
    end
end

