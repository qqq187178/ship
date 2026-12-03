-- 联合利剑 航母总属性展示
zjdmxHMAttSD=newSmallDialog:new()

function zjdmxHMAttSD:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    return nc
end

function zjdmxHMAttSD:disposeOther()
    zjdmxVoApi:removeShowedDialog(self)

end

function zjdmxHMAttSD:initOtherParams(params)

end

function zjdmxHMAttSD:initContent()
    zjdmxVoApi:addShowedDialog(self)

    self.bgLayer:setOpacity(0)
    self.closeBtnItem:setVisible(false)
    if self.panelLineBg then
        self.panelLineBg:setVisible(false)
    end
    if self.titleBg then
        self.titleBg:setVisible(false)
    end
    local function closePanel()
        self:close()
    end
    local touchBg = G_addScale9Sp(self.bgLayer, ccp(G_SW /2,G_SH/2), "BlackAlphaBg.png", CCRect(10, 10, 1, 1), CCSizeMake(G_SW, G_SH), {childNum = 1, layerNum=self.layerNum, anchorCcp = ccp(0.5, 0.5), opacity = 0, touchNum=3, callFun = closePanel})

    -- 底图
    local bg = G_addSp_noPlist(self.bgLayer, "public/sio/zjdmx_HMInfoBkg.png", ccp(G_SW /2+15,G_SH/2), {anchorCcp=ccp(0.5,0.5), layerNum=self.layerNum, touchNum=4, callFun=function()end})
    local bgW, bgH = G_getW(bg), G_getH(bg)
    self.bgW = bgW
    self.bgH = bgH
    self.panelBg = bg
    G_addScale9Sp(bg, ccp(50, 80), "zjdmx_HMInfo.png", CCRect(136, 200, 1, 1), CCSizeMake(480, 650), {childNum = 1, anchorCcp = ccp(0, 0)})
    -- 关闭按钮
    local closeFunc = function()
        self:close()
    end

    G_addSp(bg,ccp(bgW-62, bgH-45),"ac_lhlj_close3.png", {callFun = closeFunc,layerNum = self.layerNum ,anchorCcp=ccp(0.5, 0.5), touchNum=5})

    -- 带兵量
    -- local lbY1 = bgH-108
    -- local tNum = zjdmxVoApi:getTroopsNum()
    -- local arrowSp = G_addSp(bg,ccp(297, lbY1),"ac_lhlj_arrow.png", {anchorCcp=ccp(0.5, 0.5)})
    
    -- local numLb1 = G_addLb(bg, ccp(arrowSp:getPositionX()+G_getW(arrowSp)/2-4, lbY1), getlocal("ac_lhlj_tNumLimit"), G_getLS(20, 18),{anchorCcp=ccp(0,0.5),childNum=1,fColor=G_ColorWhite})
    -- local numLb2 = G_addLb(bg, ccp(numLb1:getPositionX()+G_getW(numLb1)+15, lbY1), tNum, G_getLS(20, 18),{anchorCcp=ccp(0,0.5),childNum=1,fColor=ccc3(168, 255, 255)})
    -- local descLb = G_addWrapLb(bg, ccp(288, lbY1-G_getH(numLb2)/2-14), getlocal("ac_lhlj_tNumDesc"), G_getLS(18, 16), 260,{anchorCcp = ccp(0, 0.5),fColor=ccc3(175, 202, 216)})
    -- 属性信息汇总
    local attTitle = G_addWrapLb(bg, ccp(G_getW(bg)*0.5-20, bgH-90), getlocal("ac_lhlj_hmAtt"), G_getLS(20, 18), 245,{anchorCcp = ccp(0.5, 0.5), childNum=1,fColor=ccc3(255, 255, 255), lbType="center"})
    self:addAttInfo()

end

function zjdmxHMAttSD:addAttInfo()
    -- local hmAttSort={"speed","life","attack","defence","accurate","avoid","critical","decritical","pierce","block","critDmg","decritDmg"}
    local hmAttSort = zjdmxVoApi:getCfg().sort
    local hmPower, accessoryAtt, allAttTb = zjdmxVoApi:getPlayerInfoTb()
    local titleX = 120
    local attValueX = titleX + 330

    local showTb = {}
    table.insert(showTb, {getlocal("city_info_power"), hmPower})
    for k, v in pairs(hmAttSort) do
        local key = v
        local addValue = allAttTb[key] or 0
        if addValue > 0 then
            local nameStr = getlocal(string.format("zjdmx_property_%s", key), {""})
            local descStr = zjdmxVoApi:formatAttributeValue(key, addValue)
            table.insert(showTb, {nameStr, descStr})
        end
    end

    if #showTb>0 then                                                                                                                                             
        local cellWidth = 520
        local cellHeight = 110
        -- 显示部队列表
        local function showStoneTvCallBack(handler,fn,idx,cel)
            if fn=="numberOfCellsInTableView" then
                return #showTb
            elseif fn=="tableCellSizeForIndex" then
                return CCSizeMake(self.bgW,40)
            elseif fn=="tableCellAtIndex" then
                local cell=CCTableViewCell:new()
                cell:autorelease()

                -- if idx==0 then
                --     -- 航母战力
                --     local powerDesc = G_addWrapLb(cell,ccp(titleX, 20),getlocal("city_info_power"),18,G_getLS(75, 150), {fColor = ccc3(255,255,255),anchorCcp=ccp(0,0.5), lbType="left", childNum=3})
                --     local powerValue = G_addWrapLb(cell,ccp(attValueX, 20),hmPower,G_getLS(18,16), 60, {fColor = ccc3(255,255,255),anchorCcp=ccp(1,0.5), lbType="right", childNum=3})
                --     return cell
                -- end

                local title = G_addWrapLb(cell,ccp(titleX, 20),showTb[idx+1][1],G_getLS(18,16), 230, {fColor = ccc3(255,255,255),anchorCcp=ccp(0,0.5), lbType="left", childNum=3})
                local desc = G_addWrapLb(cell,ccp(attValueX, 20),showTb[idx+1][2],G_getLS(18,16), 100, {fColor = ccc3(255,255,255),anchorCcp=ccp(1,0.5), lbType="right", childNum=3})
                G_addSp(cell,ccp(self.bgW*0.5, 3),"zjdmx_HMInfo_line.png", {anchorCcp=ccp(0.5, 0.5)})

                return cell
            elseif fn=="ccTouchBegan" then
                return true
            elseif fn=="ccTouchMoved" then
            elseif fn=="ccTouchEnded"  then
            end
        end
        local hd1= LuaEventHandler:createHandler(showStoneTvCallBack)
        local listTv=LuaCCTableView:createWithEventHandler(hd1,CCSizeMake(self.bgW, self.bgH - 150 - 90),nil)
        listTv:setTableViewTouchPriority(-(self.layerNum-1)*20-5)
        listTv:setAnchorPoint(ccp(0,0))
        listTv:setPosition(0, 110)
        listTv:setMaxDisToBottomOrTop(80)
        self.panelBg:addChild(listTv,9)
    end
end
