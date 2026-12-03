-- 福利折扣 任务页签
acJlbyTab2=commonDialog:new()

function acJlbyTab2:new()
    local nc={}
    setmetatable(nc, self)
    self.__index=self

    return nc
end 

function acJlbyTab2:init(layerNum,parent)
    self.bgLayer=CCLayer:create()
    self.layerNum=layerNum
    self.parent=parent


    self:initTableView()
    return self.bgLayer
end

function acJlbyTab2:initTableView()
    local vo = acJlbyVoApi:getAcVo()
    local cfg = acJlbyVoApi:getCfg()

    self.cellHeight = 250
    self.storeList = vo.shopList
    self.tvTopY = G_SH-215

    local function callBack(...)
        return self:eventHandler(...)
    end
    local hd1= LuaEventHandler:createHandler(callBack)
    self.tv=LuaCCTableView:createWithEventHandler(hd1,CCSizeMake(G_SW, self.tvTopY-235),nil)
    self.tv:setPosition(ccp(0, 235))
    self.tv:setMaxDisToBottomOrTop(0)
    self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-4)
    self.bgLayer:addChild(self.tv,2)

    self:refreshBottom()
end

function acJlbyTab2:refreshBottom()
    local vo = acJlbyVoApi:getAcVo()
    local cfg = acJlbyVoApi:getCfg()
    if self.bkgSp then
        self.bkgSp:removeFromParentAndCleanup(true)
        self.bkgSp = nil
    end

    self.bkgSp = G_addSp(self.bgLayer, ccp(G_SW*0.5,0), "ac_jlby_bkg2.png", {anchorCcp=ccp(0.5, 0)})
    if G_is5x(1,2)==1 then
        G_addSp(self.bgLayer, ccp(0,0), "ac_newBkg.jpg", {anchorCcp=ccp(0,0), childNum=1})
        self.bkgSp:setPositionY(170)
    end
    
    local bkgSp = self.bkgSp

    local rdTb = {jlby={{a1=vo.a1,index=1},{a2=vo.a2,index=7},{a3=vo.a3,index=4},{a4=vo.a4,index=2},{a5=vo.a5,index=5},{a6=vo.a6,index=3},{a7=vo.a7,index=6},{a8=vo.a8,index=8}}}
    local jtb = FormatItem(rdTb, true, true)
    local sy = 60
    local iw = 50
    local sx = G_SW*0.5 - (#jtb-1)*(iw+20)*0.5 - iw*0.5
    self.itemPosTb = {}
    for k,v in pairs(jtb) do
        local ex = sx + (k-1)*(iw+20)

        -- if k==8 then
        --     G_addSp(bkgSp, ccp(ex-3.8, sy-3.8), "ac_jlby_icon_a8_bkg.png", {anchorCcp=ccp(0, 0), scale=0.9})
        -- end
        G_addSp(bkgSp, ccp(ex, sy), "ac_jlby_icon_"..v.key..".png", {anchorCcp=ccp(0, 0), scale=k==8 and 0.5 or 0.9})
        -- G_addItem(bkgSp, self.layerNum, ccp(ex, sy), iw, v, {anchorCcp=ccp(0,0),touchNum=2,isShowNum=false, isNoBg=true})
        local lbBkg = G_addSp(bkgSp, ccp(ex+iw*0.5,sy-5), "ac_jlby_num_bkg.png", {anchorCcp=ccp(0.5, 1)})
        local lb=GetTTFLabel(FormatNumber(v.num),20)
        lb:setAnchorPoint(ccp(0.5, 0.5))
        lb:setPosition(G_getC(lbBkg))
        lbBkg:addChild(lb)
        lb:setColor(v.num>0 and G_ColorEquipGreen or G_ColorRed)
        if v.num<1 then
            G_addSp(bkgSp, ccp(ex, sy), "ac_jlby_mask_icon.png", {anchorCcp=ccp(0, 0), scale=0.9, childNum=5})
        end
        self.itemPosTb[v.key]=ccp(ex, sy + G_getPy(bkgSp))
    end


    local costNum
    if vo.rFlag==nil or vo.rFlag~=true then
        costNum = 0
    elseif vo.rst>=#cfg.rdim then
        costNum = cfg.rdim[#cfg.rdim]
    else
        costNum = cfg.rdim[vo.rst+1]
    end
    local sy = 155
    local btn = G_addBtn(self.bkgSp, self.layerNum, ccp(G_SW*0.5, sy), getlocal("ac_jlby_btn_change"), "newUI_btn5.png", "newUI_btn5.png", function()
            local function getTechDataCallback(fn,data)
                local ret,sData=base:checkServerData(data)
                if ret==true then
                    if sData.data and sData.data.jlby then
                        acJlbyVoApi:updateData(sData.data.jlby)
                        playerVoApi:setGems(playerVoApi:getGems()-costNum)
                        self:updateUI()
                    end
                end
            end
            local function callFun()
                socketHelper:jlby_refreshS( getTechDataCallback)
            end
            if costNum==0 then
                callFun()
            else
                local tipsStr = getlocal("ac_jlby_exchage_tips3", {costNum})
                smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),callFun,getlocal("dialog_title_prompt"),tipsStr,nil,self.layerNum+1,nil,nil,nilFunc,getlocal("confirm"),getlocal("cancel"))
            end
        end, {anchorCcp=ccp(0.5,0)})
    sy = sy + 66

    if costNum==0 then
        G_addLb(self.bkgSp, ccp(G_SW/2, sy), getlocal("daily_lotto_tip_2"), 20, {anchorCcp=ccp(0.5, 0.5), childNum=1, fColor=G_ColorEquipGreen})
    else
        G_addSp(self.bkgSp, ccp(G_SW/2, sy), "GoldImage.png", {anchorCcp=ccp(1,0.5), scale=0.5})
        G_addLb(self.bkgSp, ccp(G_SW/2, sy), costNum, 20, {anchorCcp=ccp(0, 0.5), childNum=1, fColor=playerVoApi:getGems()<costNum and G_ColorRed})
    end
    btn:setEnabled(playerVoApi:getGems()>=costNum)
