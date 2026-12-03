-- --营救行动 己方部队信息 (船、buff、将领)（已用）
acYjxdShowTroopDialog = commonDialog:new()

function acYjxdShowTroopDialog:new()
    local nc={}
    setmetatable(nc, self)
    self.__index=self

    self.bgLayer = nil
    self.layerNum = nil 
    return nc
end 

function acYjxdShowTroopDialog:initTableView()
    self:initTitle()
end

function acYjxdShowTroopDialog:initTitle()
    if self.panelLineBg then
        self.panelLineBg:setVisible(false)
    end

    local vo = acYjxdVoApi:getAcVo()
    local cfg = vo.acCfg

    self.bkg = G_addSp_noPlist(self.bgLayer, "public/acYjxd/ac_yjxd_other_bg.jpg", ccp(G_VisibleSizeWidth*0.5,G_VisibleSizeHeight - 80), {anchorCcp=ccp(0.5,1), childNum=2})
    local bkgW=self.bkg:getContentSize().width
    local bkgH=self.bkg:getContentSize().height 


    local contentBg = LuaCCScale9Sprite:createWithSpriteFrameName("ac_yjxd_heroinfo_bg.png", CCRect(304, 61, 2, 10),function()end)    
    contentBg:setPosition(ccp(G_VisibleSizeWidth/2, G_VisibleSizeHeight/ 2  + 50))
    contentBg:setContentSize(CCSize(610, 620))
    self.bkg:addChild(contentBg)

    self.contentBg1 = LuaCCScale9Sprite:createWithSpriteFrameName("ac_yjxd_heroinfo_bg.png", CCRect(304, 61, 2, 10),function()end)    
    self.contentBg1:setPosition(ccp(G_VisibleSizeWidth/2, G_VisibleSizeHeight/ 2 + 50))
    self.contentBg1:setContentSize(CCSize(610, 620))
    self.bkg:addChild(self.contentBg1)
    self.contentBg1:setOpacity(0)
    

    self.tableIndex = 1
    self:addTabBtn(contentBg)


    local function tvCallBack(...)
        return self:eventHandler(...)
    end
    local hd = LuaEventHandler:createHandler(tvCallBack)
    self.tv1 = LuaCCTableView:createWithEventHandler(hd,CCSizeMake(600, 550),nil)
    self.tv1:setTableViewTouchPriority(-(self.layerNum-1)*20-3)
    self.tv1:setPosition(ccp(0,20))
    self.contentBg1:addChild(self.tv1,2)
       --带兵量文本 
    G_addWrapLb(self.contentBg1, ccp(self.contentBg1:getContentSize().width/2, self.contentBg1:getContentSize().height - 30), getlocal("ac_yjxd_cantakesolider",{vo.themeInfo.troopnums}), 22, 0, {anchorCcp=ccp(0.5, 0.5), lbType="center",fColor = ccc3(75, 226, 125)})

end

