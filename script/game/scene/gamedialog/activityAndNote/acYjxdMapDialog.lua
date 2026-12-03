--营救行动 格子界面
acYjxdMapDialog = commonDialog:new()

function acYjxdMapDialog:new()
    local nc={}
    setmetatable(nc, self)
    self.__index=self

    self.bgLayer = nil
    self.layerNum = nil 
    self.refreshMap = nil
    self.loseAndwinBack  =nil
    return nc
end 

function acYjxdMapDialog:initTableView()
    self:initTitle()

    local vo = acYjxdVoApi:getAcVo()
    local cfg = vo.acCfg
     -- 添加一个事件监听器
    local  function refreshMap(event, data)
        if self:checkCanRefresh() == false then
            do return end
        end
        if self.tv then
            self.gridNum = 1
            local recordPoint=self.tv:getRecordPoint()
            self.tv:reloadData()
            if acYjxdVoApi:getCileiType() == 4 then
                self.tv:recoverToRecordPoint(ccp(0,0))
            else
                self.tv:recoverToRecordPoint(recordPoint) 
            end

            if tolua.cast(self.lb1,"CCLabelTTF") then
                self.lb1:setString(vo.yjxd_p2)
            end
    
            if tolua.cast(self.lb2,"CCLabelTTF") then
                self.lb2:setString(vo.yjxd_p3)
            end
    
            if tolua.cast(self.lb3,"CCLabelTTF") then
                self.lb3:setString(vo.yjxd_p4)
            end
            self.titleLabel:setString(getlocal("ac_yjxd_map",{cfg.levelList[vo.themeInfo.aid].fid}))
        end
    end
    self.refreshMap = refreshMap
    eventDispatcher:addEventListener("ac_yjxd_refresh_map", refreshMap)


    local function loseAndwinBack(event, data)
        self:close()
    end
    self.loseAndwinBack = loseAndwinBack
    eventDispatcher:addEventListener("ac_yjxd_refresh_loseAndwinBack", loseAndwinBack)
end

function acYjxdMapDialog:initTitle()
    if self.panelLineBg then
        self.panelLineBg:setVisible(false)
    end
    self.gridNum = 1 

    local vo = acYjxdVoApi:getAcVo()
    local cfg = vo.acCfg

    local topBg = G_addSp(self.bgLayer, ccp(G_VisibleSizeWidth / 2, G_VisibleSizeHeight - 108), "ac_yjxd_map_top.png", {anchorCcp=ccp(0.5, 0.5), childNum = 4})


    G_addInfoBtn(topBg, self.layerNum, ccp(G_getW(topBg) - 25, G_getH(topBg)/2), 11, "ac_yjxd_map_info", {childNum=2, anchorCcp=ccp(1, 0.5), paramTb={{},{},{},{},{},{},{},{},{},{cfg.skinValue[1],cfg.skinValue[2]},{}}})

    local rd = FormatItem( {yjxd={{p2=0,index=1}}}, true ,true)[1]
    local sp1 = G_addItem(topBg, self.layerNum, ccp(50, topBg:getContentSize().height /2 - 20), 50, rd, {isNoBg=true, touchNum = 3})
    self.lb1 = G_addLb(topBg, ccp(sp1:getPositionX()+sp1:getContentSize().width*0.65,sp1:getPositionY()), vo.yjxd_p2, 22)

    local rd2 = FormatItem( {yjxd={{p3=0,index=1}}}, true ,true)[1]
    local sp2 = G_addItem(topBg, self.layerNum, ccp(230, topBg:getContentSize().height /2 - 20), 50, rd2, {isNoBg=true, touchNum = 3})
    self.lb2 = G_addLb(topBg, ccp(sp2:getPositionX()+sp2:getContentSize().width*0.65,sp2:getPositionY()), vo.yjxd_p3, 22)

    local rd3 = FormatItem( {yjxd={{p4=0,index=1}}}, true ,true)[1]
    local sp3 = G_addItem(topBg, self.layerNum, ccp(380, topBg:getContentSize().height /2- 20), 50, rd3, {isNoBg=true, touchNum = 3})
    self.lb3 = G_addLb(topBg, ccp(sp3:getPositionX()+sp3:getContentSize().width*0.65,sp3:getPositionY()), vo.yjxd_p4, 22)


    local function tvCallBack(...)
        return self:eventHandler(...)
    end
    local hd = LuaEventHandler:createHandler(tvCallBack)
    self.tv = LuaCCTableView:createWithEventHandler(hd,CCSizeMake(640, G_VisibleSizeHeight - 80),nil)
    self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-3)
    self.tv:setPosition(ccp(0,0))
    self.bgLayer:addChild(self.tv,2)
    self.tv:setMaxDisToBottomOrTop(0)
    local nowLine = cfg.levelList[vo.themeInfo.aid].rows
    local height = 0
    if  nowLine > 4 then
        height = (nowLine - 4 )* 200
        if height > 1044 then
            height = 1044
        end
    end
    self.tv:recoverToRecordPoint(ccp(0,-height))


    -- 添加我的阵营按钮
    local function showTroopsCallback()
        require "luascript/script/game/scene/gamedialog/activityAndNote/acYjxdShowTroopDialog"
        local td = acYjxdShowTroopDialog:new()
        local dialog = td:init("panelBg.png", true, CCSizeMake(768, 800), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), nil, nil, nil, getlocal("ac_yjxd_mytroops"), true, self.layerNum+1);
        sceneGame:addChild(dialog, self.layerNum + 1)
    end
    local mytroopsbtn = G_addBtn(self.bgLayer, self.layerNum, ccp(570, 70), "", "ac_yjxd_my_troops.png", "ac_yjxd_my_troops.png", showTroopsCallback, {anchorCcp=ccp(0.5,0.5), childNum=2,touchNum = 8})
