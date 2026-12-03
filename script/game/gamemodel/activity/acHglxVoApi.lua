acHglxVoApi={
	
}

function acHglxVoApi:getAcVo()
	return activityVoApi:getActivityVo("hglx")
end

function acHglxVoApi:updateData(data)
	local vo=self:getAcVo()
	vo:updateData(data)
	activityVoApi:updateShowState(vo)
end

function acHglxVoApi:getRank(isJt)
	local vo=self:getAcVo()
	local curRank=0
	for k,v in pairs(vo.rank) do
		if isJt==true then
			if tonumber(v[4])==tonumber(playerVoApi:getPlayerAid()) and tonumber(v[3])==tonumber(base.curZoneID) then
                curRank=k
            end
	    else
	    	if tonumber(v[4])==tonumber(playerVoApi:getUid()) then
                curRank=k
            end
		end
	end
	return curRank
end

function acHglxVoApi:getBossData(bossId)
	local bossSkin="ac_hglx_fight_big_boss.png"
	local bossName="ac_hglx_boss_name10"
	local bossLevel=999
	local bossType=-1
	local cfg=acHglxVoApi:getAcVo().acCfg
	if bossId==cfg.bigBoss then
		bossType=-1
		bossName="ac_hglx_boss_name10"
	elseif bossId==cfg.littleBoss[1] then
		bossType=1
		bossName="ac_hglx_boss_name11"
	elseif bossId==cfg.littleBoss[2] then
		bossType=1
		bossName="ac_hglx_boss_name12"
	elseif bossId==cfg.littleBoss[3] then
		bossType=1
		bossName="ac_hglx_boss_name13"
	elseif bossId==cfg.littleBoss[4] then
		bossType=1
		bossName="ac_hglx_boss_name14"
	end
	return bossSkin,getlocal(bossName),bossLevel,bossType
end

-- 得到当前时间是第几天
function acHglxVoApi:getCurrentDay()
	local acVo = self:getAcVo()
	if acVo ~= nil then
		local day = math.floor((G_getWeeTs(base.serverTime) - G_getWeeTs(acVo.st))/86400) + 1 -- 当前是活动的第几天
		return day
	end
	return 0
end

function acHglxVoApi:getUiVersion()
	-- local acVo = self:getAcVo()
	-- if acVo and acVo.uiVersion then
	-- 	return acVo.uiVersion--2大红色
	-- end
	-- return 1

	return 3
end

function acHglxVoApi:bigBossCanFight()
	local vo=self:getAcVo()
	local cfg=vo.acCfg
	local smallBossTb=cfg.littleBoss
	local mapCfg=cfg.mapList
	local canFight=true
    for k1,v1 in pairs(smallBossTb) do
        if vo.level[v1]>0 then
            canFight=false
        end
    end
    return canFight
end

function acHglxVoApi:sendBossMsg(chapterId)
	local vo=self:getAcVo()
	local cfg=vo.acCfg.mapList[chapterId]
	local bossType=cfg.isboss
	local msg={}
	print("bossType.....", bossType, "self:bigBossCanFight()....", self:bigBossCanFight())
	if bossType==1 then
		if self:bigBossCanFight()==true then
        	msg={key="ac_hglx_lb28",param={}}
        else
        	msg={key="ac_hglx_lb27",param={}}
        end
    elseif bossType==2 then
    	msg={key="ac_hglx_lb29",param={}}
    end
    chatVoApi:sendSystemMessage(msg)
    msg.loopc=3
    chatVoApi:sendUpdateMessage(1041,msg)
end

