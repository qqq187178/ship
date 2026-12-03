acPjlxTab3 = commonDialog:new()

function acPjlxTab3:new()
    local nc={}
    setmetatable(nc, self)
    self.__index = self
    self.duceNum  = 0
    return nc
end 

function acPjlxTab3:init(layerNum,parent)
    self.bgLayer = CCLayer:create()
    self.layerNum = layerNum
    self.parent = parent

    self:initTableView()
    return self.bgLayer
end

function acPjlxTab3:initTableView()
    local vo = acPjlxVoApi:getAcVo()
    local cfg = vo.acCfg
    local titlebgstr = "ac_pjlx_tab1_banner.png"
    if vo and vo.version >= 2 then 
        titlebgstr = "ac_pjlx_tab1_banner_v"..vo.version..".png"
        if  vo.version == 6 then
            titlebgstr = "ac_pjlx_tab1_banner_v5.png"
        end
    end
    local bkg = G_addSp(self.bgLayer, ccp(G_VisibleSizeWidth*0.5, G_VisibleSizeHeight - 210), titlebgstr, {anchorCcp=ccp(0.5,0.5), childNum=2})

    local  function touchLuaSpr()

    end

    local topBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),touchLuaSpr)
	topBg:setTouchPriority(-(self.layerNum-1)*20-3)
	local rect=CCSizeMake(G_VisibleSizeWidth,350)
	topBg:setContentSize(rect)
	topBg:setOpacity(0)
	topBg:setPosition(ccp(bkg:getContentSize().width/2 ,bkg:getContentSize().height/2 + 100))
	bkg:addChild(topBg)

    --活动时间
    local acLabel = GetTTFLabel(getlocal("activity_timeLabel"),20)
    acLabel:setAnchorPoint(ccp(0.5, 0))
    acLabel:setColor(ccc3(168, 236, 249))
    acLabel:setPosition(bkg:getContentSize().width/2, bkg:getContentSize().height/2 + 30)
    bkg:addChild(acLabel)
    
    local timeStr = activityVoApi:getActivityTimeStr(vo.st,vo.acEt)
    local timeLabel = GetTTFLabel(timeStr,20)
    timeLabel:setAnchorPoint(ccp(0.5,0))
    timeLabel:setColor(ccc3(254, 254, 254))
    timeLabel:setPosition(ccp(bkg:getContentSize().width/2, bkg:getContentSize().height/2 + 5))
    bkg:addChild(timeLabel)

    --info按钮
    G_addInfoBtn(self.bgLayer, self.layerNum, ccp(G_VisibleSizeWidth - 40, bkg:getPositionY() + 30), 3, "ac_pjlx_tab3_info", {childNum = 5,paramTb={{},{},{},{cfg.rLimit}}})
    --两个炮弹
    G_addSp(bkg, ccp(bkg:getContentSize().width/2, bkg:getContentSize().height/2 - 30), "ac_pjlx_tab1_num_bg.png", {anchorCcp=ccp(0.5,0.5)})
     
    local rd = FormatItem( {pjlx={{a3=1,index=1}}}, true ,true)[1]
    if vo and vo.version == 3 then
        rd = FormatItem( {pjlx={{a6=1,index=1}}}, true ,true)[1]
    end
    if vo and vo.version == 4 then
        rd = FormatItem( {pjlx={{a9=1,index=1}}}, true ,true)[1]
    end
    if vo and vo.version == 5 or vo.version == 6 then
        rd = FormatItem( {pjlx={{a12=1,index=1}}}, true ,true)[1]
    end
    if vo and vo.version == 7 then
        rd = FormatItem( {pjlx={{a15=1,index=1}}}, true ,true)[1]
    end
    if vo and vo.version == 8 then
        rd = FormatItem( {pjlx={{a18=1,index=1}}}, true ,true)[1]
    end
    if vo and vo.version == 9 then
        rd = FormatItem( {pjlx={{a21=1,index=1}}}, true ,true)[1]
    end
    if vo and vo.version == 10 then
        rd = FormatItem( {pjlx={{a24=1,index=1}}}, true ,true)[1]
    end
    if vo and vo.version == 11 then
        rd = FormatItem( {pjlx={{a27=1,index=1}}}, true ,true)[1]
    else
    end
    local sp1 = G_addItem(bkg, self.layerNum, ccp(30,bkg:getContentSize().height/2 - 30), 50, rd, {isNoBg=true})
    self.lb1 = G_addLb(bkg, ccp(sp1:getPositionX()+sp1:getContentSize().width*0.5,sp1:getPositionY()), vo.pjlx_a3, 20)
    if vo and vo.version == 3 then
        self.lb1:setString(""..vo.pjlx_a6)
    end
    if vo and vo.version == 4 then
        self.lb1:setString(""..vo.pjlx_a9)
    end
    if vo and vo.version == 5 or vo.version == 6 then
        self.lb1:setString(""..vo.pjlx_a12)
    end
    if vo and vo.version == 7 then
        self.lb1:setString(""..vo.pjlx_a15)
    end
    if vo and vo.version == 8 then
        self.lb1:setString(""..vo.pjlx_a18)
    end
    if vo and vo.version == 9 then
        self.lb1:setString(""..vo.pjlx_a21)
    end
    if vo and vo.version == 10 then
        self.lb1:setString(""..vo.pjlx_a24)
    end
    if vo and vo.version == 11 then
        self.lb1:setString(""..vo.pjlx_a27)
    end
    --个人积分
    local num2 = vo.score[1]+vo.score[2]+vo.score[3]+vo.score[4]
    local numStr2 = getlocal("ac_pjlx_shop_myScore", {num2})
    self.lb2 = G_addLb(bkg, ccp(180+50*0.65,sp1:getPositionY()), numStr2, G_getLS(20,16))
    --服务器积分
    local numStr3 = getlocal("ac_pjlx_shop_serveScore", {vo.tscore[1]+vo.tscore[2]+vo.tscore[3]+vo.tscore[4]})
    self.lb3 = G_addLb(bkg, ccp(400+50*0.65,sp1:getPositionY()), numStr3, G_getLS(20,16))

    local sy = G_VisibleSizeHeight - bkg:getContentSize().height/2 - 60

    sy = sy - 80
    self.tvW = 164
    self.tvH = 200

    self.tvLen = math.ceil(SizeOfTable(cfg.shopList[1])/3) +  math.ceil(SizeOfTable(cfg.shopList[2])/3) + math.ceil(SizeOfTable(cfg.shopList[3])/3)+3

    local function tvCallBack(...)
        return self:eventHandler(...)
    end
    local hd = LuaEventHandler:createHandler(tvCallBack)
    self.tv = LuaCCTableView:createWithEventHandler(hd,CCSizeMake(G_VisibleSizeWidth, sy-20),nil)
    self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-3)
    self.tv:setPosition(ccp(0,25))
    self.bgLayer:addChild(self.tv,3)