end

function acYjxdMapDialog:eventHandler(handler,fn,idx,cel)
    local vo = acYjxdVoApi:getAcVo()
    local cfg = vo.acCfg
    if fn=="numberOfCellsInTableView" then
       return 1 
    elseif fn=="tableCellSizeForIndex" then
        return  CCSizeMake(640,2600)
    elseif fn=="tableCellAtIndex" then

        local cell=CCTableViewCell:new()

        cell:autorelease()

        local bkg1 = G_addSp_noPlist(cell, "public/acYjxd/ac_yjxd_map_bg.jpg", ccp(G_VisibleSizeWidth*0.5,0), {anchorCcp=ccp(0.5,0), childNum=0})
        local bkg2 = G_addSp_noPlist(cell, "public/acYjxd/ac_yjxd_map_bg.jpg", ccp(G_VisibleSizeWidth*0.5,1300), {anchorCcp=ccp(0.5,0), childNum=0})
        -- 拿到当前主题 层数 关卡配置
        local passCfg = cfg.floorList[vo.themeId][cfg.levelList[vo.themeInfo.aid].fid].aid
        local mapid = cfg.floorList[vo.themeId][cfg.levelList[vo.themeInfo.aid].fid].useMap
        local fid = cfg.levelList[vo.themeInfo.aid].fid
        --开始遍历创建关卡
        for i = 1, SizeOfTable(passCfg) do
            -- 得到格子表
            local cilCfg = cfg.levelList[passCfg[i]].cid
            for j = 1, SizeOfTable(cilCfg) do
                local gridCfg = cfg.cellList[cilCfg[j]]
                local gridspstr = "ac_yjxd_dian_"..gridCfg.cType..".png"

                local function gridCallBack()
                    if cilCfg[j] ~= vo.themeInfo.cid then
                        if vo.themeInfo.step ~= 3 then
                            return
                        end
                        if cfg.levelList[passCfg[i]].prePost ~= nil then
                            local priPostNum = cfg.levelList[passCfg[i]].prePost[j]
                            local precid =  cfg.levelList[passCfg[i]].preCid[j]
                            local isnext = false
                            for k = 1 , SizeOfTable(priPostNum) do
                                if vo.themeInfo.cid == precid[k] then
                                    isnext = true
                                end
                            end
                            if isnext == false then
                                return
                            end
                        end
                    end
                    if cilCfg[j] == vo.themeInfo.cid and vo.themeInfo.step == 3  then
                        return
                    end
                    if self.tv:getScrollEnable() == true and self.tv:getIsScrolled() == false then
                        --1=起点，2=普通关卡，3=精英关卡，4=boss，5=宝箱点，6=商店
                        if gridCfg.cType == 2 or gridCfg.cType == 3 or  gridCfg.cType == 4 then
                            if vo.status == 2 then
                                if vo.yjxd_p4 <= 0 then
                                    smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("ac_yjxd_have_no_fuhuo"),28)
                                else
                                    local function sureCallBack()
                                        local function realSwitchSubTab(fn,data)
                                            local ret,sData = base:checkServerData(data)
                                            if ret == true and sData.data.yjxd then
                                                acYjxdVoApi:updateData(sData.data.yjxd)
                                                self:updateUI()
                                            end
                                        end
                                        socketHelper:yjxd_fuhuo(realSwitchSubTab)
                                    end
                                    if acYjxdVoApi:isAllShipDead() == false then
                                        smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),sureCallBack,getlocal("dialog_title_prompt"),getlocal("ac_yjxd_sure_tofuhuo"),nil,self.layerNum+1)
                                    else
                                        smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("ac_yjxd_alldead_sure_tofuhuo"),28)
                                    end
                                end

                            else
                                local function passCallBack(fn, data)
                                    local ret, sData = base:checkServerData(data)
                                    if ret == true and sData.data.yjxd then
                                        acYjxdVoApi:updateData(sData.data.yjxd)
                                        if sData.data.yjxd then
                                            if vo.themeInfo.step == 2 then
                                                require "luascript/script/game/scene/gamedialog/activityAndNote/acYjxdBuffAndHeroDialog"
                                                local td = acYjxdBuffAndHeroDialog:new()
                                                local dialog = td:init("panelBg.png", true, CCSizeMake(768, 800), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), nil, nil, nil, getlocal("ac_yjxd_select"), true, self.layerNum+1);
                                                sceneGame:addChild(dialog, self.layerNum + 1)
                                            else
                                                require "luascript/script/game/scene/gamedialog/activityAndNote/acYjxdShowPassNpcDialog"
                                                local td = acYjxdShowPassNpcDialog:new()
                                                local namestr = "ac_yjxd_boss_name_"..acYjxdVoApi:getCileiType()
                                                local dialog = td:init("panelBg.png", true, CCSizeMake(768, 800), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), nil, nil, nil, getlocal(namestr), true, self.layerNum+1);
                                                sceneGame:addChild(dialog, self.layerNum + 1)
                                            end
                                        end
                                        self:updateUI()
                                    end
                                end
                                socketHelper:yjxd_stepCell(passCallBack,fid, passCfg[i], cilCfg[j])
                                acYjxdVoApi:setCid(cilCfg[j])
                                acYjxdVoApi:setAid(passCfg[i])
                            end
                            
                        elseif  gridCfg.cType == 5 or gridCfg.cType == 7 then
                            local function passCallBack(fn, data)
                                local ret, sData = base:checkServerData(data)
                                if ret == true and sData.data.yjxd then
                                    acYjxdVoApi:updateData(sData.data.yjxd)
                                    if sData.data.yjxd then
                                        require "luascript/script/game/scene/gamedialog/activityAndNote/acYjxdBuffAndHeroDialog"
                                        local td = acYjxdBuffAndHeroDialog:new()
                                        local dialog = td:init("panelBg.png", true, CCSizeMake(768, 800), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), nil, nil, nil, getlocal("ac_yjxd_select"), true, self.layerNum+1);
                                        sceneGame:addChild(dialog, self.layerNum + 1)
                                    end
                                    self:updateUI()
                                end
                            end
                            socketHelper:yjxd_stepCell(passCallBack,fid, passCfg[i], cilCfg[j])
                            acYjxdVoApi:setCid(cilCfg[j])
                            acYjxdVoApi:setAid(passCfg[i])
                        elseif gridCfg.cType == 6  then
                            local function passCallBack(fn, data)
                                local ret, sData = base:checkServerData(data)
                                if ret == true and sData.data.yjxd then
                                    acYjxdVoApi:updateData(sData.data.yjxd)
                                    if sData.data.yjxd then
                                        require "luascript/script/game/scene/gamedialog/activityAndNote/acYjxdShopSmallDialog"
                                        local sDialog = acYjxdShopSmallDialog:new()
                                        sDialog:init(self.layerNum + 1)
                                    end
                                    self:updateUI()
                                end
                            end
                            socketHelper:yjxd_stepCell(passCallBack, fid,passCfg[i], cilCfg[j])
                            acYjxdVoApi:setCid(cilCfg[j])
                            acYjxdVoApi:setAid(passCfg[i])
                        end
                    end
                end
                local posx = cfg.map[self.gridNum][1]
                local posy = cfg.map[self.gridNum][2]
                if mapid == 2 then
                    posx = cfg.map2[self.gridNum][1]
                    posy = cfg.map2[self.gridNum][2] 
                end
                
                local gridSp = G_addSp(cell, ccp(posx, posy), gridspstr, {anchorCcp=ccp(0.5, 0.5),childNum=2, callFun = gridCallBack})
                gridSp:setTouchPriority(-(self.layerNum-1)*20-2)
                gridSp:setColor(G_ColorGray)
                self.gridNum = self.gridNum + 1
                for i = 1 , SizeOfTable(vo.themeInfo.history) do
                    if vo.themeInfo.history[i].cid == cilCfg[j]  then
                        if cilCfg[j] ~= vo.themeInfo.cid then
                            G_addSp(gridSp, ccp(40, gridSp:getContentSize().height - 40), "ac_yjxd_dian_flag.png", {anchorCcp=ccp(0.5, 0.5)})
                            gridSp:setColor(G_ColorWhite)
                        else
                            G_addSp(gridSp, ccp(gridSp:getContentSize().width - 60, gridSp:getContentSize().height - 30), "ac_yjxd_dian_ship.png", {anchorCcp=ccp(0.5, 0.5)})
                            gridSp:setColor(G_ColorWhite)
                        end
                    end
                end
                --划线
                local selfPostNum = cfg.levelList[passCfg[i]].post[j]
                local cid  = cfg.levelList[passCfg[i]].cid[j]
                if cfg.levelList[passCfg[i]].prePost ~= nil then
                    local priPostNum = cfg.levelList[passCfg[i]].prePost[j]
                    local precid =  cfg.levelList[passCfg[i]].preCid[j]

                    for k = 1 , SizeOfTable(priPostNum) do
                        self:addLine(cell,selfPostNum, priPostNum[k], cid, precid[k])
                        if precid[k] == vo.themeInfo.cid and vo.themeInfo.step == 3 then
                            gridSp:setColor(G_ColorWhite)
                        end
                    end
                end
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

