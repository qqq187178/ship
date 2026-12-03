--[[
	试炼之塔
]]

local crazytankTowerMainDialog = class("crazytankTowerMainDialog", smallDialog:new())

function crazytankTowerMainDialog:dispose()
	crazytankVoApi:removeShowedDialog(self)
	G_rp("public/crazytank/crazytank_mount", 1)
	G_rp("public/crazytank/crazytank_tower", 1)

    eventDispatcher:removeEventListener("overADay",self.listener)
    self.listener = nil

    eventDispatcher:removeEventListener("crazytank.tower.main.refresh", self.refreshListener)
    self.refreshListener = nil

    eventDispatcher:removeEventListener("crazytank.tower.main.close", self.closeListener)
    self.closeListener = nil

	self = nil
end

function crazytankTowerMainDialog:ctor(layerNum)
	crazytankVoApi:addShowedDialog(self)
	G_ap("public/crazytank/crazytank_mount", 1, true)
	G_ap("public/crazytank/crazytank_tower", 1, true)

    self.isTouch=false
    self.isUseAmi=nil
    self.layerNum = layerNum 

    local size = CCSizeMake(574, 730 )
    local titleStr = getlocal("crazytank_tower_title")
    local titleCfg = {titleStr}
    self.bgLayer, self.titleLb = G_CreateCrazytank_SmallDialog1(size, titleCfg, handler(self, self.close) , self.layerNum,{addBlackBg = true})
    self.dialogLayer=CCLayer:create()
    self.bgSize=CCSizeMake(size.width,size.height)

    self:show()

    self.bgLayer:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:addChild(self.bgLayer,2);
    self.dialogLayer:setBSwallowsTouches(true);

    sceneGame:addChild(self.dialogLayer,self.layerNum)

    --提示
    local strTb, formatTb = {}, {}
	for k = 1, 7 do
		local str = getlocal("crazytank_tower_i_" .. k)

        table.insert(strTb, str)
        local format = {}
        table.insert(formatTb, format)
    end

    --提示
    local function showRuleInfo( )
        require "luascript/script/game/scene/gamedialog/tipShowSmallDialog"
        tipShowSmallDialog:showStrInfo(self.layerNum + 1, true, true, nil, 
            getlocal("dialog_title_prompt"),
             strTb, nil, nil, formatTb,nil,nil,{isCrazyTank=true})
    end

    local iPx =  G_getPx(self.titleLb) + G_getW(self.titleLb) + 23
    G_createBotton(self.titleLb:getParent(),ccp( iPx ,  G_getPy(self.titleLb) ),nil,"menuinfoicon.png","menuinfoicon.png","menuinfoicon.png",showRuleInfo, 
        1, -(self.layerNum - 1) * 20 - 10, 2, nil, ccp(0, 0.5))

    --背景
	local bg = G_addSp_noPlist(self.bgLayer, "public/crazytank/crazytank_tower_banner.jpg", 
				ccp( G_getW(self.bgLayer) * 0.5, G_getH(self.bgLayer) - 57), {anchorCcp = ccp(0.5, 1)})
	self.bg = bg

	--排行榜
	local rankLb = G_addLb(self.bg, ccp( G_getW(self.bg) - 5, G_getH(self.bg) - 30), getlocal("crazytank_tower_seerank") , G_getLS(21, 18), {bold = true, anchorCcp = ccp(1, 0.5)})
    G_createBotton(self.bg,ccp( G_getPx(rankLb) - G_getW(rankLb) - 5 , G_getPy(rankLb) - 2 ),nil,"crazytank_tower_see.png","crazytank_tower_see.png","crazytank_tower_see.png", function() end, 
        				1, -(self.layerNum - 1) * 20 - 1, 2, nil, ccp(1, 0.5))
    local function onClickRank( )
    	crazytankVoApi:openTowerRankDialog(self.layerNum + 1)
    end

    --加大下点击区域
    G_addSp3(self.bg, ccp( G_getPx(rankLb), G_getPy(rankLb) ), "crazytank_tower_see.png", { opacity = 0, clickWait = true, callFun = onClickRank, layerNum = self.layerNum, scaleX = 5, anchorCcp = ccp(1, 0.5)})
            


    --商店
    local function onClickShop( )
    	crazytankVoApi:openTowerShopDialog(self.layerNum + 1 )
    end

    local shopBtn = G_createBotton(self.bg,ccp(  60 , 70),nil,"crazytank_tower_shop.png","crazytank_tower_shop.png","crazytank_tower_shop.png",onClickShop, 
        				1, -(self.layerNum - 1) * 20 - 10, 2, nil, ccp(0.5, 0.5))
    G_addLb(shopBtn, ccp( G_getW(shopBtn) * 0.5, 0), getlocal("market") , G_getLS(21, 18), {bold = true, anchorCcp = ccp(0.5, 1)})

    --排行奖励
    local function onClickReward( )
    	crazytankVoApi:openTowerPreviewDialog( self.layerNum + 1 )
    end

    local rewBtn = G_createBotton(self.bg,ccp( G_getW(self.bg) -  60, 70),nil,"crazytank_tower_rank.png","crazytank_tower_rank.png","crazytank_tower_rank.png",onClickReward, 
        				1, -(self.layerNum - 1) * 20 - 10, 2, nil, ccp(0.5, 0.5))
	G_addLb(rewBtn, ccp( G_getW(rewBtn) * 0.5, 0), getlocal("crazytank_rankreward") , G_getLS(21, 18), {bold = true, anchorCcp = ccp(0.5, 1)})


	--一个描述
	local desBg =G_addScale9Sp2(self.bgLayer,  ccp( G_getW(self.bgLayer) * 0.5, G_getPy(self.bg) - G_getH(self.bg) ), "crazytank_newUIBg1.png", CCRect(4, 4, 1, 1),
						CCSizeMake( G_getW(self.bgLayer) - 12 , 160), { opacity = 100, anchorCcp = ccp(0.5, 1)})

	G_addWrapLb2(desBg, ccp( G_getW(desBg) * 0.5, G_getH(desBg) * 0.5 + 30), getlocal("crazytank_tower_des1"), G_getLS(21, 18), G_getW(self.bg), 
							{ bold = true, anchorCcp = ccp(0.5, 0.5), hAlignment = kCCTextAlignmentCenter, vAlignment = kCCVerticalTextAlignmentCenter})
	G_addWrapLb2(desBg, ccp( G_getW(desBg) * 0.5, G_getH(desBg) * 0.5 - 30), getlocal("crazytank_tower_des2"), G_getLS(21, 18), G_getW(self.bg), 
							{ bold = true, anchorCcp = ccp(0.5, 0.5), hAlignment = kCCTextAlignmentCenter, vAlignment = kCCVerticalTextAlignmentCenter})

	local onClickGo = function()
        --是否在开启时间？
        if not crazytankVoApi:isTowerOpen() then
            G_showTipsDialog(getlocal("crazytank_tower_no_open"))
            return
        end
        
		crazytankVoApi:openTowerChallengeDialog(self.layerNum + 1)
	end
	local btnStrInfo = {}
	      btnStrInfo[1] = getlocal("allianceWar_enter")

	      btnStrInfo[3] = ccc3(0, 0, 0)
	--进入
    local goBtn = G_createBotton(self.bgLayer,ccp( G_getW(self.bgLayer) * 0.5, 90),btnStrInfo,"crazytank_mount_get2.png","crazytank_mount_get_down2.png","crazytank_mount_get2.png",onClickGo, 
        				1, -(self.layerNum - 1) * 20 - 10, 2, nil, ccp(0.5, 0))
	self.goBtn = goBtn

	self:refreshThisweek()

    self.closeListener = function (event, data)
        self:close()
    end
    eventDispatcher:addEventListener("crazytank.tower.main.close", self.closeListener) 

    self.refreshListener = function (event, data)
        self:refreshThisweek()
    end
    eventDispatcher:addEventListener("crazytank.tower.main.refresh", self.refreshListener) 	

    self.listener = function()
    	if not crazytankVoApi:isTowerOpen() then --不在开启时间
    		eventDispatcher:dispatchEvent("crazytank.tower.select.close")
    		eventDispatcher:dispatchEvent("crazytank.tower.details.close")
    		eventDispatcher:dispatchEvent("crazytank.tower.change.close")
    		eventDispatcher:dispatchEvent("crazytank.tower.chall.close")
    		
    		G_showTipsDialog(getlocal("crazytank_tower_open_end"))
    	end
   	end
    eventDispatcher:addEventListener("overADay",self.listener)

    if crazyTankGuideMgr.isGuiding and crazyTankGuideMgr.curStep == 281 then
        crazyTankGuideMgr:setGuideStepField(200, goBtn)
        crazyTankGuideMgr:toNextStep()
    end    
