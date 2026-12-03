
shipFMMergeGemDialog=commonDialog:new()

function shipFMMergeGemDialog:new(layerNum,notCheckGuid)
    
    local nc={}
    setmetatable(nc,self)
    self.__index=self
    self.curPage = 1
    self.selectTabIndex = 1
    self.selectBottomIndex = 1
    self.tabNodeArr = {}
    self.recordPos = {}
    self.bottomNodeArr = {}
    self.gmergeNodeArr = {}
    self.isClick = true
    self.needRefresh = true
    return nc
end

--设置对话框里的tableView
function shipFMMergeGemDialog:initTableView()

    if self.panelLineBg then
        self.panelLineBg:setVisible(false)
    end

    self.topSp = G_addSp_noPlist(self.bgLayer, "public/shipFormation/sf_merge_top.png", ccp(G_SW/ 2,G_SH - 79), {anchorCcp=ccp(0.5,1), childNum=0})
    self.bottomSp = G_addSp_noPlist(self.bgLayer, "public/shipFormation/sf_merge_bottom.png", ccp(G_SW/ 2,G_SH - G_getH(self.topSp) - 79), {anchorCcp=ccp(0.5,1), childNum=0})

    self.refreshTimeLb = G_addWrapLb(self.bgLayer,ccp(G_SW / 2 - 30,G_SH - 113),"",G_getLS(22,20),G_SW, {fColor = ccc3(249, 169, 98),anchorCcp=ccp(0.5,0.5), lbType="center", childNum=1})

    --拼合令牌
    local function callFunc()
        if G_checkClickEnable()==false then
            do return end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        if not self.isClick then
            return
        end
        local cur,max = shipFormationVoApi:getCurAndMaxGemNum()
        if cur >= max then
            G_showTipsDialog(getlocal("ship_merge_max_tips"))
            return 
        end

        local gdata = self.gmerge[self.curPage]
        if gdata.data[2] == 0 then
            G_showTipsDialog(getlocal("sc_refresh_gem_no_tips"))
            return 
        end

        local num = shipFormationVoApi:getPropNum(self.tabData[self.selectBottomIndex].key)
        if num <= 0 then
            G_showTipsDialog(getlocal("backstage30055"))
            return 
        end

        local callback = function(data)
            if SizeOfTable(data) == 0 then
                self:showAni()
            else
                self:showAni(data)
            end
        end
        shipFormationVoApi:shipFormationMerge(self.tabData[self.selectBottomIndex].key,self.curPage,callback)
    end
    G_addBtn(self.topSp, self.layerNum, ccp(G_SW / 2,19),getlocal("sf_merge_btn"), "sf_merge_phlp.png", "sf_merge_phlp.png", callFunc, {anchorCcp=ccp(0.5, 0)})
    
    
    -- local tb = {paramTb = {},anchorCcp = ccp(0,1)}
    -- G_addInfoBtn(self.bgLayer, self.layerNum, ccp(25, G_SH-89), 4, "ac_merge_info",tb)

    self.midIcon = G_addSp(self.topSp,ccp(G_getW(self.topSp) / 2,G_getH(self.topSp) - 295),"sf_merge_gem_icon3.png",{anchorCcp = ccp(0.5,0.5)})
    local leftSp = G_addSp(self.topSp,ccp(0,G_getH(self.topSp) - 178),"sf_merge_left.png",{anchorCcp = ccp(0,1)})
    self.leftIcon = G_addSp(leftSp,ccp(50,G_getH(leftSp) / 2),"shipFormation_f211_icon.png",{scale = 1,anchorCcp = ccp(0.5,0.5)})
    local rightSp = G_addSp(self.bgLayer,ccp(550,G_SH - 384.5),"sf_merge_right.png",{anchorCcp = ccp(0.5,0.5)})
    G_addSp(self.bgLayer,ccp(435,G_SH - 340),"sf_merge_arraw.png",{childNum = 3,anchorCcp = ccp(0,1)})
    
    self.midIcon:setVisible(false)
    self.leftSp = leftSp
    self.tabList = shipFormationVoApi:getGemTabList()
    self.gmerge = shipFormationVoApi:getGmergeList()
    self:initTabList()
    self:initGemDebirs()
    local x1,y1 = self.leftIcon:getPosition()
    self.recordPos[1] = ccp(x1,y1)

    local function dialogListener(event,data)
        if G_checkCanRrefreshAfterRequest(self) then
            if data.type == "xiangqian" then
                self:close()
            end
        end
    end
    self.dialogListener=dialogListener
    eventDispatcher:addEventListener("shipFormation.ChangeGem",self.dialogListener)
