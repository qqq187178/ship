-- --营救行动 部队信息 (船、buff、将领)（已用）
acYjxdShowPassNpcDialog = commonDialog:new()

function acYjxdShowPassNpcDialog:new()
    local nc={}
    setmetatable(nc, self)
    self.__index=self

    self.bgLayer = nil
    self.layerNum = nil 
    return nc
end 

function acYjxdShowPassNpcDialog:initTableView()
    self:initTitle()
end

function acYjxdShowPassNpcDialog:initTitle()
    if self.panelLineBg then
        self.panelLineBg:setVisible(false)
    end

    local vo = acYjxdVoApi:getAcVo()
    local cfg = vo.acCfg

    self.bkg = G_addSp_noPlist(self.bgLayer, "public/acYjxd/ac_yjxd_other_bg.jpg", ccp(G_VisibleSizeWidth*0.5,G_VisibleSizeHeight - 80), {anchorCcp=ccp(0.5,1), childNum=2})
    local bkgW=self.bkg:getContentSize().width
    local bkgH=self.bkg:getContentSize().height 


    local contentBg = LuaCCScale9Sprite:createWithSpriteFrameName("ac_yjxd_heroinfo_bg.png", CCRect(304, 61, 2, 10),function()end)    
    contentBg:setPosition(ccp(G_VisibleSizeWidth/2, G_VisibleSizeHeight/ 2 + 150))
    contentBg:setContentSize(CCSize(610, 420))
    self.bkg:addChild(contentBg)

    self.contentBg1 = LuaCCScale9Sprite:createWithSpriteFrameName("ac_yjxd_heroinfo_bg.png", CCRect(304, 61, 2, 10),function()end)    
    self.contentBg1:setPosition(ccp(G_VisibleSizeWidth/2, G_VisibleSizeHeight/ 2 + 150))
    self.contentBg1:setContentSize(CCSize(610, 420))
    self.bkg:addChild(self.contentBg1)
    self.contentBg1:setOpacity(0)

    local npcCfg = cfg.npcList[vo.themeInfo.npc]
    --带兵量文本 
    G_addWrapLb(contentBg, ccp(contentBg:getContentSize().width/2, contentBg:getContentSize().height - 30), getlocal("ac_yjxd_cantakesolider",{npcCfg.soliderNum}), 22, 0, {anchorCcp=ccp(0.5, 0.5), lbType="center",fColor = ccc3(75, 226, 125)})

    self.tableIndex = 1
    self:addTabBtn(contentBg)
     -- 添加6个框 
    for i = 1 , 6 do
        local posx
        local posy
        if i < 4 then
            posy = 280
        else
            posy = 110
        end
        if i == 1 or i == 4 then
            posx = 110
        elseif i == 2 or i == 5 then
            posx =  305
        else
            posx = 500
        end
        local bgsp
        local shipId = npcCfg.troops[i][1]
        if shipId == nil or shipId =="" then
            bgsp = G_addSp(self.contentBg1, ccp(posx, posy), "ac_yjxd_quality_short_0.png", {anchorCcp=ccp(0.5, 0.5)})
        else  
            bgsp = G_addSp(self.contentBg1, ccp(posx, posy), "ac_yjxd_quality_short_"..cfg.npcTroopList[shipId].quality..".png", {anchorCcp=ccp(0.5, 0.5)})
              --去掉头
            local tid = tonumber(RemoveFirstChar(shipId))
            local shipTb = tankCfg[tid]
            --读取配置
            tid = GetTankOrderByTankId(tid)
            local path = "boatImage/pressedPkg/newBoat/boat"..tid.."Image"
            G_ap(path, 1)
            local shipsp = tankVoApi:getFleetPicSp(shipId, nil, 3, nil, nil, true)
            bgsp:addChild(shipsp)
            shipsp:setScale(0.4)
            shipsp:setPosition(ccp(bgsp:getContentSize().width/2, bgsp:getContentSize().height/2 + 10))
            G_addWrapLb(bgsp, ccp(bgsp:getContentSize().width/2, 20), getlocal(shipTb.name), G_getLS(22,18), 200, {anchorCcp=ccp(0.5, 0.5), lbType="center"})
            local function itemInfoCallback()
                require "luascript/script/game/scene/gamedialog/activityAndNote/acYjxdShipinfoDialog"
                local shipKey = tonumber(RemoveFirstChar(shipId))
                acYjxdShipinfoDialog:create(nil, shipKey, self.layerNum + 1,true)
            end
            --信息按钮
           -- G_addBtn(bgsp, self.layerNum, ccp(bgsp:getContentSize().width - 20 ,bgsp:getContentSize().height - 20), "", "new_info_btn.png", "new_info_btn_down.png", itemInfoCallback, {anchorCcp=ccp(0.5,0.5), childNum=2,tag = i, touchNum = 2})
    
        end
        --添加角标以及标数字
        local numbg = G_addSp(bgsp, ccp(20, bgsp:getContentSize().height - 20 ), "ac_yjxd_singlebg.png", {anchorCcp=ccp(0.5, 0.5)})
        G_addWrapLb(numbg, ccp(numbg:getContentSize().width/2, numbg:getContentSize().height/2), getlocal(i), 22, 0, {anchorCcp=ccp(0.5, 0.5), lbType="center"})

     end


     --底部进攻按钮
     G_addSp(self.bkg, ccp(self.bkg:getContentSize().width/2 - 30, self.bkg:getContentSize().height/2 - G_isIPad(200,90)), "acYjxd_item3.png", {anchorCcp=ccp(0.5, 0.5), scale = 0.5})
     G_addWrapLb(self.bkg, ccp(self.bkg:getContentSize().width/2 + 20, self.bkg:getContentSize().height/2 - G_isIPad(200,90)), getlocal("+"..cfg.cTypeScore[acYjxdVoApi:getCileiType()]), G_getLS(24, 18), 600, {anchorCcp=ccp(0.5, 0.5), lbType="center"})
    
    
     local function attackCallback()
        self:close()
        require "luascript/script/game/scene/gamedialog/activityAndNote/acYjxdEiditDialog"
        local td = acYjxdEiditDialog:new()
        local dialog = td:init("panelBg.png", true, CCSizeMake(768, 800), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), nil, nil, nil, getlocal("ac_yjxd_eidter"), true, self.layerNum+1);
        sceneGame:addChild(dialog, self.layerNum + 1)
     end
     G_addBtn(self.bkg, self.layerNum, ccp(self.bkg:getContentSize().width/2, self.bkg:getContentSize().height/2 - G_isIPad(260,150)), getlocal("ac_yjxd_btn_attack"), "ac_yjxd_btn_yn.png", "ac_yjxd_btn_yn.png", attackCallback, {anchorCcp=ccp(0.5,0.5), childNum=2,touchNum = 2})
