require "luascript/script/game/module/aiTroops/view/aiTroopsInfoDialog"

-- 通用的选择舰队的面板
aiTroopsSelectDialog = smallDialog:new()
function aiTroopsSelectDialog:new()

    local nc = {}
    setmetatable(nc, self)
    self.__index = self
    
    nc.dialogWidth = 640
    nc.dialogHeight = G_VisibleSizeHeight - 300
    
    nc.myTouchSp = nil -- 当前选中的舰船
    nc.keyTable = nil -- 舰队顺序table，里面只有key
    nc.shipTable = nil -- 舰队数据table，里面是键值对
    nc.troopNum = nil -- 带兵量

    nc.cellNum = 0
    nc.oneRowNum = 3
    nc.shipIconTb = {}
    nc.six=nil
    nc.selectTb={} -- 可选择的ai部队

    return nc
end

function aiTroopsSelectDialog:init(params)
    
    self.layerNum = params.layerNum
    local selectOkCallBack = params.callBack
    local type=params.type

    local function closeFun()
        PlayEffect(audioCfg.mouseClick)
        return self:close()
    end
    
    self.bgLayer,self.dialogLayer=G_getSmallDialogBase(640, self.dialogHeight, "aiTroops_lb58", closeFun, self.layerNum, 9)

    local function sureHandler()
        if selectOkCallBack then
            local aiVo=self.selectTb[self.six]
            selectOkCallBack(aiVo)
        end
        self:close()
    end
    G_addBtn(self.bgLayer, self.layerNum, ccp(self.dialogWidth/2, 50), getlocal("ok"), G_UI_Btn5, G_UI_Btn5, sureHandler, {anchorCcp=ccp(0.5, 0.5), touchNum=9})

    local allAiTb=AITroopsFleetVoApi:getTroopsId()
    allAiTb=AITroopsFleetVoApi:getCanUseAITroopsList2(type, nil, nil, allAiTb)
    local useAiTb=AITroopsFleetVoApi:allAtkAITroops(type)
    local setAiTb=AITroopsFleetVoApi:getAITroopsTb()
    
    for k,v in pairs(setAiTb) do
        table.insert(useAiTb, v)
    end
    
    self.selectTb={}
    for k,v in pairs(allAiTb) do
        local isUse=false
        for k2,v2 in pairs(useAiTb) do
            if v==v2 then
                isUse=true
            end
        end
        if isUse==false then
            local aiVo=aiTroopsVoApi:getAiVoByAid(v)
            table.insert(self.selectTb, aiVo)
        end
    end

    local function sortFun(a,b)
        if a.aiCfg.quality>b.aiCfg.quality then
            return true
        elseif a.aiCfg.quality==b.aiCfg.quality and a:getQD()>b:getQD() then
            return true
        end
    end
    table.sort(self.selectTb, sortFun)


    self.tjTb=AITroopsFleetVoApi:getTroops3(type)
    self:initTableView()
    self:show()
end

--设置对话框里的tableView
function aiTroopsSelectDialog:initTableView()
    self.cellWidth = self.dialogWidth
    self.cellHeight = 250
    self.cellNum = SizeOfTable(self.selectTb)
    self.cellNum = math.ceil(self.cellNum/self.oneRowNum)
    local function callBack(...)
        return self:eventHandler(...)
    end
    local hd = LuaEventHandler:createHandler(callBack)
    self.tv = LuaCCTableView:createWithEventHandler(hd, CCSizeMake(self.cellWidth, self.dialogHeight - 180), nil)
    self.tv:setTableViewTouchPriority((-(self.layerNum - 1) * 20 - 5))
    self.tv:setPosition(ccp(0, 120))
    self.bgLayer:addChild(self.tv)
    self.tv:setMaxDisToBottomOrTop(80)
    
end