function acHglxVoApi:goFight(chapterId, callFun)
	local function serverResponse(fn,data)
        G_cancleLoginLoading()
        local ret,sData=base:checkServerData(data)
        if ret==true then
        	acHglxVoApi:updateData(sData.data.hglx)
	        -- CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/achglx/acHglxSkin.plist")
            sData.data.report.w=sData.data.report.r
            sData.data.report.r=sData.data.hglx.reward

            local isBoss=sData.data.report.t[1][1][1]=="a99997"
            if isBoss then
            	if sData.data.report.w==1 then
            		self:sendBossMsg(chapterId)
            	end
            	local bossSkin,bossName,bossLevel,bossType=self:getBossData(chapterId)
            	sData.data.report.bossSkin=bossSkin
            	sData.data.report.bossType=bossType
	            sData.data.report.t[1]={{},{"a99997",1},{},{},{},{}}
	            sData.data.report.p[1]={bossName,bossLevel,0}
	            -- sData.data.report.se={0,"e901-0-0-0-0-0-0-0-0-0-0-m1"}

	            local rt1=sData.data.report.t[1][2][1]
	            local tanksId=tonumber(RemoveFirstChar(rt1))
	            sData.battleType=G_FIGHT_TYPE_4TH
	            battleScene4th:initData(sData)
	            acHglxVoApi:updateData(sData.data.hglx)
	            callFun()
	        else
	        	local rt1=sData.data.report.t[1][2][1]
	            local tanksId=tonumber(RemoveFirstChar(rt1))
	            sData.battleType=G_FIGHT_TYPE_4TH
	            battleScene:initData(sData)
	            acHglxVoApi:updateData(sData.data.hglx)
	            callFun()
	        end
        else
			if sData and sData.data then
				acHglxVoApi:updateData(sData.data.hglx)
			end
            callFun()   
        end
    end

    local tanks,hero,emblemId,planePos,equipSkillStr,at,airShipId = acHglxSetTankDialog:getTroopsData()
    if tanks then
    	if bossType==2 and self:bigBossCanFight()==false then
    		smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("ac_hglx_lb25"),30)
    		return
    	end
    	G_showLoginLoading()
    	socketHelper:hglx_battle( chapterId, hero, emblemId, tanks, planePos, equipSkillStr, at, airShipId, serverResponse)
    end
end

function acHglxVoApi:isToday()
	local isToday=false
	local vo = self:getAcVo()
	if vo and vo.t then
		isToday=G_isToday(vo.t)
	end
	return isToday
end

function acHglxVoApi:isFree()
	if self:isToday()==true then
        return false
    else
        return true
    end
end

function acHglxVoApi:isOver()
	local vo=self:getAcVo()
	if vo and base.serverTime<vo.et-24*3600 then
		return false
	end
	return true
end

function acHglxVoApi:acIsStop()
	local vo=self:getAcVo()
	if vo and base.serverTime<vo.et then
		return false
	end
	return true
end

function acHglxVoApi:canReward()
	return false
end			