end

--页签
function shipFMMergeGemDialog:initTabList()
    local clickTab = function(t1,t2,tag)
        if G_checkClickEnable()==false then
            do return end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        if self.selectTabIndex ~= tag then
            self.selectTabIndex = tag
            self:refreshTab()
        end
    end
    for k,v in pairs(self.tabList) do
        local x = (k - 1) * 80 + 40 + 80
        local node = G_addNode(self.bottomSp,ccp(x,G_getH(self.bottomSp) - 5),{anchorCcp = ccp(0.5,1), size = CCSizeMake(80, 70)})
        local t_sel = G_addSp(node,getCenterPoint(node),"sf_merge_tab_sel.png",{callFun = clickTab,tag = k,layerNum = self.layerNum,anchorCcp = ccp(0.5,0.5),touchNum = 8})
        local t_icon = G_addSp(node,ccp(G_getW(node) / 2,G_getH(node)),"sf_merge_gem_shape" .. k .. ".png",{scale = 0.6,anchorCcp = ccp(0.5,1)})
        local t_line = G_addSp(node,ccp(G_getW(node),G_getH(node)),"sf_merge_line.png",{anchorCcp = ccp(1,1)})
        t_sel:setVisible(false)
        if k == 1 then
            local t_line = G_addSp(node,ccp(0,G_getH(node)),"sf_merge_line.png",{anchorCcp = ccp(0,1)})
        end
        self.tabNodeArr[k] = {sel = t_sel,icon = t_icon,node = node}
    end

    local clickList = function(t1,t2,tag)
        if G_checkClickEnable()==false then
            do return end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        if self.selectBottomIndex ~= tag then
            self.selectBottomIndex = tag
            self:refreshBottomNode()
        end
    end
    for i = 1,4 do
        local x = 149 + (i - 1) * (94 + 18)
        local node = G_addNode(self.bottomSp,ccp(x,G_getH(self.bottomSp) - 162),{anchorCcp = ccp(0.5,0.5), size = CCSizeMake(94, 108)})
        local b_g = G_addSp(node,getCenterPoint(node),"sf_merge_sp_f.png",{anchorCcp = ccp(0.5,0.5)})
        local b_sel = G_addSp(node,getCenterPoint(node),"sf_merge_sp_sel.png",{callFun = clickList,tag = i,layerNum = self.layerNum,anchorCcp = ccp(0.5,0.5),touchNum = 8})
        local b_icon = G_addSp(node,getCenterPoint(node),"sf_merge_gem_shape1.png",{scale = 0.7,anchorCcp = ccp(0.5,0.5)})
        local b_num = G_addLb(node,ccp(G_getW(node) / 2,-17),"X",G_getLS(18,18),{anchorCcp = ccp(0.5,0.5)})
        self.bottomNodeArr[i] = {b_num = b_num,node = node,sel = b_sel,icon = b_icon}
    end

    self:refreshTab()
end

--刷新列表
function shipFMMergeGemDialog:refreshTab()
    for k,v in pairs(self.tabNodeArr) do
        v.sel:setVisible(k == self.selectTabIndex)
    end
    self.tabData= self.tabList[self.selectTabIndex] or {}
    
    for k,v in pairs(self.bottomNodeArr) do --"sf_merge_gem_" .. gdata.data[1] .. ".png"
        G_changeSprite(v.icon, self:getGemPic(self.tabData[k].key))
        self:refreshOneBottomNode(k)
    end

    self:refreshBottomNode()
end

function shipFMMergeGemDialog:refreshBottomNode()
    for k,v in pairs(self.bottomNodeArr) do
        v.sel:setVisible(k == self.selectBottomIndex)
    end
    local key =  self.tabData[self.selectBottomIndex].key
    G_changeSprite(self.leftIcon, self:getGemPic(key))
    self.leftIcon:setPosition(ccp(50,G_getH(self.leftSp) / 2))
    self.midIcon:setVisible(false)