function acYjxdMapDialog:addLine(parent,num1, num2, cid, precid)
    local vo = acYjxdVoApi:getAcVo()
    local cfg = vo.acCfg
    local post1 = cfg.map[num1]
    local post2 = cfg.map[num2]
    local mapid = cfg.floorList[vo.themeId][cfg.levelList[vo.themeInfo.aid].fid].useMap
    if mapid ==2 then
        post1 = cfg.map2[num1]
        post2 = cfg.map2[num2] 
    end
    local posx 
    local posy
    local addlincicon = false
    local lineSp = "ac_yjxd_line_led.png"
    if post1[1] < post2[1] then
        lineSp = "ac_yjxd_line_led.png"
        posy = (post1[2] - post2[2]) / 2  + post2[2]
        posx = post1[1] + (post2[1] - post1[1]) / 2 
        for i = 1 , SizeOfTable(vo.themeInfo.history) do
            if vo.themeInfo.history[i].cid == cid  then
                for i = 1 , SizeOfTable(vo.themeInfo.history) do
                    if vo.themeInfo.history[i].cid == precid  then
                        lineSp = "ac_yjxd_line_lel.png"
                    end
                end
            end
        end

        if precid == vo.themeInfo.cid and vo.themeInfo.step == 3 then
            lineSp = "ac_yjxd_line_lel.png"
            addlincicon = true
        end

    elseif post1[1] > post2[1] then
        lineSp = "ac_yjxd_line_rigd.png"
        posy = (post1[2] - post2[2]) / 2  + post2[2]
        posx = post2[1] + (post1[1] - post2[1]) / 2 
        for i = 1 , SizeOfTable(vo.themeInfo.history) do
            if vo.themeInfo.history[i].cid == cid  then
                for i = 1 , SizeOfTable(vo.themeInfo.history) do
                    if vo.themeInfo.history[i].cid == precid  then
                        lineSp = "ac_yjxd_line_regl.png"
                    end
                end
            end
        end
        if precid == vo.themeInfo.cid and vo.themeInfo.step == 3 then
            lineSp = "ac_yjxd_line_regl.png"
            addlincicon = true
        end
    elseif post1[1] == post2[1] then
        lineSp = "ac_yjxd_line_cend.png"
        posy = (post1[2] - post2[2]) / 2  + post2[2]
        posx = post2[1] + (post1[1] - post2[1]) / 2 
        for i = 1 , SizeOfTable(vo.themeInfo.history) do
            if vo.themeInfo.history[i].cid == cid  then
                for i = 1 , SizeOfTable(vo.themeInfo.history) do
                    if vo.themeInfo.history[i].cid == precid  then
                        lineSp = "ac_yjxd_line_cenl.png"
                    end
                end
            end
        end
        if precid == vo.themeInfo.cid and vo.themeInfo.step == 3 then
            lineSp = "ac_yjxd_line_cenl.png"
            addlincicon = true
        end
    end
    local line = G_addSp(parent, ccp(posx, posy), lineSp, {anchorCcp=ccp(0.5, 0.5)})
    if  addlincicon == true  and vo.themeInfo.step == 3 then
        if post1[1] > post2[1] then
            local arrow = G_addSp(line, ccp(10, 25), "ac_yjxd_dian_arrow.png", {anchorCcp=ccp(0.5, 0.5)})
            arrow:setFlipX(true)
            local move = CCMoveTo:create(0.9, ccp(160,155))
            --local scaleTo = CCScaleTo:create(0.3,0.2,1)
            local function reset()
                arrow:setPosition(ccp(10, 25))
            end
            local callFunc1 = CCCallFunc:create(reset)
            local acArr = CCArray:create()
            acArr:addObject(move)
           -- acArr:addObject(scaleTo)
            local spawn=CCSpawn:create(acArr)
            local seq=CCSequence:createWithTwoActions(spawn,callFunc1)
            arrow:runAction(CCRepeatForever:create(seq))

        elseif post1[1] < post2[1] then
            local arrow = G_addSp(line, ccp(157, 40), "ac_yjxd_dian_arrow.png", {anchorCcp=ccp(0.5, 0.5)})
            local move = CCMoveTo:create(0.9, ccp(45,160))
            --local scaleTo = CCScaleTo:create(0.3,0.2,1)
            local function reset()
                arrow:setPosition(ccp(157, 40))
            end
            local callFunc1 = CCCallFunc:create(reset)
            local acArr = CCArray:create()
            acArr:addObject(move)
            --acArr:addObject(scaleTo)
            local spawn=CCSpawn:create(acArr)
            local seq=CCSequence:createWithTwoActions(spawn,callFunc1)
            arrow:runAction(CCRepeatForever:create(seq))
        elseif post1[1] == post2[1] then
            local arrow = G_addSp(line, ccp(7, 40), "ac_yjxd_dian_arrow_cen.png", {anchorCcp=ccp(0.5, 0.5)})
            local move = CCMoveTo:create(0.9, ccp(7,160))
            --local scaleTo = CCScaleTo:create(0.3,0.2,1)
            local function reset()
                arrow:setPosition(ccp(7, 40))
            end
            local callFunc1 = CCCallFunc:create(reset)
            local acArr = CCArray:create()
            acArr:addObject(move)
            --acArr:addObject(scaleTo)
            local spawn=CCSpawn:create(acArr)
            local seq=CCSequence:createWithTwoActions(spawn,callFunc1)
            arrow:runAction(CCRepeatForever:create(seq))
        end
    end