end

--刷新这周
function crazytankTowerMainDialog:refreshThisweek()
	if self.thisweekLb then
		self.thisweekLb:removeFromParentAndCleanup(true)
	end
	local currentWeekMax = crazytankVoApi:getTowerPassMax()
	local weekStr = getlocal("crazytank_tower_thisweek", {currentWeekMax})
	--本周
	self.thisweekLb = G_addWrapLb2(self.bg, ccp(40, G_getH(self.bg) - 30), weekStr, G_getLS(21, 18), G_getW(self.bg) - 150, 
							{ bold = true, anchorCcp = ccp(0, 0.5), hAlignment = kCCTextAlignmentLeft, vAlignment = kCCVerticalTextAlignmentCenter})

	if self.surplusLb then
		self.surplusLb:removeFromParentAndCleanup(true)
	end
	--剩余次数
	local surplusNum  = crazytankVoApi:getTowerSurplus()
	local numStr = getlocal("crazytank_tower_residue", { surplusNum })
	self.surplusLb = G_addWrapLb2(self.goBtn, ccp( G_getW(self.goBtn) * 0.5, -30), numStr, G_getLS(21, 18), G_getW(self.bg), 
						{ fColor = ccc3(200, 200, 200), bold = true, anchorCcp = ccp(0.5, 0.5), hAlignment = kCCTextAlignmentCenter, vAlignment = kCCVerticalTextAlignmentCenter})

end

return crazytankTowerMainDialog