end

function shipFMMergeGemDialog:refreshOneBottomNode(index)
    local idx = index or self.selectBottomIndex
    local num = shipFormationVoApi:getPropNum(self.tabData[idx].key)
    self.bottomNodeArr[idx].b_num:setString("X" ..num)
    self.bottomNodeArr[idx].b_num:setColor(num > 0 and G_ColorWhite or G_ColorRed)
end


function shipFMMergeGemDialog:getGemPic(gid) --shipFormation_f211_icon
    return "shipFormation_" ..gid .. "_icon.png"
end
--宝石碎片
function shipFMMergeGemDialog:initGemDebirs()
    if self.pageObj and self.pageObj.bgLayer then
        self.pageObj.bgLayer:removeFromParentAndCleanup(true)
    end
    self.gmerge = shipFormationVoApi:getGmergeList()
    local len= SizeOfTable(self.gmerge)
    local pageIdx = 1
    local slideArea = CCRect(492,G_SH-657, 145, 540)
    local item_scaleTb = {1, 1, 1, 1, 1, 1, 1}
    local ix = 72.5
    local iy = 540
    local item_posTb = {ccp(ix,665), ccp(ix,537), ccp(ix,409), ccp(ix,281), ccp(ix,153), ccp(ix,25), ccp(ix,-103)}
    local item_tintTb = {180, 180, 180, 255, 180, 180, 180}
    local gdata = self.gmerge[pageIdx]
    if gdata.data[2] == 0 then
        item_tintTb[4] = 180
    end
    local function createItem(idx, ischeck)
        local scrollItem, selectSp
        --刷新碎片
        local refreshBack = function(t1,t2,tag)
            if G_checkClickEnable()==false then
                do return end
            else
                base.setWaitTime=G_getCurDeviceMillTime()
            end
            local costNum = shipFormationVoApi:getRefreshGemDebrisCostNum(tag)
            local refreshBack = function() 
                local callback = function(data)
                    G_showTipsDialog(getlocal("ac_jhsr_lb7"))
                    playerVoApi:setGems(playerVoApi:getGems()-costNum)
                    self:refreshPage(tag)
                end
                shipFormationVoApi:shipFormationRefreshgm(tag,callback)
            end
            self:refreshGemDebris(refreshBack,tag)
        end

        local gdata = self.gmerge[idx]
        scrollItem = CCSprite:createWithSpriteFrameName("sf_merge_cgd.png")
        selectSp = G_addSp(scrollItem,getCenterPoint(scrollItem),"sf_merge_cgd_sel.png",{anchorCcp = ccp(0.5,0.5)})
        local icon = G_addSp(scrollItem,getCenterPoint(scrollItem),self:getGemPic(gdata.data[1]),{scale = 1,anchorCcp = ccp(0.5,0.5)})
        local refSp = G_addSp(scrollItem,ccp(G_getW(scrollItem),2),"sf_merge_refresh.png",{callFun = refreshBack,tag = idx,layerNum = self.layerNum + 1,anchorCcp = ccp(1,0)})
        local yph = G_addSp(scrollItem,ccp(92,17),"sf_merge_yph.png",{anchorCcp = ccp(0.5,0.5)})
        self.gmergeNodeArr[idx] = {node = scrollItem, icon = icon, refSp = refSp, yph = yph}
        if ischeck == true then --被选中
            selectSp:setVisible(true)
        else
            selectSp:setVisible(false)
        end

        if gdata.data[2] == 0 then
            yph:setVisible(true)
            refSp:setVisible(false)
            refSp:setScale(0)
        else
            yph:setVisible(false)
            refSp:setVisible(true)
            refSp:setScale(1)
        end
        return scrollItem
    end
    local pageList = {pageIdx-2, pageIdx-1, pageIdx, pageIdx+1, pageIdx+2} --初始页码序列
    if pageIdx==1 then
        pageList = {len-1, len, 1, 2, 3}
    elseif pageIdx==2 then
        pageList = {len, 1, 2, 3, 4}
    elseif pageIdx==len then
        pageList = {len-2, len-1, len, 1, 2}
    elseif pageIdx==len-1 then
        pageList = {len-3, len-2, len-1, len, 1}
    end
    local function createScrollItemCallback(itemIdx, ischeck)
        return createItem(itemIdx, ischeck)
    end
    local function showProps(idx)
        local idx=tonumber(idx)
        if self.pageObj and self.pageObj.refreshItem and self.pageObj.item_tintTb then
            local gdata = self.gmerge[idx]
            if gdata.data[2] == 0 then
                self.pageObj.item_tintTb[4] = 180
            else
                self.pageObj.item_tintTb[4] = 255
            end
            self.pageObj:refreshItem(idx, true)
        end
        if idx ~= self.curPage then
            self.curPage = idx
            -- self:refreshPage(idx)
            local x2,y2 = self.gmergeNodeArr[self.curPage].icon:getPosition()
            self.recordPos[2] = ccp(x2,y2)
        end
        self.midIcon:setVisible(false)
    end
    local function turnPageCallback(idx)
        if self.pageObj and self.pageObj.refreshItem then
            self.pageObj:refreshItem(idx, false)
        end
    end
    require "luascript/script/global/ScrollPage"
    local controller = {pos = item_posTb, scale = item_scaleTb, tint = item_tintTb, mt = 0.3, slideArea = slideArea, createScrollItemCallback = createScrollItemCallback, callback = showProps, turnPageCallback = turnPageCallback}
    self.pageObj = ScrollPage:create(pageList, len, controller, self.layerNum)
    self.pageObj.bgLayer:setPosition(0, 0)
    self.bgLayer:addChild(self.pageObj.bgLayer, 2)

    --遮罩 防止点穿
    local topForbidSp = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png", CCRect(10, 10, 1, 1), function()end)
    topForbidSp:setContentSize(CCSizeMake(145,80))
    topForbidSp:setTouchPriority(-(self.layerNum - 1) * 20 - 7)
    topForbidSp:setAnchorPoint(ccp(0,1))
    topForbidSp:setPosition(ccp(0,0))
    topForbidSp:setVisible(false)
    self.pageObj.clipperAreaSp:addChild(topForbidSp)


    local topForbidSp1 = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png", CCRect(10, 10, 1, 1), function()end)
    topForbidSp1:setContentSize(CCSizeMake(145,50))
    topForbidSp1:setTouchPriority(-(self.layerNum - 1) * 20 - 7)
    topForbidSp1:setAnchorPoint(ccp(0,0))
    topForbidSp1:setPosition(ccp(0,540))
    topForbidSp1:setVisible(false)
    self.pageObj.clipperAreaSp:addChild(topForbidSp1)