end

function acYjxdShowPassNpcDialog:addTabBtn(parentNode)
    local vo = acYjxdVoApi:getAcVo()
    local cfg = vo.acCfg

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
                            self.contentBg2:setPosition(ccp(G_VisibleSizeWidth/2, G_VisibleSizeHeight/ 2 + 150))
                            self.contentBg2:setContentSize(CCSize(610, 420))
                            self.contentBg2:setOpacity(0)
                            self.bkg:addChild(self.contentBg2)
                            local npcCfg = cfg.npcList[vo.themeInfo.npc]

                              -- 添加6个框 
                            for i = 1 , 6 do
                                local posx
                                local posy
                                if i < 4 then
                                    posy = 280
                                else
                                    posy = 110
                                end
                                if i == 1 or i == 4 then
                                    posx = 110
                                elseif i == 2 or i == 5 then
                                    posx =  305
                                else
                                    posx = 500
                                end
                                local bgsp
                                local heroId = npcCfg.heros[i]
                                if heroId == nil or heroId =="" or heroId =="0" then
                                    bgsp = G_addSp(self.contentBg2, ccp(posx, posy), "ac_yjxd_quality_short_0.png", {anchorCcp=ccp(0.5, 0.5)})
                                else 
                                    bgsp = G_addSp(self.contentBg2, ccp(posx, posy), "ac_yjxd_quality_short_"..cfg.heroList[heroId].quality..".png", {anchorCcp=ccp(0.5, 0.5)}) 
                                    local iconSp = heroVoApi:getHeroIcon(heroId) 
                                    bgsp:addChild(iconSp)
                                    iconSp:setScale(0.6)
                                    iconSp:setPosition(bgsp:getContentSize().width/2, bgsp:getContentSize().height/2 + 10)
                                    local heroname = G_addWrapLb(bgsp, ccp(bgsp:getContentSize().width/2, 20), getlocal(heroVoApi:getHeroName(heroId)), G_getLS(22,18), 170, {anchorCcp=ccp(0.5, 0.5), lbType="center"})
                                    local function itemInfoCallback()
                                        local heroVo = acYjxdVoApi:getHeroVoForBest(heroId)
                                        acYjxdVoApi:showHeroInfoDialog("PanelPopup.png",CCSizeMake(600,800),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,true,true,self.layerNum+1,heroVo)
                                    end
                                    --信息按钮
                                    G_addBtn(bgsp, self.layerNum, ccp(bgsp:getContentSize().width - 20 ,bgsp:getContentSize().height - 20), "", "new_info_btn.png", "new_info_btn_down.png", itemInfoCallback, {anchorCcp=ccp(0.5,0.5), childNum=2,tag = i, touchNum = 2})
     
                                  
                                end
                                --添加角标以及标数字
                                local numbg = G_addSp(bgsp, ccp(20, bgsp:getContentSize().height - 20 ), "ac_yjxd_singlebg.png", {anchorCcp=ccp(0.5, 0.5)})
                                G_addWrapLb(numbg, ccp(numbg:getContentSize().width/2, numbg:getContentSize().height/2), getlocal(i), 22, 0, {anchorCcp=ccp(0.5, 0.5), lbType="center"})                       
                            end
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
                            self.contentBg3:setPosition(ccp(G_VisibleSizeWidth/2, G_VisibleSizeHeight/ 2 + 150))
                            self.contentBg3:setContentSize(CCSize(610, 420))
                            self.bkg:addChild(self.contentBg3)
                            self.contentBg3:setOpacity(0)

                            local function tvCallBack(...)
                                return self:eventHandler(...)
                            end
                            local hd = LuaEventHandler:createHandler(tvCallBack)
                            self.tv3 = LuaCCTableView:createWithEventHandler(hd,CCSizeMake(600, 340),nil)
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
        local btnlb = G_addWrapLb(tabBtnItem, ccp(tabBtnItem:getContentSize().width - 5, 20), getlocal(btnstr), G_getLS(20, 18), tabBtnItem:getContentSize().width / 2, {anchorCcp=ccp(1, 0.5), lbType="right"})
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