--这里是tableView的详细逻辑 handler:方法索引  fn:方法名 idx:cell索引 cel:cell
function aiTroopsSelectDialog:eventHandler(handler, fn, idx, cel)
    if fn == "numberOfCellsInTableView" then
        return self.cellNum
    elseif fn == "tableCellSizeForIndex" then
        return CCSizeMake(self.cellWidth, self.cellHeight)
    elseif fn == "tableCellAtIndex" then
        local cell = CCTableViewCell:new()
        cell:autorelease()
        
        local function touch(object, name, tag)
            if self.tv and self.tv:getScrollEnable() == true and self.tv:getIsScrolled() == false then
                if G_checkClickEnable() == false then
                    do return end
                else
                    base.setWaitTime = G_getCurDeviceMillTime()
                end

                PlayEffect(audioCfg.mouseClick)
                local touchSp = cell:getChildByTag(tag)
                if touchSp==nil or self.myTouchSp==touchSp then
                    do return end
                end
                if self.myTouchSp then
                    local preTouchSp = tolua.cast(self.myTouchSp:getChildByTag(1103),"CCSprite")
                    if preTouchSp then
                        preTouchSp:setVisible(false)
                    end
                end
                self.myTouchSp = touchSp
                self.six=tonumber(tag)%1000
                
                local selectBorderSp = tolua.cast(touchSp:getChildByTag(1103),"CCSprite")
                if selectBorderSp then
                    selectBorderSp:setVisible(true)
                end
            end
        end

        local function showInfoHandler(idx)
            if self.tv and self.tv:getScrollEnable() == true and self.tv:getIsScrolled() == false then
                if G_checkClickEnable() == false then
                    do return end
                else
                    base.setWaitTime = G_getCurDeviceMillTime()
                end
                PlayEffect(audioCfg.mouseClick)

                require "luascript/script/game/module/aiTroops/view/aiTroopsInfoDialog2"
                local sd=aiTroopsInfoDialog2:new()
                sd:init(self.layerNum+1, nil, self.selectTb[idx])
            end
        end
        
        for k=1,self.oneRowNum do
            local ixs=idx*self.oneRowNum+k
            local aiVo=self.selectTb[ixs]
            if aiVo then
                local sx=G_getCenterSx(self.cellWidth,191,3,15)+(k-1)*(191+15)
                local bkgSp=G_addScale9Sp(cell, ccp(sx , 0), "ai_bkg_1.png", CCRect(70, 100, 1, 1), CCSizeMake(210, 245), {anchorCcp=ccp(0.5,0), opacity=0, tag="1000"..ixs, callFun=touch, layerNum=self.layerNum, touchNum=3} )
                self.shipIconTb[aiVo.aid] = bkgSp

                local itemBkg=G_addScale9Sp(bkgSp, ccp(5, 5), "ai_bkg_1.png", CCRect(70, 100, 1, 1), CCSizeMake(200, 235), {anchorCcp=ccp(0,0), opacity=0} )

                local selectBorderSp=G_addScale9Sp(bkgSp, ccp(0, 0), "ai_select.png", CCRect(30, 30, 1, 1), CCSizeMake(210, 245), {anchorCcp=ccp(0,0), tag=1103, childNum=10} )
                selectBorderSp:setVisible(false)

                G_addSp(itemBkg, ccp(0 , 0), "ai_bkg_"..aiVo.aiCfg.quality..".png", {anchorCcp=ccp(0,0), scaleX=200/191, scaleY=235/227} )
                local bkgW=G_getW(itemBkg)
                local bkgH=G_getH(itemBkg)

                G_addSp(itemBkg, ccp(bkgW*0.5, bkgH*0.55), aiVo.infoIcon, {scale=0.35, anchorCcp=ccp(0.5,0.5)})

                G_addBtn(itemBkg, self.layerNum, ccp(bkgW-5, bkgH-8), "", "new_info_btn.png","new_info_btn_down.png", showInfoHandler, {tag=ixs, scale=0.68, anchorCcp=ccp(1,1), touchNum=4})

                local isShow = false
                for k,v in pairs(self.tjTb) do
                    for k2,v2 in pairs(v[3]) do
                        local mid_aiVo=v2
                        if aiVo.aid==mid_aiVo.aid then
                            isShow=true
                        end
                    end
                end
                local tjBkg=G_addSp(itemBkg, ccp(5, bkgH-10), "troops_ai_zan.png" , {opacity=isShow and 255 or 0, anchorCcp=ccp(0,0.5)})
                -- G_addLb(tjBkg, ccp(5, G_getH(tjBkg)*0.5+2), isShow and getlocal("aiTroops_lb61") or "", G_getLS(18,14), {fColor=ccc3(163,95,15), anchorCcp=ccp(0,0.5), childNum=3})
                
                local fColor=G_ColorAiTb[aiVo.aiCfg.quality]
                G_addWrapLb(itemBkg, ccp(bkgW*0.5, bkgH-50), aiVo.name, G_getLS(22,18), bkgW-30, {anchorCcp=ccp(0.5,0.5), lbType="center"})
                G_addSp(itemBkg, ccp(25, 45), "ai_redBkg.png" , {anchorCcp=ccp(0.5,0.5)})
                G_addLb(itemBkg, ccp(25, 45), aiVo.qhLv, 18, {anchorCcp=ccp(0.5,0.5), childNum=3})
                G_addSp(itemBkg, ccp(60, 45),  aiVo.defSkillCfg.icon, {scale=0.6, anchorCcp=ccp(0.5,0.5)})
                G_addLb(itemBkg, ccp(bkgW-10, 45), G_LV()..aiVo.lv, 22, {anchorCcp=ccp(1,0.5)})
                G_addLb(itemBkg, ccp(bkgW*0.5, 5), getlocal("alliance_boss_degree", {aiVo:getQD()}), G_getLS(20,16), {anchorCcp=ccp(0.5,0)})
            end
        end
        return cell
    elseif fn == "ccTouchBegan" then
        return true
    elseif fn == "ccTouchMoved" then
    elseif fn == "ccTouchEnded" then
    end
end

function aiTroopsSelectDialog:dispose()

    self.dialogWidth = nil
    self.dialogHeight = nil
    
    self.myTouchSp = nil 

    self.cellNum = nil
    self.oneRowNum = nil
    self.shipIconTb = nil
    self.six=nil
    self.selectTb=nil
end