end


function acJlbyTab2:eventHandler(handler,fn,idx,cel)
    if fn=="numberOfCellsInTableView" then
        return math.ceil(#self.storeList/3)
    elseif fn=="tableCellSizeForIndex" then
        return CCSizeMake(G_SW, self.cellHeight)
    elseif fn=="tableCellAtIndex" then
        local cell=CCTableViewCell:new()
        cell:autorelease()
        local vo = acJlbyVoApi:getAcVo()
        -- local rdTb = {jlby={{a1=vo.a1,index=1},{a2=vo.a2,index=2},{a3=vo.a3,index=3},{a4=vo.a4,index=4},{a5=vo.a5,index=5}}}

        for i=1,3 do
            local index = idx*3+i
            local info = self.storeList[index]
            if info then
                local rd = FormatItem(info.r)[1]
                local sx = 20 + (i-1) * 200
                local bkgSp = G_addSp(cell, ccp(sx, self.cellHeight), "ac_jlby_cellBkg.png", {anchorCcp=ccp(0, 1)})
                local bw = G_getW(bkgSp)
                local bh = G_getH(bkgSp)
                G_addItem(bkgSp, self.layerNum, ccp(bw*0.5, bh-15), 100, rd, {anchorCcp=ccp(0.5,1),touchNum=2})

                local jtb2 = FormatItem(info.c)
                local jtb={}
                local enoughtNum = 0
                for k,v in pairs(jtb2) do
                    local needNum = 0
                    if vo[v.key] and vo[v.key]<v.num then
                        needNum=(v.num-vo[v.key])
                    end
                    enoughtNum = enoughtNum+needNum
                    for i=1,v.num do
                        local iv = G_clone(v)
                        iv.num=1
                        iv.noHas = (v.num-i)<needNum
                        table.insert(jtb, iv)
                    end
                end
                local sy = 50
                local iw = 30
                local sx = bw*0.5 - (#jtb-1)*(iw+5)*0.5 - iw*0.5
                local itb = {}
                for k,v in pairs(jtb) do
                    local ex = sx + (k-1)*(iw+5)
                    G_addSp(bkgSp, ccp(ex, sy), "ac_jlby_icon_"..v.key..".png", {anchorCcp=ccp(0, 0), scale=0.5})
                    if v.noHas then
                        G_addSp(bkgSp, ccp(ex, sy), "ac_jlby_mask_icon.png", {anchorCcp=ccp(0, 0), scale=0.5, childNum=5})
                    end
                    
                    local ty = self.tvTopY - (idx+1) * self.cellHeight
                    table.insert(itb, {v, v.noHas, ccp(ex+G_getPx(bkgSp), ty+sy+iw*0.5), ccp(G_getPx(bkgSp)+bw*0.5, ty+self.cellHeight-G_getH(bkgSp)*0.5), idx})
                end
                local canBuy = vo.a8>=enoughtNum
                local btnStr = vo.buyList[index]~=1 and getlocal("activity_loversDay_tab2") or getlocal("ac_wrtg_lb6")
                local buyBtn = G_addBtn(bkgSp, self.layerNum, ccp(bw*0.5,5), btnStr, "ac_jlby_btn2.png", "ac_jlby_btn2.png", function()
                    if canBuy==false then
                        smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("activity_newTech_pNotEnought"),30)
                        return
                    end
                    if acJlbyVoApi:canGetNum()<1 and rd.type=="sft" and string.match(rd.key, "^g") == "g" then
                        G_showTipsDialog(getlocal("ship_merge_max_tips"))
                        return 
                    end
                    local function sureFun()
                        local function getTechDataCallback(fn,data)
                            local ret,sData=base:checkServerData(data)
                            if ret==true then
                                if sData.data and sData.data.jlby then
                                    acJlbyVoApi:updateData(sData.data.jlby)
                                    acJlbyVoApi:getAcVo():setBagNum(SizeOfTable(sData.data.shipFormation and sData.data.shipFormation.ginfo or {}))
                                    self:playEff(sData.data.reward, itb)
                                    G_dadian2("ac_jlby_exchange_"..rd.type.."_"..rd.key, 1)
                                    for k3,v3 in pairs(itb) do
                                        G_dadian2("ac_jlby_cost_"..(v3[2] and "a8" or v3[1].key), 1)
                                    end
                                end
                            end
                        end
                        socketHelper:jlby_shop(index, getTechDataCallback)
                    end
                    local tipsStr = enoughtNum>0 and getlocal("ac_jlby_exchage_tips2", {enoughtNum}) or getlocal("ac_jlby_exchage_tips1")
                    smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),sureFun,getlocal("dialog_title_prompt"),tipsStr,nil,self.layerNum+1,nil,nil,nilFunc,getlocal("confirm"),getlocal("cancel"))
                   
                end, {anchorCcp=ccp(0.5,0)})
                buyBtn:setEnabled(vo.buyList[index]~=1)
            end
        end

        return cell
    elseif fn=="ccTouchBegan" then
        return true
    elseif fn=="ccTouchMoved" then
    elseif fn=="ccTouchEnded"  then
    end