-- 名字	时间	旋转	缩放	定位点	位置	层级	曲线运动
function acHglxVoApi:getBossEff(parent, pos)
	local bkg=G_addSp(parent, pos, "ac_hglx_body.png", {anchorCcp=ccp(0.5,0.5), opacity=0, scale=0.8})
	self:addEff(bkg, {1.25, 2.5}, {ccp(0, 15), ccp(0, -15)}, "moveBy")
	local cx=bkg:getContentSize().width*0.5
	local cy=bkg:getContentSize().height*0.5

	-- zu1	0-0.75-2-2.5	0>-5>4>0	0.97-0.92-1-0.97	24,249	-22.5,75.5	最上层1	淡入淡出平滑曲线
	local zu1=G_addSp(bkg, ccp(-22.5,75.5), "ac_hglx_zu1.png", {childNum=10})
	zu1:setAnchorPoint(self:getA(zu1, 24,249))
	self:addEff_rotate_scale(zu1, {0, 0.75, 2, 2.5}, {0, -5, 4, 0}, {0.97, 0.92, 1, 0.97})

	-- zu2	0-0.5-1.76-2.5	-5>-8>0>-5	0.97-1-0.92-0.97	30,293	-96,47.5	3	
	local zu2=G_addSp(bkg, ccp(-96,120), "ac_hglx_zu2.png", {childNum=8})
	zu2:setAnchorPoint(self:getA(zu2, 30,293))
	self:addEff_rotate_scale(zu2, {0, 0.5, 1.76, 2.5}, {-5, 8, 0, -5}, {0.97, 1, 0.92, 0.97})

	-- zu3	0-1.25-2.5	-11>3>-11	1-0.92-1	302,241	-99.5,113	3
	local zu3=G_addSp(bkg, ccp(-99.5,70), "ac_hglx_zu3.png", {childNum=7})
	zu3:setAnchorPoint(self:getA(zu3, 302,241))
	self:addEff_rotate_scale(zu3, {0, 1.25, 2.5}, {-11, 3, -11}, {1, 0.82, 1})

	-- zu4	0-1.25-2.5	0>-5>0	1	640,83	-48,74.5	最下层
	local zu4=G_addSp(bkg, ccp(-48,110.5), "ac_hglx_zu4.png", {childNum=8})
	zu4:setAnchorPoint(self:getA(zu4, 640, 83))
	self:addEff_rotate_scale(zu4, {0, 1.25, 2.5}, {0, -5, 0}, {1, 1, 1})

	-- zu5	0-0.5-1.76-2.5	5>8>0>5	0.95-0.92-1-0.95	218,14	-32.5,102.5	最下层
	local zu5=G_addSp(bkg, ccp(-32.5,66), "ac_hglx_zu5.png", {childNum=7})
	zu5:setAnchorPoint(self:getA(zu5, 218,14))
	self:addEff_rotate_scale(zu5, {0, 0.5, 1.76, 2.5}, {5, 8, 0, 5}, {0.95, 0.92, 1, 0.95})

	-- zu6	0-1.25-2.5	5>0>5	1-0.92-1	53,20	-10.5,97	最下层	
	local zu6=G_addSp(bkg, ccp(-10.5,66), "ac_hglx_zu6.png", {childNum=8})
	zu6:setAnchorPoint(self:getA(zu6, 53,20))
	self:addEff_rotate_scale(zu6, {0, 1.25, 2.5}, {5, 0, 5}, {1, 0.92, 1})

	-- zu7	0-0.5-1.76-2.5	3>5>0>3	0.95-0.92-1-0.95	2，40	14,53	3	
	local zu7=G_addSp(bkg, ccp(14,93), "ac_hglx_zu7.png", {childNum=7})
	zu7:setAnchorPoint(self:getA(zu7, 2, 40))
	self:addEff_rotate_scale(zu7, {0, 0.5, 1.76, 2.5}, {3, 5, 0, 3}, {0.95, 0.92, 1, 0.95})

	-- zu8	0-1.25-2.5	16>10>16	0.92-1-0.92	3,148	32.5,44	3	
	local zu8=G_addSp(bkg, ccp(32.5,100), "ac_hglx_zu8.png", {childNum=6})
	zu8:setAnchorPoint(self:getA(zu8, 3,148))
	self:addEff_rotate_scale(zu8, {0, 1.25, 2.5}, {16, 10, 16}, {0.92, 1, 0.92})

	-- zu9	0-1-2.25-2.5	-5>-8>0>-12	0.99-0.92-1-0.99	3,186	8,65.5	3	
	local zu9=G_addSp(bkg, ccp(8,85.5), "ac_hglx_zu9.png", {childNum=5})
	zu9:setAnchorPoint(self:getA(zu9, 3,186))
	self:addEff_rotate_scale(zu9, {0, 1, 2.25, 2.5}, {-5, -8, 0, -12}, {0.99, 0.92, 1, 0.99})

	-- body	不动	0	0	0	0	0,0		2	
	local body=G_addSp(bkg, ccp(0, cy+35), "ac_hglx_body.png", {anchorCcp=ccp(0.5,0.5), childNum=9})

	local faceSp=G_addSp(bkg, ccp(-51.5, 26), "ac_hglx_boss_face.png", {anchorCcp=ccp(0,0), opacity=0})

	return bkg, zu4, zu5, faceSp
end

function acHglxVoApi:getA(sp, px, py)
	local w=sp:getContentSize().width
	local h=sp:getContentSize().height
	local ax=px*0.6/w
	local ay=1-py*0.6/h
	return ccp(ax, ay)
end

function acHglxVoApi:addEff(sp, timeTb, pTb, type)
	local tb={}
	for k,v in pairs(timeTb) do
		local time=v-(timeTb[k-1] or 0)
		table.insert(tb, {type, {time, pTb[k]}})
	end
	E_addEff(sp, tb, {isForEver=true})