function acYjxdShowPassNpcDialog:eventHandler(handler,fn,idx,cel)
    local vo = acYjxdVoApi:getAcVo()
    local cfg = vo.acCfg
    local npcCfg = cfg.npcList[vo.themeInfo.npc]
    if fn=="numberOfCellsInTableView" then
        return math.ceil(SizeOfTable(npcCfg.buffs)/3)
    elseif fn=="tableCellSizeForIndex" then
        return  CCSizeMake(600,170)
    elseif fn=="tableCellAtIndex" then

        local cell=CCTableViewCell:new()

        cell:autorelease()
        local qualitysp = "ac_yjxd_quality_short_0.png"
        for i = 1 , 3 do
            if i == 1 or i == 4 then
                posx = 110
            elseif i == 2 or i == 5 then
                posx =  305
            else
                posx = 500
            end
            if idx *3  +i > SizeOfTable(npcCfg.buffs) then
                break
            end
            local quality = cfg.buffList[npcCfg.buffs[idx * 3 + i ]].quality
            local qualitysp = "ac_yjxd_quality_short_"..quality..".png"
            local bgsp = G_addSp(cell, ccp(posx, 85), qualitysp, {anchorCcp=ccp(0.5, 0.5)})

            local iconSpstr = "buff"..cfg.buffList[npcCfg.buffs[idx * 3 + i ]].showType..".png" 
            local iconSp = G_addSp(bgsp, ccp(bgsp:getContentSize().width/2, bgsp:getContentSize().height/2 + 10), iconSpstr, {anchorCcp=ccp(0.5, 0.5)})
            local namestr = "ac_yjxd_buff_name_"..cfg.buffList[npcCfg.buffs[idx * 3 + i ]].showType
            local desstr = "ac_yjxd_buff_des_"..cfg.buffList[npcCfg.buffs[idx * 3 + i ]].showType
            local buffName = G_addWrapLb(bgsp, ccp(bgsp:getContentSize().width/2, 20), getlocal(namestr), G_getLS(20,16), 170, {anchorCcp=ccp(0.5, 0.5), lbType="center"})
            local desVaue = cfg.buffList[npcCfg.buffs[idx * 3 + i ]].desValue
            local desValue2 = cfg.buffList[npcCfg.buffs[idx * 3 + i ]].desValue2
            local buffDes = G_addWrapLb(bgsp, ccp(bgsp:getContentSize().width/2, bgsp:getContentSize().height - 20), getlocal(desstr,{desVaue,desValue2}), G_getLS(18,14), 170, {anchorCcp=ccp(0.5, 0.5), lbType="center"})   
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

function acYjxdShowPassNpcDialog:updateUI()
    local vo = acYjxdVoApi:getAcVo()
    local cfg = vo.acCfg
end

function acYjxdShowPassNpcDialog:dispose()
    for k,v in pairs(self.allTabs) do
        self.allTabs[k]=nil
    end
    self.allTabs=nil
    self.tableIndex =  nil
    self.bkg = nil
    self.contentBg1 = nil 
    self.contentBg2 = nil
    self.btnicon1 = nil 
    self.btnicon2 = nil 
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer=nil
    end
    self = nil
    
end