end

function acJlbyTab2:playEff(rewardTb, itb)
    local function overFun()
        self.bkgSp:stopAllActions()
        self:removeForbidLayer()
        FormatItem2(rewardTb, true, true)
        self:updateUI()
    end

    self:addForbidLayer(overFun)
    for k,v in pairs(itb) do
        local spos = self.itemPosTb[v[1].key]
        local epos = v[3]
        local icon = G_addSp(self.bgLayer, spos, "ac_jlby_icon_"..(v.noHas and "a8" or v[1].key)..".png", {anchorCcp=ccp(0, 0), scale=0.9, childNum=100})
        -- G_addItem(self.bgLayer, self.layerNum, spos, 50, v[1], {anchorCcp=ccp(0,0),touchNum=2,isShowNum=false, isNoBg=true, childNum=100})

        E_dealyFun(icon, (k-1)*0.1, function()
            E_rotateTo(icon, 360, 0.35)
            E_moveTo(icon, epos, 0.35, function()
                G_addOneEff(self.bgLayer, ccp(v[3].x+15, v[3].y+15), 7, "ac_jlby_e", {blendInfo={GL_SRC_ALPHA,GL_ONE}, delay = 0.08, isOne=true, callBack=nil, childNum=101})

                icon:stopAllActions()
                icon:removeFromParentAndCleanup(true)
                icon = nil
            end)
            E_scaleTo(icon, 0.5, 0.35)
            if k==#itb then
                E_dealyFun(self.bkgSp, 0.55, function()
                    overFun()
                    G_addOneEff(self.bgLayer, v[4], 10, "ac_jlby_exchange", {blendInfo={GL_SRC_ALPHA,GL_ONE}, delay = 0.08, isOne=true, childNum=102})
                end)
            end
        end)
    end
end

function acJlbyTab2:addForbidLayer(touchCallBack)
    local function touch()
       if touchCallBack then
            touchCallBack()
       end
    end
    if self.forbidLayer == nil then
        self.forbidLayer=LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),touch)
        self.forbidLayer:setTouchPriority(-(self.layerNum-1)*20-8)
        self.forbidLayer:setContentSize(G_VisibleSize)
        self.forbidLayer:setOpacity(0)
        self.forbidLayer:setPosition(getCenterPoint(self.bgLayer))
        self.bgLayer:addChild(self.forbidLayer,10);
    end
end

function acJlbyTab2:removeForbidLayer()
    if self.forbidLayer then
        self.forbidLayer:removeFromParentAndCleanup(true)
        self.forbidLayer = nil
    end
end

function acJlbyTab2:refreshTv()
    if self.parent and  self.parent:checkCanRefresh() == true then
        G_showLoginLoading()
        local vo = acJlbyVoApi:getAcVo()
        self.storeList = vo.shopList
        local recordPoint=self.tv:getRecordPoint()
        self.tv:reloadData()
        self.tv:recoverToRecordPoint(recordPoint)
        G_cancleLoginLoading()
    end
end

function acJlbyTab2:updateUI()
    self:refreshTv()
    self:refreshBottom()
end

function acJlbyTab2:dispose()
    self.layerNum = nil
    self.tv = nil
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer=nil
    end
end