end

function acHglxVoApi:addEff_rotate_scale(sp, timeTb, rTb, sTb)
	local tb={}
	local tb2={}
	for k,v in pairs(timeTb) do
		table.insert(tb, {"rotateTo", {v, rTb[k]}})
		table.insert(tb2, {"scaleTo", {v, sTb[k]}})
	end
	E_addEff(sp, tb, {isForEver=true})
	E_addEff(sp, tb2, {isForEver=true})
end


function acHglxVoApi:addBossEff(parent, pos)
	local bkg,sp4,sp5,faceSp
	local function attOver()
		faceSp:setOpacity(0)
        sp4:setOpacity(255)
        sp5:setOpacity(255)
	end

    local function startFun()
        faceSp:setOpacity(255)
        sp4:setOpacity(0)
        sp5:setOpacity(0)
        local playTb={1,2,3,4,5,6,7,8,9,10,10,10,10,10,10,9,8,7,6,5,4,3,2,1}
        E_addP(bkg, ccp(-230,60), 24, "ac_hglx_boss_eff6_",{playTb=playTb, delay=0.17, isOne=true, callBack=attOver})
    end
    
    local function attShui()
    	-- 触手水花
    	local playTb={1,2,3,6,7,8,9,8,7,6,3,2,1}
    	E_addP(bkg, ccp(-230,60), 13, "ac_hglx_boss_eff4_",{playTb=playTb, delay=0.17, isOne=true, opacity=126, scale=0.8})
    	-- 地刺
    	local dx,dy=0,-300
    	local playTb={1,2,3,4,5,6,6,6,5,4,3,2,1}
        local diCiSp=E_addP(parent, ccp(dx,dy), 13, "ac_hglx_boss_eff5_", {playTb=playTb, delay=0.17, isOne=true})
        -- 地刺水花
        local minY=-50
        local posTb={ccp(-43,-69), ccp(59,30), ccp(136,-74)}
        local playTb={1,2,3,4,5,6,7,8,9,9,8,7,6,5,4,3,2,1}
        local playTb2={15,15,1,2,3,4,5,6,7,8,9,9,8,7,6,5,4,3,2,1}
        local playTb3={15,15,15,15,15,15,15,15,15,15,15,15,15,15,15,1,2,3,4,5,6,7,8,9,9,8,7,6,5,4,3,2,1}
		E_addP(parent, ccp(posTb[1].x+dx, posTb[1].y+dy+minY), 18, "ac_hglx_boss_eff3_",{playTb=playTb, delay=0.113, isOne=true, opacity=200})
		E_addP(parent, ccp(posTb[2].x+dx, posTb[2].y+dy+minY), 20, "ac_hglx_boss_eff3_",{playTb=playTb2, delay=0.095, isOne=true, opacity=200})
		E_addP(parent, ccp(posTb[3].x+dx, posTb[3].y+dy+minY), 33, "ac_hglx_boss_eff3_",{playTb=playTb3, delay=0.05, isOne=true, opacity=200})

-- -43,69	0	-54,113	3.5
-- 59,-30	0.67	49,18	2.67
-- 136,74	1.33	39,20	2.33
    end

    bkg, sp4, sp5, faceSp=acHglxVoApi:getBossEff(parent, pos)

    local function attFun()
    	E_addEff(parent, { 
    						{"callFun",{startFun}}, 
    						{"dealy",{0.17*7}}, {"callFun",{attShui}}
    					 })
    end
    return attFun
end



function acHglxVoApi:showDialog(layerNum)
	local acTitle="activity_hglx_title"
	local vo=self:getAcVo()
    require("luascript/script/game/scene/gamedialog/activityAndNote/acHglxDialog")
	local openDialog=acHglxDialog:new()
	self.opendl = openDialog
	local tabTb = {getlocal("ac_hglx_tab1"),getlocal("ac_hglx_tab2"),getlocal("ac_hglx_tab3")}
	local vd = openDialog:init("panelBg.png", true, CCSizeMake(768, 800), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), tabTb, nil, nil, getlocal(acTitle), true, layerNum);
	sceneGame:addChild(vd,layerNum+1)
end