end

function shipFMMergeGemDialog:refreshPage(idx)
    self.gmerge = shipFormationVoApi:getGmergeList()
    local gdata = self.gmerge[idx]
    local node = self.gmergeNodeArr[idx]
    if gdata.data[2] == 0 then
        node.yph:setVisible(true)
        node.refSp:setVisible(false)
        node.refSp:setScale(0)
    else
        node.yph:setVisible(false)
        node.refSp:setVisible(true)
        node.refSp:setScale(1)
    end
    G_changeSprite(node.icon, self:getGemPic(gdata.data[1]))
end

--刷新当前碎片
function shipFMMergeGemDialog:refreshGemDebris(onConfirm,tag)
    local costNum = shipFormationVoApi:getRefreshGemDebrisCostNum(tag)
    local item={u={gems = costNum}}
    item=FormatItem(item)[1]
    local tipStr = getlocal("sc_refresh_gem_cost_tips", {item.num, item.name})
    local ptb = {
        tipStr = tipStr,
        closeCallBack = function()

        end
    }
    warAirShipVoApi:showUseDialog(self.layerNum, item, onConfirm,1,ptb)
end

function shipFMMergeGemDialog:tick()
    if self.needRefresh == true and self.refreshTimeLb and tolua.cast(self.refreshTimeLb, "CCLabelTTF") then
        local time= shipFormationVoApi:getRefreshGemDebrisTime()
        if time >= 0 then
            local timeTickStr = GetTimeStrForFleetSlot(time)
            self.refreshTimeLb:setString(getlocal("sc_refresh_gem_time_tips", {timeTickStr}))
        else
            self.needRefresh = false
            local function callback()
                self:initGemDebirs()
                self.needRefresh = true
            end
            shipFormationVoApi:requestInit(callback)
        end
    end