function acYjxdShowTroopDialog:addTabBtn(parentNode)
    for i = 1, 3 do
        local tabBtn = CCMenu:create()
        local tabBtnItem
        tabBtnItem = CCMenuItemImage:create("ac_yjxd_look_tab_gra.png", "ac_yjxd_look_tab_gra.png","ac_yjxd_look_tab_nor.png")
        tabBtnItem:setPosition(0,0)
        tabBtn:addChild(tabBtnItem)
        tabBtnItem:setTag(i)
        tabBtnItem:setAnchorPoint(CCPointMake(0,0))
        local function tabClick()
             self.tableIndex = i
            for k,v in pairs(self.allTabs) do
                if v:getTag() == self.tableIndex then
                   v:setEnabled(false)
                    if  k == 1 then
                        self.contentBg1:setVisible(true)
                        self.btnicon1:setDisplayFrame(CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(("ac_yjxd_tabicon_shipl.png")))
                        self.btnicon2:setDisplayFrame(CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(("ac_yjxd_tabicon_herog.png")))
                        self.btnicon3:setDisplayFrame(CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(("ac_yjxd_tabicon_buffg.png")))
                        self.contentBg1:setPositionX(G_VisibleSizeWidth/2)
                        if  self.contentBg2 ~= nil then
                            self.contentBg2:setVisible(false)
                            self.contentBg2:setPositionX(G_VisibleSizeWidth + 9999)
                        end
                        if  self.contentBg3 ~= nil then
                            self.contentBg3:setVisible(false)
                            self.contentBg3:setPositionX(G_VisibleSizeWidth + 9999)
                        end
                    elseif k == 2 then
                        self.contentBg1:setVisible(false)
                        self.btnicon1:setDisplayFrame(CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(("ac_yjxd_tabicon_shipg.png")))
                        self.btnicon2:setDisplayFrame(CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(("ac_yjxd_tabicon_herol.png")))
                        self.btnicon3:setDisplayFrame(CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(("ac_yjxd_tabicon_buffg.png")))
                        self.contentBg1:setPositionX(G_VisibleSizeWidth + 9999)
                        if  self.contentBg3 ~= nil then
                            self.contentBg3:setVisible(false)
                            self.contentBg3:setPositionX(G_VisibleSizeWidth + 9999)
                        end
                        if self.contentBg2 == nil then
                            self.contentBg2 = LuaCCScale9Sprite:createWithSpriteFrameName("ac_yjxd_heroinfo_bg.png", CCRect(304, 61, 2, 10),function()end)    
                            self.contentBg2:setPosition(ccp(G_VisibleSizeWidth/2, G_VisibleSizeHeight/ 2 + 50))
                            self.contentBg2:setContentSize(CCSize(610, 620))
                            self.bkg:addChild(self.contentBg2)
                            self.contentBg2:setOpacity(0)

                            local function tvCallBack(...)
                                return self:eventHandler(...)
                            end
                            local hd = LuaEventHandler:createHandler(tvCallBack)
                            self.tv2 = LuaCCTableView:createWithEventHandler(hd,CCSizeMake(600, 550),nil)
                            self.tv2:setTableViewTouchPriority(-(self.layerNum-1)*20-3)
                            self.tv2:setPosition(ccp(0,20))
                            self.contentBg2:addChild(self.tv2,2)
                        else
                            self.contentBg2:setVisible(true)
                            self.contentBg2:setPositionX(G_VisibleSizeWidth/2)
                        end

                    elseif k ==3 then

                        self.contentBg1:setVisible(false)
                        self.btnicon1:setDisplayFrame(CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(("ac_yjxd_tabicon_shipg.png")))
                        self.btnicon2:setDisplayFrame(CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(("ac_yjxd_tabicon_herog.png")))
                        self.btnicon3:setDisplayFrame(CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(("ac_yjxd_tabicon_buffl.png")))
                        self.contentBg1:setPositionX(G_VisibleSizeWidth + 9999)
                        if  self.contentBg2 ~= nil then
                            self.contentBg2:setVisible(false)
                            self.contentBg2:setPositionX(G_VisibleSizeWidth + 9999)
                        end
                        if self.contentBg3 == nil then
                            self.contentBg3 = LuaCCScale9Sprite:createWithSpriteFrameName("ac_yjxd_heroinfo_bg.png", CCRect(304, 61, 2, 10),function()end)    
                            self.contentBg3:setPosition(ccp(G_VisibleSizeWidth/2, G_VisibleSizeHeight/ 2 + 50))
                            self.contentBg3:setContentSize(CCSize(610, 620))
                            self.bkg:addChild(self.contentBg3)
                            self.contentBg3:setOpacity(0)

                            local function tvCallBack(...)
                                return self:eventHandler(...)
                            end
                            local hd = LuaEventHandler:createHandler(tvCallBack)
                            self.tv3 = LuaCCTableView:createWithEventHandler(hd,CCSizeMake(600, 550),nil)
                            self.tv3:setTableViewTouchPriority(-(self.layerNum-1)*20-3)
                            self.tv3:setPosition(ccp(0,20))
                            self.contentBg3:addChild(self.tv3,2)
                        else
                            self.contentBg3:setVisible(true)
                            self.contentBg3:setPositionX(G_VisibleSizeWidth/2)
                        end
                    end
                else
                   v:setEnabled(true)
                end
           end
        end
        tabBtnItem:registerScriptTapHandler(tabClick)
        local btnstr = "ac_yjxd_npc_tab_"..i
        local btnlb = G_addWrapLb(tabBtnItem, ccp(tabBtnItem:getContentSize().width - 5, 22), getlocal(btnstr), G_getLS(20, 18), tabBtnItem:getContentSize().width / 2, {anchorCcp=ccp(1, 0.5), lbType="right"})
        if i == 1 then
            self.btnicon1 = G_addSp(tabBtnItem, ccp(50, 40), "ac_yjxd_tabicon_shipl.png", {anchorCcp=ccp(0.5, 0.5)})
        elseif  i == 2 then
            self.btnicon2 = G_addSp(tabBtnItem, ccp(50, 40), "ac_yjxd_tabicon_herog.png", {anchorCcp=ccp(0.5, 0.5)})
        else
            self.btnicon3 = G_addSp(tabBtnItem, ccp(50, 40), "ac_yjxd_tabicon_buffg.png", {anchorCcp=ccp(0.5, 0.5)})
        end
        tabBtn:setPosition(5 + (i-1) * 200, parentNode:getContentSize().height)
        tabBtn:setTouchPriority(-(self.layerNum - 1) * 20 - 6)
        tabBtn:setBSwallowsTouches(true)
        if self.tableIndex == i then
            tabBtnItem:setEnabled(false)
        else
            tabBtnItem:setEnabled(true)
        end
        self.allTabs[i] = tabBtnItem
        parentNode:addChild(tabBtn)
    end