end

function acPjlxTab3:eventHandler(handler,fn,idx,cel)
    local vo = acPjlxVoApi:getAcVo()
    local cfg = vo.acCfg
    if fn=="numberOfCellsInTableView" then
        return self.tvLen
    elseif fn=="tableCellSizeForIndex" then
        if idx == 0 or idx == math.ceil(SizeOfTable(cfg.shopList[1])/3)  + 1 or idx == math.ceil(SizeOfTable(cfg.shopList[1])/3) + math.ceil(SizeOfTable(cfg.shopList[2])/3) + 2 then
            return  CCSizeMake(G_VisibleSizeWidth, 60)
        else
            return  CCSizeMake(G_VisibleSizeWidth, 200)
        end
    elseif fn=="tableCellAtIndex" then

        local cell=CCTableViewCell:new()
        cell:autorelease()
        local tw = G_VisibleSizeWidth-20
        local posTb = {tw*0.2,tw*0.52,tw*0.84}
    
        if idx == 0 then
            self.duceNum = 1
            local cellSp = CCSprite:createWithSpriteFrameName("ac_pjlx_tab3_titleBg.png")
            cellSp:setAnchorPoint(ccp(0.5, 0.5))
            cellSp:setPosition(G_VisibleSizeWidth /2 , 30)
            cell:addChild(cellSp)
    
            local cellsinge = CCSprite:createWithSpriteFrameName("ac_pjlx_tab3_titleSingle.png")
            cellsinge:setAnchorPoint(ccp(0.5, 0.5))
            cellsinge:setPosition(cellSp:getContentSize().width /2 , cellSp:getContentSize().height/2)
            cellSp:addChild(cellsinge)
            local titleLb = G_addLb(cellSp, ccp(cellSp:getContentSize().width /2 - 80 , cellSp:getContentSize().height/2), getlocal("ac_pjlx_shop_small_title1"), G_getLS(22,16))
            titleLb:setDimensions(CCSizeMake(160,0))
        elseif idx == math.ceil(SizeOfTable(cfg.shopList[1])/3)  + 1 then
            self.duceNum = 2
            local cellSp = CCSprite:createWithSpriteFrameName("ac_pjlx_tab3_titleBg.png")
            cellSp:setAnchorPoint(ccp(0.5, 0.5))
            cellSp:setPosition(G_VisibleSizeWidth /2 , 30)
            cell:addChild(cellSp)
    
            local cellsinge = CCSprite:createWithSpriteFrameName("ac_pjlx_tab3_titleSingle.png")
            cellsinge:setAnchorPoint(ccp(0.5, 0.5))
            cellsinge:setPosition(cellSp:getContentSize().width /2 , cellSp:getContentSize().height/2)
            cellSp:addChild(cellsinge)

            local titleLb = G_addLb(cellSp, ccp(cellSp:getContentSize().width /2 -80, cellSp:getContentSize().height/2), getlocal("ac_pjlx_shop_small_title2"), G_getLS(22,16))
            titleLb:setDimensions(CCSizeMake(160,0))
        elseif idx == math.ceil(SizeOfTable(cfg.shopList[1])/3) + math.ceil(SizeOfTable(cfg.shopList[2])/3) + 2 then
            self.duceNum = 3
            local cellSp = CCSprite:createWithSpriteFrameName("ac_pjlx_tab3_titleBg.png")
            cellSp:setAnchorPoint(ccp(0.5, 0.5))
            cellSp:setPosition(G_VisibleSizeWidth /2 , 30)
            cell:addChild(cellSp)
    
            local cellsinge = CCSprite:createWithSpriteFrameName("ac_pjlx_tab3_titleSingle.png")
            cellsinge:setAnchorPoint(ccp(0.5, 0.5))
            cellsinge:setPosition(cellSp:getContentSize().width /2 , cellSp:getContentSize().height/2)
            cellSp:addChild(cellsinge)

            local titleLb = G_addLb(cellSp, ccp(cellSp:getContentSize().width /2 - 80, cellSp:getContentSize().height/2), getlocal("ac_pjlx_shop_small_title3"), G_getLS(22,16))
            titleLb:setDimensions(CCSizeMake(160,0))
        else
            for i = 1, 3 do
                local ixs = (idx - self.duceNum)*3+i-1
                if  self.duceNum == 2 then
                    ixs = (idx - math.ceil(SizeOfTable(cfg.shopList[1])/3) - self.duceNum)*3+i-1
                elseif self.duceNum == 3 then
                    ixs = (idx - math.ceil(SizeOfTable(cfg.shopList[1])/3) - math.ceil(SizeOfTable(cfg.shopList[2])/3) - self.duceNum)*3+i-1
                end
                if self.duceNum == 1 and  ixs >= SizeOfTable(cfg.shopList[1]) then
                    return cell
                elseif self.duceNum == 2 and  ixs >= SizeOfTable(cfg.shopList[2]) then
                    return cell
                elseif self.duceNum == 3 and  ixs >= SizeOfTable(cfg.shopList[3]) then
                    return cell
                else
                end
                local cellSp = CCSprite:createWithSpriteFrameName("ac_pjlx_tab3_shopcell_bg.png")
                cellSp:setAnchorPoint(ccp(0.5, 1))
                cellSp:setPosition(posTb[i], self.tvH)
                cell:addChild(cellSp)
                self:initCell(cellSp, ixs)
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

