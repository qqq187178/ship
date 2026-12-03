--营救行动商店小弹板 （已用）
acYjxdShopSmallDialog = smallDialog:new()

function acYjxdShopSmallDialog:new()
	local nc={}
	setmetatable(nc,self)
	self.__index=self
	nc.dialogLayer = nil
    self.allShops = {}
	return nc
end

function acYjxdShopSmallDialog:init(layerNum)
    self.layerNum = layerNum
    
    self.dialogLayer = CCLayer:create()
    self.dialogLayer:setBSwallowsTouches(true)
    self:show()

    -- 背景遮罩
    local function touchLuaSpr()
        local function realSwitchSubTab(fn,data)
            local ret,sData = base:checkServerData(data)
            if ret == true and sData.data.yjxd then
                acYjxdVoApi:updateData(sData.data.yjxd) 
                eventDispatcher:dispatchEvent("ac_yjxd_refresh_map")
                self:close() 
            end
        end
        socketHelper:yjxd_shopBuy(realSwitchSubTab,0, "")
    end
    local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png", CCRect(10, 10, 1, 1), function()end);
    touchDialogBg:setTouchPriority(-(layerNum - 1) * 20 - 2)
    local rect = CCSizeMake(640, G_VisibleSizeHeight)
    touchDialogBg:setContentSize(rect)
    touchDialogBg:setOpacity(180)
    touchDialogBg:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:addChild(touchDialogBg, 1);
    sceneGame:addChild(self.dialogLayer, layerNum)
    self.dialogLayer:setPosition(ccp(0, 0))
    self.dialogLayer:setTouchPriority(-(layerNum - 1) * 20 - 1)

    local dialogBg = G_addSp_noPlist(self.dialogLayer, "public/acYjxd/ac_yjxd_shop_bg.jpg", ccp(G_VisibleSizeWidth*0.5,G_VisibleSizeHeight -220), {anchorCcp=ccp(0.5,1), childNum=1})
    G_addSp(dialogBg, ccp(120,dialogBg:getContentSize().height - 90), "ac_yjxd_shop_hero.png", {anchorCcp=ccp(0.5, 0.5)})
    -- info按钮
    --G_addInfoBtn(dialogBg, self.layerNum, ccp(G_getW(dialogBg) - 15, G_getH(dialogBg) - 35), 4, "ac_yjxd_shop_info", {childNum=2, anchorCcp=ccp(1, 0.5), paramTb={}})

    local closeBtnItem = GetButtonItem("newUI_closeBtn.png","newUI_closeBtn.png","newUI_closeBtn.png",touchLuaSpr,nil,nil,nil)
    closeBtnItem:setAnchorPoint(CCPointMake(0,1))    
    local closeBtn = CCMenu:createWithItem(closeBtnItem)
    closeBtn:setTouchPriority(-(layerNum-1)*20-6)
    closeBtn:setPosition(ccp(G_getW(dialogBg) - 55, G_getH(dialogBg) - 15))
    dialogBg:addChild(closeBtn)
    closeBtnItem:setScale(1.3)

    local itemBg = LuaCCScale9Sprite:createWithSpriteFrameName("ac_yjxd_shop_blackbg.png",CCRect(120, 129, 1, 1),function()end)
	itemBg:setTouchPriority(-(layerNum-1)*2)
	local rect=CCSizeMake(480, 520)
	itemBg:setContentSize(rect)
	itemBg:setPosition(ccp(dialogBg:getContentSize().width / 2 ,dialogBg:getContentSize().height /2 - 70))
	dialogBg:addChild(itemBg , 2)
    --两个标题
    --上标题哦
    G_addWrapLb(dialogBg, ccp(dialogBg:getContentSize().width/2, dialogBg:getContentSize().height - 80), getlocal("ac_yjxd_shop_title1"), G_getLS(40, 35), G_VisibleSizeWidth/2 - 50, {anchorCcp=ccp(0, 0), lbType="left"})
    --下标题
    G_addWrapLb(dialogBg, ccp(dialogBg:getContentSize().width/2 + 250, dialogBg:getContentSize().height - 85), getlocal("ac_yjxd_shop_title2"), G_getLS(40, 35), G_VisibleSizeWidth/2 - 50, {anchorCcp=ccp(1, 1), lbType="right"})

    -- 关闭无法再次打开的提示
    G_addWrapLb(dialogBg, ccp(dialogBg:getContentSize().width/2, - 30), getlocal("ac_yjxd_shop_tips"), G_getLS(24, 20), G_VisibleSizeWidth - 200, {anchorCcp=ccp(0.5, 0.5), lbType="center", fColor = ccc3(249, 78, 65)})

    local vo = acYjxdVoApi:getAcVo()
    local cfg = vo.acCfg
    -- 显示下面的商品
    for i= 1, SizeOfTable(vo.themeInfo.showRewards) do
        local posx
        local posy
        if i < 4 then
            posy = 440
        elseif  i > 3 and i < 7  then
            posy = 270
        else
            posy = 100
        end
        if i == 1 or i == 4  or i == 7 then
            posx = 86
        elseif i == 2 or i == 5  or i == 8 then
            posx =  242
        else
            posx = 397
        end
        if type(vo.themeInfo.showRewards[i]) ~= "table" then
            local itemCfg
            local itemstyle
            local firstchar = string.sub(vo.themeInfo.showRewards[i], 1, 1)
            if firstchar == "t" then
                itemCfg = cfg.shipList[vo.themeInfo.showRewards[i]]
                itemstyle = 1
            elseif firstchar == "h" then
                itemCfg = cfg.heroList[vo.themeInfo.showRewards[i]]
                itemstyle = 2
            elseif firstchar == "b" then
                itemCfg = cfg.buffList[vo.themeInfo.showRewards[i]]
                itemstyle = 3
            end
            local bgspstr =  "ac_yjxd_quality_short_"..itemCfg.quality..".png"
            local bgsp = G_addSp(itemBg, ccp(posx, posy), bgspstr, {anchorCcp=ccp(0.5, 0.5), scale = 0.82})

            if itemstyle  == 1 then
                --去掉头
                local tid = tonumber(RemoveFirstChar(itemCfg.ship))
                local shipTb = tankCfg[tid]
                --读取配置
                tid = GetTankOrderByTankId(tid)
                local path = "boatImage/pressedPkg/newBoat/boat"..tid.."Image"
                G_ap(path, 1)
                local shipsp = tankVoApi:getFleetPicSp(itemCfg.ship, nil, 3, nil, nil, true)
                bgsp:addChild(shipsp)
                shipsp:setScale(0.4)
                shipsp:setPosition(ccp(bgsp:getContentSize().width/2, bgsp:getContentSize().height/2 + 10))
                G_addWrapLb(bgsp, ccp(bgsp:getContentSize().width/2, 20), getlocal(shipTb.name), G_getLS(22,18), 200, {anchorCcp=ccp(0.5, 0.5), lbType="center"})
                local function itemInfoCallback()
                    require "luascript/script/game/scene/gamedialog/activityAndNote/acYjxdShipinfoDialog"
                    local shipKey = tonumber(RemoveFirstChar(itemCfg.ship))
                    acYjxdShipinfoDialog:create(nil, shipKey, self.layerNum + 1,true)
                end
                G_addBtn(bgsp, self.layerNum, ccp(bgsp:getContentSize().width - 20 ,bgsp:getContentSize().height - 20), "", "new_info_btn.png", "new_info_btn_down.png", itemInfoCallback, {anchorCcp=ccp(0.5,0.5), childNum=2,tag = i, touchNum = 2})
            elseif itemstyle  == 2 then
                local iconSp = heroVoApi:getHeroIcon(itemCfg.hero) 
                bgsp:addChild(iconSp)
                iconSp:setScale(0.6)
                iconSp:setPosition(bgsp:getContentSize().width/2, bgsp:getContentSize().height/2 + 10)
                local heroname = G_addWrapLb(bgsp, ccp(bgsp:getContentSize().width/2, 20), getlocal(heroVoApi:getHeroName(itemCfg.hero)), G_getLS(22,18), 170, {anchorCcp=ccp(0.5, 0.5), lbType="center"})
                local function itemInfoCallback()
                    local heroVo = acYjxdVoApi:getHeroVoForBest(itemCfg.hero)
                    acYjxdVoApi:showHeroInfoDialog("PanelPopup.png",CCSizeMake(600,800),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,true,true,self.layerNum+1,heroVo)
                end
                G_addBtn(bgsp, self.layerNum, ccp(bgsp:getContentSize().width - 20 ,bgsp:getContentSize().height - 20), "", "new_info_btn.png", "new_info_btn_down.png", itemInfoCallback, {anchorCcp=ccp(0.5,0.5), childNum=2,tag = i, touchNum = 2})

                G_addBtn(bgsp, self.layerNum, ccp(bgsp:getContentSize().width - 20 ,bgsp:getContentSize().height - 20), "", "new_info_btn.png", "new_info_btn_down.png", itemInfoCallback, {anchorCcp=ccp(0.5,0.5), childNum=2,tag = i, touchNum = 2})
            elseif itemstyle  == 3 then
                local iconSpstr = "buff"..itemCfg.showType..".png" 
                local iconSp = G_addSp(bgsp, ccp(bgsp:getContentSize().width/2, bgsp:getContentSize().height/2 + 10), iconSpstr, {anchorCcp=ccp(0.5, 0.5)})
                local namestr = "ac_yjxd_buff_name_"..itemCfg.showType
                local desstr = "ac_yjxd_buff_des_"..itemCfg.showType
                local buffName = G_addWrapLb(bgsp, ccp(bgsp:getContentSize().width/2, 20), getlocal(namestr), G_getLS(20,16), 170, {anchorCcp=ccp(0.5, 0.5), lbType="center"})
                local desVaue = itemCfg.desValue
                local desValue2 = itemCfg.desValue2
               -- local buffDes = G_addWrapLb(bgsp, ccp(bgsp:getContentSize().width/2, bgsp:getContentSize().height - 20), getlocal(desstr,{desVaue, desValue2}), G_getLS(18,14), 170, {anchorCcp=ccp(0.5, 0.5), lbType="center"})
                local function itemInfoCallback()
                    local sd=smallDialog:new()
                    local desVaue = itemCfg.desValue
                    local desVaue2 = itemCfg.desValue2
                    local tabStr={getlocal("ac_yjxd_buff_des_"..itemCfg.showType,{desVaue, desVaue2})}
                    local dialogLayer=sd:init("TankInforPanel.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,true,true,self.layerNum+1,tabStr,25,nil,nil,nil,true)
                    sceneGame:addChild(dialogLayer,self.layerNum+1)
                    dialogLayer:setPosition(ccp(0,0))
                end
                --信息按钮
                G_addBtn(bgsp, self.layerNum, ccp(bgsp:getContentSize().width - 20 ,bgsp:getContentSize().height - 20), "", "new_info_btn.png", "new_info_btn_down.png", itemInfoCallback, {anchorCcp=ccp(0.5,0.5), childNum=2,tag = i, touchNum = 2})
            end
            local function buyCallback(tag)
                local rds = FormatItem(cfg.itemList.yjxd_p5.shopPropNums, true ,true)
                if  vo.yjxd_p2 ~= nil and vo.yjxd_p2 < itemCfg.shopPropNums[2] then
                    smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("ac_yjxd_buy_notEnough"),28)
                else
                    local function sureCallBack()
                        local function realSwitchSubTab(fn,data)
                            local ret,sData = base:checkServerData(data)
                            if ret == true and sData.data.yjxd then
                                acYjxdVoApi:updateData(sData.data.yjxd) 
                                smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("ac_yjxd_buy_successed"),28)
                                --FormatItem2(sData.data.yjxd.reward, true ,true)
                                eventDispatcher:dispatchEvent("ac_yjxd_refresh_map")
                                self.allShops[tag]:setEnabled(false)
                            end
                        end
                        socketHelper:yjxd_shopBuy(realSwitchSubTab,tag, "")
                    end
                    smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),sureCallBack,getlocal("dialog_title_prompt"),getlocal("ac_yjxd_sure_tobuy",{itemCfg.shopPropNums[2]}),nil,self.layerNum+1)

                end
            end
            local buybtn = G_addBtn(bgsp, self.layerNum, ccp(bgsp:getContentSize().width / 2, -20), "", "ac_yjxd_shop_numBg.png", "ac_yjxd_shop_numBg.png", buyCallback, {anchorCcp=ccp(0.5,0.5), childNum=2, tag=i,touchNum = 2, scale = 1/ 0.82})
            self.allShops[i] = buybtn
            G_addSp(buybtn, ccp(50, buybtn:getContentSize().height/2), "acYjxd_item2.png", {anchorCcp=ccp(0.5, 0.5), scale = 0.3})
            local pricrstr = "x"..itemCfg.shopPropNums[2]
            G_addWrapLb(buybtn, ccp(70, buybtn:getContentSize().height/2), pricrstr, 16, 0, {anchorCcp=ccp(0, 0.5), lbType="left"})
            -- if  vo.yjxd_p2 ~= nil and vo.yjxd_p2 < itemCfg.shopPropNums[2] then
            --     buybtn:setEnabled(false)
            -- end

        else
            local bgspstr =  "ac_yjxd_quality_short_"..cfg.propList[vo.themeInfo.showRewards[i][1]].quality..".png"
            local bgsp = G_addSp(itemBg, ccp(posx, posy), bgspstr, {anchorCcp=ccp(0.5, 0.5), scale = 0.82})
            if vo.themeInfo.showRewards[i][1] == "yjxd_p4" then
                local rd = FormatItem( {yjxd={{p4=1,index=1}}}, true ,true)[1]
                local sp1 = G_addItem(bgsp, self.layerNum, ccp(bgsp:getContentSize().width/2, bgsp:getContentSize().height/2 + 10), 100, rd,{anchorCcp=ccp(0.5, 0.5), isNoBg = true})
                local numLb=GetTTFLabel("x"..FormatNumber(vo.themeInfo.showRewards[i][2]),22)
                numLb:setAnchorPoint(ccp(1,0))
                numLb:setPosition(sp1:getContentSize().width-5,5)
                sp1:addChild(numLb)
                local buffName = G_addWrapLb(bgsp, ccp(bgsp:getContentSize().width/2, 20), getlocal("ac_yjxd_p4_name"), G_getLS(20,16), 170, {anchorCcp=ccp(0.5, 0.5), lbType="center"})
                local function buyCallback(tag)
                    local rds = FormatItem(cfg.itemList.yjxd_p4.shopPropNums, true ,true)
                    if  vo.yjxd_p2 ~= nil and vo.yjxd_p2 < rds[1].num then
                        smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("ac_yjxd_buy_notEnough"),28)
                    else
                        local function sureCallBack()
                            local function realSwitchSubTab(fn,data)
                                local ret,sData = base:checkServerData(data)
                                if ret == true and sData.data.yjxd then
                                    acYjxdVoApi:updateData(sData.data.yjxd)
                                    smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("ac_yjxd_buy_successed"),28)
                                    eventDispatcher:dispatchEvent("ac_yjxd_refresh_map")
                                    --FormatItem2(sData.data.yjxd.reward, true ,true)
                                    self.allShops[tag]:setEnabled(false)
                                end
                            end
                            socketHelper:yjxd_shopBuy(realSwitchSubTab,tag, "")
                        end
                        smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),sureCallBack,getlocal("dialog_title_prompt"),getlocal("ac_yjxd_sure_tobuy",{rds[1].num}),nil,self.layerNum+1)

                    end
                end
                local buybtn = G_addBtn(bgsp, self.layerNum, ccp(bgsp:getContentSize().width / 2, -20), "", "ac_yjxd_shop_numBg.png", "ac_yjxd_shop_numBg.png", buyCallback, {anchorCcp=ccp(0.5,0.5), childNum=2, tag=i,touchNum = 2, scale = 1/ 0.82})
                self.allShops[i] = buybtn
                G_addSp(buybtn, ccp(50, buybtn:getContentSize().height/2), "acYjxd_item2.png", {anchorCcp=ccp(0.5, 0.5), scale = 0.3})
                local rd = FormatItem(cfg.itemList.yjxd_p4.shopPropNums, true ,true)
                local pricrstr = "x"..rd[1].num
                G_addWrapLb(buybtn, ccp(70, buybtn:getContentSize().height/2), pricrstr, 16, 0, {anchorCcp=ccp(0, 0.5), lbType="left"})
                -- if  vo.yjxd_p2 ~= nil and vo.yjxd_p2 < rd[1].num then
                --     buybtn:setEnabled(false)
                -- end

            elseif vo.themeInfo.showRewards[i][1] == "yjxd_p5" then
                local rd = FormatItem( {yjxd={{p5=1,index=1}}}, true ,true)[1]
                local sp1 = G_addItem(bgsp, self.layerNum, ccp(bgsp:getContentSize().width/2, bgsp:getContentSize().height/2 + 10), 50, rd,{anchorCcp=ccp(0.5, 0.5),isNoBg= true})
                local numLb=GetTTFLabel("x"..FormatNumber(vo.themeInfo.showRewards[i][2]),16)
                numLb:setAnchorPoint(ccp(1,0))
                numLb:setPosition(sp1:getContentSize().width + 20, - 10)
                sp1:addChild(numLb)
                local buffName = G_addWrapLb(bgsp, ccp(bgsp:getContentSize().width/2, 20), getlocal("ac_yjxd_p5_name"), G_getLS(20,16), 170, {anchorCcp=ccp(0.5, 0.5), lbType="center"})
                local function selectShip(shipId)
                    local rds = FormatItem(cfg.itemList.yjxd_p5.shopPropNums, true ,true)
                    if  vo.yjxd_p2 ~= nil and vo.yjxd_p2 < rds[1].num then
                        smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("ac_yjxd_buy_notEnough"),28)
                    else
                        local function realSwitchSubTab(fn,data)
                            local ret,sData = base:checkServerData(data)
                            if ret == true and sData.data.yjxd then
                                acYjxdVoApi:updateData(sData.data.yjxd) 
                                smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("ac_yjxd_buy_successed"),28)
                                --FormatItem2(sData.data.yjxd.reward, true ,true)
                                eventDispatcher:dispatchEvent("ac_yjxd_refresh_map")
                                self.allShops[self.tag]:setEnabled(false)
                            end
                        end
                        socketHelper:yjxd_shopBuy(realSwitchSubTab,self.tag , shipId)
                    end
                end
                local function buyCallback(tag)
                    require "luascript/script/game/scene/gamedialog/activityAndNote/acYjxdShopSelShipSmallDialog"
                    local sDialog = acYjxdShopSelShipSmallDialog:new()
                    sDialog:init(self.layerNum + 1, selectShip, tag)
                    self.tag = tag
                end
                local buybtn = G_addBtn(bgsp, self.layerNum, ccp(bgsp:getContentSize().width / 2, -20), "", "ac_yjxd_shop_numBg.png", "ac_yjxd_shop_numBg.png", buyCallback, {anchorCcp=ccp(0.5,0.5), childNum=2, tag=i,touchNum = 2, scale = 1/ 0.82})
                self.allShops[i] = buybtn
                G_addSp(buybtn, ccp(50, buybtn:getContentSize().height/2), "acYjxd_item2.png", {anchorCcp=ccp(0.5, 0.5), scale = 0.3})
                local rd = FormatItem(cfg.itemList.yjxd_p5.shopPropNums, true ,true)
                local pricrstr = "x"..rd[1].num
                G_addWrapLb(buybtn, ccp(70, buybtn:getContentSize().height/2), pricrstr, 16, 0, {anchorCcp=ccp(0, 0.5), lbType="left"})
                -- if  vo.yjxd_p2 ~= nil and vo.yjxd_p2 < rd[1].num then
                --     buybtn:setEnabled(false)
                -- end

            end

        end
    end
end

function acYjxdShopSmallDialog:dispose()
    self.rewardIndex = nil
    for k,v in pairs(self.allShops) do
        self.allShops[k] = nil
    end
    self.allShops = nil
    self.tag  = nil
    if self.dialogLayer ~= nil  and tolua.cast(self.dialogLayer,"CCLayer") then
		self.dialogLayer:removeFromParentAndCleanup(true)
		self.dialogLayer=nil
	end
	self = nil
end