end

function shipFMMergeGemDialog:showAni(data)
    --宝石偏移 为了显得更完整
    local offsetx = 8
    local offsety = 8
    local posarr = {
        ["f112"] = 1,["f212"] = 1,["f312"] = 1,["f412"] = 1,
        ["f122"] = 2,["f222"] = 2,["f322"] = 2,["f422"] = 2,
        ["f132"] = 3,["f232"] = 3,["f332"] = 3,["f432"] = 3,
        ["f142"] = 4,["f242"] = 4,["f342"] = 4,["f442"] = 4,
        ["f152"] = 5,["f252"] = 5,["f352"] = 5,["f452"] = 5,
        ["f162"] = 6,["f262"] = 6,["f362"] = 6,["f462"] = 6,
    }
    local offset = {
        {20,13},{30.5,6},{19.5,15.5},{0.5,30},{25,-10},{10.5,-15}
    }
    

    self.isClick = false
    local icon = self.gmergeNodeArr[self.curPage].icon
    self.gmergeNodeArr[self.curPage].icon:setVisible(false)

    local pos1 = self.midIcon:convertToWorldSpaceAR(ccp(0, 0))
    local pos2 = self.leftSp:convertToNodeSpace(pos1)
    local move = CCMoveTo:create(0.4, ccp(pos2.x - offsetx,pos2.y -offsety))
    local seq = G_getActionSequence({move,})
    self.leftIcon:runAction(seq)

    local pos3 = icon:convertToWorldSpace(ccp(0, 0))
    local pos4 = self.leftSp:convertToNodeSpace(pos3)
    local gdata = self.gmerge[self.curPage]
    local pic = self:getGemPic(gdata.data[1])
    local rightMoveSp = G_addSp(self.leftSp,pos4,pic,{childNum = 5,scale = 1,anchorCcp = ccp(0.5,0.5)})
    
  
    local pk = posarr[gdata.data[1]]
    local cpos = offset[pk]
    local move2 = CCMoveTo:create(0.4,ccp(pos2.x + cpos[1] - offsetx,pos2.y +cpos[2] -offsety))
    local callBack = CCCallFunc:create(function()
    end)
    local seq2 = G_getActionSequence({move2,callBack})
    rightMoveSp:runAction(seq2)

    local function effBack()
        self.isClick = true
        if data and data[1] then
            self.midIcon:setVisible(true)
            local gdata = shipFormationVoApi:getGemData(data[1])
            local icon = "shipFormation_" .. gdata[1] .. "_bag_icon.png"
            G_changeSprite(self.midIcon, icon)
            G_showTipsDialog(getlocal("sf_merge_ok"))
            local newdata = G_clone(gdata)
            newdata[5] = data[1]
            shipFormationVoApi:showGemDetailSD(self.layerNum + 1 or 1,newdata)
        else
            G_showTipsDialog(getlocal("sf_merge_fail"))
        end
        self:refreshPage(self.curPage)
        self:refreshOneBottomNode()
        self.gmergeNodeArr[self.curPage].icon:setVisible(true)
        self.leftIcon:setPosition(self.recordPos[1])
        rightMoveSp:removeFromParentAndCleanup(true)
    end

    local effimg = "sc_merge_eff_shib_"
    if data then        --成功
        local quility = self.tabData[self.selectBottomIndex].quality
        effimg = "sc_merge_eff_"  .. quility .. "_"
    end
    G_addOneEff(self.bgLayer, ccp(G_SW / 2, G_SH - 373), 10, effimg, {delayTime2 = 0.2,callBack = effBack, isOne = true,delay = 0.1, childNum=3, scale=1,blendInfo={GL_SRC_ALPHA,GL_ONE}})
end

function shipFMMergeGemDialog:dispose()
    G_rj("public/shipFormation/sf_merge_top.png")
    G_rj("public/shipFormation/sf_merge_bottom.png")
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer=nil
    end
    eventDispatcher:removeEventListener("shipFormation.ChangeGem",self.dialogListener)
end