end

function acYjxdShowTroopDialog:eventHandler(handler,fn,idx,cel)
    local vo = acYjxdVoApi:getAcVo()
    local cfg = vo.acCfg
    if fn=="numberOfCellsInTableView" then
        if self.tableIndex  == 1 then
            return math.ceil(SizeOfTable(vo.ships)/3)
        elseif self.tableIndex  == 2 then
            return math.ceil(SizeOfTable(vo.hero)/3)
        elseif self.tableIndex  == 3 then
            return math.ceil(SizeOfTable(vo.buff)/3)
        end
    elseif fn=="tableCellSizeForIndex" then
        return  CCSizeMake(600,170)
    elseif fn=="tableCellAtIndex" then

        local cell=CCTableViewCell:new()

        cell:autorelease()
        local qualitysp = "ac_yjxd_quality_short_"..self.tableIndex..".png"
        for i = 1 , 3 do
            if i == 1 or i == 4 then
                posx = 110
            elseif i == 2 or i == 5 then
                posx =  305
            else
                posx = 500
            end
            if self.tableIndex  == 1  and idx *3  +i > SizeOfTable(vo.ships) then
                break
            end
            if self.tableIndex  == 2  and idx *3  +i > SizeOfTable(vo.hero) then
                break
            end
            if self.tableIndex  == 3  and idx *3  +i > SizeOfTable(vo.buff) then
                break
            end
            local quality = 1 
            if self.tableIndex  == 1 then
                quality = cfg.npcTroopList[vo.ships[idx * 3 + i ]].quality
            elseif self.tableIndex  == 2 then
                quality = cfg.heroList[vo.hero[idx * 3 + i ]].quality
            elseif self.tableIndex  == 3 then
                quality = cfg.buffList[vo.buff[idx * 3 + i ]].quality
            end 
            local qualitysp = "ac_yjxd_quality_short_"..quality..".png"
            local bgsp = G_addSp(cell, ccp(posx, 85), qualitysp, {anchorCcp=ccp(0.5, 0.5)})
            if self.tableIndex  == 1 then
                   --去掉头
                local tid = tonumber(RemoveFirstChar(vo.ships[idx * 3 + i ]))
                local shipTb = tankCfg[tid]
                --读取配置
                tid = GetTankOrderByTankId(tid)
                local shipsp
                if vo.boatskin[vo.ships[idx * 3 + i ]] == nil then
                    local path = "boatImage/pressedPkg/newBoat/boat"..tid.."Image"
                    G_ap(path, 1)
                    shipsp = tankVoApi:getFleetPicSp(vo.ships[idx * 3 + i ], nil, 3, nil, nil, true)
                else
                    boatSkinVoApi:loadInfoSkinPlist(vo.ships[idx * 3 + i ])
                    local shipspstr = boatSkinVoApi:getFleetPicWithSkin(3,vo.ships[idx * 3 + i ],vo.boatskin[vo.ships[idx * 3 + i ]])
                    shipsp = CCSprite:createWithSpriteFrameName(shipspstr)
                end
                bgsp:addChild(shipsp)
                shipsp:setScale(0.4)
                shipsp:setPosition(ccp(bgsp:getContentSize().width/2, bgsp:getContentSize().height/2 + 10))
                G_addWrapLb(bgsp, ccp(bgsp:getContentSize().width/2, 20), getlocal(shipTb.name), G_getLS(22,18), 200, {anchorCcp=ccp(0.5, 0.5), lbType="center"})
                --- 添加剩余船量展示
                local proBg1 = G_addSp(bgsp, ccp(30, 50), "ac_yjxd_ship_probg.png", {anchorCcp=ccp(0, 0.5)})        
                local pro1 = G_addSp(bgsp, ccp(30, 50), "ac_yjxd_ship_pror.png", {anchorCcp=ccp(0, 0.5)})
                local scale1 =  vo.shipsNum[vo.ships[idx * 3 + i ]] / vo.themeInfo.troopnums
                pro1:setScaleX(scale1)  
                local numstr =  vo.shipsNum[vo.ships[idx * 3 + i ]].."/"..vo.themeInfo.troopnums
                G_addWrapLb(bgsp, ccp(bgsp:getContentSize().width - 10, 70), numstr, G_getLS(22,18), 200, {anchorCcp=ccp(1, 0.5), lbType="right"})
            elseif self.tableIndex  == 2 then
                local iconSp = heroVoApi:getHeroIcon(cfg.heroList[vo.hero[idx * 3 + i ]].hero) 
                bgsp:addChild(iconSp)
                iconSp:setScale(0.6)
                iconSp:setPosition(bgsp:getContentSize().width/2, bgsp:getContentSize().height/2 + 10)
                local heroname = G_addWrapLb(bgsp, ccp(bgsp:getContentSize().width/2, 20), getlocal(heroVoApi:getHeroName(cfg.heroList[vo.hero[idx * 3 + i ]].hero)), G_getLS(22,18), 170, {anchorCcp=ccp(0.5, 0.5), lbType="center"})
            elseif self.tableIndex  == 3 then
                local iconSpstr = "buff"..cfg.buffList[vo.buff[idx * 3 + i ]].showType..".png" 
                local iconSp = G_addSp(bgsp, ccp(bgsp:getContentSize().width/2, bgsp:getContentSize().height/2 + 10), iconSpstr, {anchorCcp=ccp(0.5, 0.5)})
                local namestr = "ac_yjxd_buff_name_"..cfg.buffList[vo.buff[idx * 3 + i ]].showType
                local desstr = "ac_yjxd_buff_des_"..cfg.buffList[vo.buff[idx * 3 + i ]].showType
                local buffName = G_addWrapLb(bgsp, ccp(bgsp:getContentSize().width/2, 20), getlocal(namestr), G_getLS(20,16), 170, {anchorCcp=ccp(0.5, 0.5), lbType="center"})
                local desVaue = cfg.buffList[vo.buff[idx * 3 + i ]].desValue
                local desVaue2 = cfg.buffList[vo.buff[idx * 3 + i ]].desValue2
                --local buffDes = G_addWrapLb(bgsp, ccp(bgsp:getContentSize().width/2, bgsp:getContentSize().height - 20), getlocal(desstr,{desVaue, desVaue2}), G_getLS(18,14), 170, {anchorCcp=ccp(0.5, 0.5), lbType="center"})
            end
            if self.tableIndex  ~= 4 then
                local function itemInfoCallback()
                    if self.tableIndex  == 1 then
                        if self.tv1 and self.tv1:getScrollEnable() == true and self.tv1:getIsScrolled() == false then
                            require "luascript/script/game/scene/gamedialog/activityAndNote/acYjxdShipinfoDialog"
                            local shipKey = tonumber(RemoveFirstChar(vo.ships[idx * 3 + i]))
                            acYjxdShipinfoDialog:create(nil, shipKey, self.layerNum + 1,true)
                        end
                    elseif self.tableIndex  == 2 then
                        if self.tv2 and self.tv2:getScrollEnable() == true and self.tv2:getIsScrolled() == false then

                            local heroVo = acYjxdVoApi:getHeroVoForBest(cfg.heroList[vo.hero[idx * 3 + i ]].hero)
                            acYjxdVoApi:showHeroInfoDialog("PanelPopup.png",CCSizeMake(600,800),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,true,true,self.layerNum+1,heroVo)
                        end
                    else
                        if self.tv3 and self.tv3:getScrollEnable() == true and self.tv3:getIsScrolled() == false then
                            local sd=smallDialog:new()
                            local desVaue = cfg.buffList[vo.buff[idx * 3 + i ]].desValue
                            local desVaue2 = cfg.buffList[vo.buff[idx * 3 + i ]].desValue2
                            local tabStr={getlocal("ac_yjxd_buff_des_"..cfg.buffList[vo.buff[idx * 3 + i ]].showType,{desVaue, desVaue2})}
                            local dialogLayer=sd:init("TankInforPanel.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,true,true,self.layerNum+1,tabStr,25,nil,nil,nil,true)
                            sceneGame:addChild(dialogLayer,self.layerNum+1)
                            dialogLayer:setPosition(ccp(0,0))
                        end
                    end
                end
                --信息按钮
                G_addBtn(bgsp, self.layerNum, ccp(bgsp:getContentSize().width - 20 ,bgsp:getContentSize().height - 20), "", "new_info_btn.png", "new_info_btn_down.png", itemInfoCallback, {anchorCcp=ccp(0.5,0.5), childNum=2,tag = i, touchNum = 2})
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

function acYjxdShowTroopDialog:updateUI()
    local vo = acYjxdVoApi:getAcVo()
    local cfg = vo.acCfg
end

function acYjxdShowTroopDialog:dispose()
    for k,v in pairs(self.allTabs) do
        self.allTabs[k]=nil
    end
    self.allTabs=nil
    self.tableIndex =  nil
    self.bkg = nil
    self.contentBg1 = nil 
    self.contentBg2 = nil
    self.contentBg3 = nil
    self.btnicon1 = nil
    self.btnicon2 = nil
    self.btnicon3 = nil 
    self.tv1 = nil 
    self.tv2 = nil
    self.tv3 = nil 
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer=nil
    end
    self = nil
    
end