end

function acYjxdMapDialog:updateUI()
    if G_checkCanRrefreshAfterRequest(self) == false then
        do return end
    end
    local vo = acYjxdVoApi:getAcVo()
    local cfg = vo.acCfg
    if self.tv then
        self.gridNum = 1
        if G_checkCanRrefreshAfterRequest(self) == false then
            do return end
        end
        local recordPoint=self.tv:getRecordPoint()
        self.tv:reloadData()
        self.tv:recoverToRecordPoint(recordPoint)
        if tolua.cast(self.lb1,"CCLabelTTF") then
            self.lb1:setString(vo.yjxd_p2)
        end

        if tolua.cast(self.lb2,"CCLabelTTF") then
            self.lb2:setString(vo.yjxd_p3)
        end

        if tolua.cast(self.lb3,"CCLabelTTF") then
            self.lb3:setString(vo.yjxd_p4)
        end
        self.titleLabel:setString(getlocal("ac_yjxd_map",{cfg.levelList[vo.themeInfo.aid].fid}))
    end
end

function acYjxdMapDialog:dispose()
    eventDispatcher:removeEventListener("ac_yjxd_refresh_map", self.refreshMap)
    eventDispatcher:removeEventListener("ac_yjxd_refresh_loseAndwinBack", self.loseAndwinBack)
    self.gridNum = nil 
    self.refreshMap = nil
    self.loseAndwinBack = nil
    self.tv = nil 
    self.lb1 = nil
    self.lb2 = nil
    self.lb3 = nil
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer=nil
    end
    self = nil
    
end