function acPjlxTab3:initCell(cell,idx)
    local vo = acPjlxVoApi:getAcVo()
    local cfg = vo.acCfg.shopList[self.duceNum][idx +1]
    local itemInfo = FormatItem(cfg.r,true,true)[1]
    local lastNum  = 1
    if cfg.limit ~= nil then
        lastNum  = cfg.limit - vo.shop[idx+1] 
        if self.duceNum == 1 then
            lastNum = cfg.limit - vo.shop[idx+1]
        elseif self.duceNum == 2 then
            lastNum = cfg.limit - vo.shop[idx + SizeOfTable(vo.acCfg.shopList[1]) +1]
        elseif self.duceNum == 3 then
            lastNum = cfg.limit - vo.shop[idx + SizeOfTable(vo.acCfg.shopList[1]) + SizeOfTable(vo.acCfg.shopList[2]) + 1]
        end
    end
    if lastNum < 0 then
        lastNum = 0
    end

    local function touch(tag,object)
        if self.tv:getScrollEnable() == true and self.tv:getIsScrolled() == false then
            local function selectNumCallBack(selectNum)
                local function realSwitchSubTab(fn,data)
                    local ret,sData = base:checkServerData(data)
                    if ret == true and sData.data.pjlx then
                        acPjlxVoApi:updateData(sData.data.pjlx) 
                        G_dadian2("ac_pjlx_exchange_"..tag, selectNum)
                        FormatItem2(sData.data.pjlx.reward, true ,true)
                        self:updateUI()
                    end
                end
                socketHelper:pjlx_exchange(tag,selectNum,realSwitchSubTab)
            end
            local costItemTb = {acPjlxVoApi:getCostItem()}
            local costItemNumTb = {cfg.coinCost}
            local myCoinNum = vo.pjlx_a3
            if vo.version == 3 then
                myCoinNum = vo.pjlx_a6
            end
            if vo.version == 4 then
                myCoinNum = vo.pjlx_a9
            end
            if vo.version == 5 or vo.version == 6 then
                myCoinNum = vo.pjlx_a12
            end
            if vo.version == 7 then
                myCoinNum = vo.pjlx_a15
            end
            if vo.version == 8 then
                myCoinNum = vo.pjlx_a18
            end
            if vo.version == 9 then
                myCoinNum = vo.pjlx_a21
            end
            if vo.version == 10 then
                myCoinNum = vo.pjlx_a24
            end
            if vo.version == 11 then
                myCoinNum = vo.pjlx_a27
            end
            G_showPropExchangeSD(self.layerNum+1, cfg.r, costItemTb,costItemNumTb,{callback=selectNumCallBack, maxNum=math.min(lastNum, math.floor(myCoinNum/cfg.coinCost)), btnLable="code_gift",})
        end
    end

    local icon, iconScale = G_getItemIcon(itemInfo, 80, true, self.layerNum)
    icon:setAnchorPoint(ccp(0.5,0))
    icon:setTouchPriority(-(self.layerNum-1)*20-2)
    icon:setPosition(self.tvW*0.5, 65)
    cell:addChild(icon)
    
    if itemInfo.type == "p" then
        G_showPropDetail2(itemInfo.key,icon,nil,nil,self.layerNum,nil,-326,nil,-(self.layerNum - 1) * 20 - 3)
    end

    local picNumsStr = GetTTFLabel("x"..itemInfo.num,18)
    picNumsStr:setAnchorPoint(ccp(1,0))
    picNumsStr:setPosition(icon:getPositionX()+40,icon:getPositionY()+5)
    cell:addChild(picNumsStr)
    
    local btntag
    if self.duceNum == 1 then
        btntag = idx+1
    elseif self.duceNum == 2 then
        btntag = idx + SizeOfTable(vo.acCfg.shopList[1]) +1
    elseif self.duceNum == 3 then
        btntag = idx + SizeOfTable(vo.acCfg.shopList[1]) + SizeOfTable(vo.acCfg.shopList[2]) + 1
    end

    local btnItem1=GetButtonItem("ac_pjlx_tab3_shopcell_btn_nor.png","ac_pjlx_tab3_shopcell_btn_nor.png","ac_pjlx_tab3_shopcell_btn_gra.png",touch,btntag,getlocal(""),25)
    btnItem1:setAnchorPoint(ccp(0.5,0))
    local btn1=CCMenu:createWithItem(btnItem1);
    btn1:setTouchPriority(-(self.layerNum-1)*20-2);
    btn1:setPosition(ccp(self.tvW*0.5, 2))
    cell:addChild(btn1)

    if cfg.limit ~= nil then
        local numlast = lastNum.."/"..cfg.limit
        local numlb = GetTTFLabel(numlast, 18)
        numlb:setAnchorPoint(ccp(0.5, 0.5))
        numlb:setPosition(self.tvW*0.5, 55)
        cell:addChild(numlb, 2)
    end
    local totoaltscore = vo.tscore[1]+vo.tscore[2]+vo.tscore[3]+vo.tscore[4]
    local tipStr=getlocal("ac_pjlx_person_unluck1",{lastNum})
    local numStr=lastNum
    local isMask=false
    if cfg.limitType == 1 and totoaltscore < cfg.num then
        tipStr = "ac_pjlx_person_unluck1"
        numStr = cfg.num
        btnItem1:setEnabled(false)
        isMask = true
    elseif cfg.limitType==2 and vo.score[1]+vo.score[2]+vo.score[3]+vo.score[4] < cfg.num then
        tipStr = "ac_pjlx_sever_score_unluck1"
        numStr = cfg.num
        btnItem1:setEnabled(false)
        isMask=true
    elseif cfg.limitType==3 and (vo.maxrank == 0 or vo.maxrank > cfg.num or acPjlxVoApi:isOver()==false) and cfg.num ~= 0  then
        tipStr = "ac_pjlx_sever_rank_unluck1"
        numStr = cfg.num
        btnItem1:setEnabled(false)
        isMask=true
    end

    if lastNum < 1 then
        btnItem1:setEnabled(false)
        G_addWrapLb(btnItem1, ccp(btnItem1:getContentSize().width/2, btnItem1:getContentSize().height/2), getlocal("ac_pjlx_shop_saleempty"), G_getLS(18,16), 150, {anchorCcp=ccp(0.5, 0.5), lbType="center"})
    elseif isMask==true then
        G_addWrapLb(btnItem1, ccp(btnItem1:getContentSize().width/2, btnItem1:getContentSize().height/2), getlocal("ac_pjlx_shop_unlock"), G_getLS(18,16), 150, {anchorCcp=ccp(0.5, 0.5), lbType="center"})
    else
        local goldStr = "acPjlx_item3.png"
        if vo and vo.version == 3 then
            goldStr = "acPjlx_item6.png"
        end
        if vo and vo.version == 4 then
            goldStr = "acPjlx_item9.png"
        end
        if vo and vo.version == 5 or vo.version == 6 then
            goldStr = "acPjlx_item12.png"
        end
        if vo and vo.version == 7 then
            goldStr = "acPjlx_item15.png"
        end
        if vo and vo.version == 8 then
            goldStr = "acPjlx_item18.png"
        end
        if vo and vo.version == 9 then
            goldStr = "acPjlx_item21.png"
        end
        if vo and vo.version == 10 then
            goldStr = "acPjlx_item24.png"
        end
        if vo and vo.version == 11 then
            goldStr = "acPjlx_item27.png"
        end

        local goldIcon = CCSprite:createWithSpriteFrameName(goldStr)
        goldIcon:setScale(0.5)
        goldIcon:setAnchorPoint(ccp(0,0.5))
        goldIcon:setPosition(icon:getPositionX()-65,19)
        cell:addChild(goldIcon,1)
    
        local costStr = GetTTFLabelWrap(cfg.coinCost,20,CCSizeMake(70,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
        costStr:setAnchorPoint(ccp(0,0.5))
        costStr:setPosition(goldIcon:getPositionX()+45,goldIcon:getPositionY())
        cell:addChild(costStr,1)
    end


    if isMask==true then
        local tipLb = GetTTFLabel(getlocal(tipStr, {numStr}),G_getLS(18,14))
        tipLb:setAnchorPoint(ccp(0.5,1))
        tipLb:setPosition(self.tvW*0.5,self.tvH-15)
        tipLb:setColor(ccc3(168, 236, 249))
        tipLb:setDimensions(CCSizeMake(150, 0))
        cell:addChild(tipLb,2)
        local masksp = G_addScale9Sp(cell, ccp(0, 0), "BlackAlphaBg.png", CCRect(10, 10,1,1), CCSizeMake(cell:getContentSize().width,cell:getContentSize().height) )
        masksp:setOpacity(200)
    end

    if vo.version == 3 then
        if vo.pjlx_a6 < cfg.coinCost then
            btnItem1:setEnabled(false)
        end
    elseif vo.version == 4 then
        if vo.pjlx_a9 < cfg.coinCost then
            btnItem1:setEnabled(false)
        end
    elseif vo.version == 5 or vo.version == 6 then
        if vo.pjlx_a12 < cfg.coinCost then
            btnItem1:setEnabled(false)
        end
    elseif vo.version == 7 then
        if vo.pjlx_a15 < cfg.coinCost then
            btnItem1:setEnabled(false)
        end
    elseif vo.version == 8 then
        if vo.pjlx_a18 < cfg.coinCost then
            btnItem1:setEnabled(false)
        end
    elseif vo.version == 9 then
        if vo.pjlx_a21 < cfg.coinCost then
            btnItem1:setEnabled(false)
        end
    elseif vo.version == 10 then
        if vo.pjlx_a24 < cfg.coinCost then
            btnItem1:setEnabled(false)
        end
    elseif vo.version == 11 then
        if vo.pjlx_a27 < cfg.coinCost then
            btnItem1:setEnabled(false)
        end
    else
        if vo.pjlx_a3 < cfg.coinCost then
            btnItem1:setEnabled(false)
        end
    end
end

function acPjlxTab3:updateUI()
    local vo = acPjlxVoApi:getAcVo()
    if vo ~= nil then
        if activityVoApi:isStart(vo) == false then -- 活动突然结束了并且当前板子还打开着，就要关闭板子
          
        elseif self ~= nil and self.tv ~= nil then -- 如果数据发生了改变并且当前板子还打开着，就要刷新板子
            if self:checkCanRefresh() == true then
                local recordPoint = self.tv:getRecordPoint()
                self.tv:reloadData()
                self.tv:recoverToRecordPoint(recordPoint)
                if self.lb1 and tolua.cast(self.lb1,"CCLabelTTF") then
                    if vo.version == 3 then
                        self.lb1:setString(vo.pjlx_a6)
                    elseif vo.version == 4 then
                        self.lb1:setString(vo.pjlx_a9)
                    elseif vo.version == 5 or vo.version == 6 then
                        self.lb1:setString(vo.pjlx_a12)
                    elseif vo.version == 7 then
                        self.lb1:setString(vo.pjlx_a15)
                    elseif vo.version == 8 then
                        self.lb1:setString(vo.pjlx_a18)
                    elseif vo.version == 9 then
                        self.lb1:setString(vo.pjlx_a21)
                    elseif vo.version == 10 then
                        self.lb1:setString(vo.pjlx_a24)
                    elseif vo.version == 11 then
                        self.lb1:setString(vo.pjlx_a27)
                    else
                        self.lb1:setString(vo.pjlx_a3)
                    end
                end
            end
            if self.lb3 and tolua.cast(self.lb3,"CCLabelTTF") then
                local numStr3 = getlocal("ac_pjlx_shop_myScore", {vo.tscore[1]+vo.tscore[2]+vo.tscore[3]+vo.tscore[4]})
                self.lb3:setString(numStr3)
            end
            if self.lb2 and tolua.cast(self.lb2,"CCLabelTTF") then
                local num2 = vo.score[1]+vo.score[2]+vo.score[3]+vo.score[4]
                local numStr2 = getlocal("ac_pjlx_shop_serveScore", {num2})
                self.lb2:setString(numStr2)
            end
        end
    end
end

function acPjlxTab3:dispose()
    self.layerNum = nil
    self.parent = nil
    self.duceNum = nil
    self.lb2  = nil 
    self.lb3 = nil 
    self.tv = nil
    self.tvW = nil
    self.tvH = nil 
    if self.bgLayer ~= nil  and tolua.cast(self.bgLayer,"CCLayer") then
		self.bgLayer:removeFromParentAndCleanup(true)
		self.bgLayer=nil
	end
	self = nil
end
