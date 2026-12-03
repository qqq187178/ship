G_GER_ERROR_NUM=-999
G_GER_EVENT="G_GER_EVENT"
G_GER_2003="e20039999"

-- 德国打点事件
GER_EVENT_NAME_LIST={
	e1="startgame_process_hotupdate_start", --游戏开始热更时调用
	e2="startgame_process_hotupdate_end", --游戏热更结束
	e3="startgame_process_hotupdate_done", --不需要热更
	e4="startgame_process_loadfile_done", --加载文件结束
	e5="startgame_process_server_list_done", --获取服务器列表
	e6="startgame_process_init_gamelogin_done", --初始化游戏登录按钮
	e7="startgame_process_click_gamelogin_done", --点击游戏登录按钮
	e8="startgame_process_entergame", --进入游戏

	e1000="mission_level_", --关卡
	e1002="research_center_level_", --科研中心
	e1003="user_level_", --角色等级
	e1004="turret_mission_", --塔防
	e1005="command_level_", --指挥中心等级
	e1006="attack_mine_number_", --攻打世界矿点次数
	e1007="attack_player_number_", --攻打玩家次数
	e1008="oil_mine_level_", --油矿等级
	e1009="iron_mine_level_", --铁矿等级
	e1012="accessory_number_", --配件装配数量

	e2000="damage_point_", --用户战力
	e2001="matrix_number_", --海兵方阵装配数量
	e2002="vip_level_", --VIP等级
	e2003="schiff_number_", --生产船只数量
	e2004="leader_level_", --统率等级

	-- 后端推送
	e3000="diamond_consum_", --钻石消耗
	e3001="alliance_level_", --军团等级

	e9000="buy_price_", --购买档位 diamond_consum_1_09
}

-- 德国打点事件对应参数
GER_EVENT_PARAM_LIST={
	-- 直接取类型,一定会有这个值，不会跳过，比如指挥中心等级2档就是2
	l1={
		e1000={n1="",n3="",n12="",n17="",n20="",n28="",n32="",n35="",n44="",n48="",n54="",n60="",n70="",n80="",n137="",n177=""}, --关卡
		e1002={n2="",n7="",n12="",n16="",n19="",n26=""}, --科研中心
		e1003={n3="",n5="",n7="",n8="",n9="",n13="",n15="",n16="",n18="",n25="",n30="",n33="",n38="",n40="",n50=""}, --角色等级
		e1004={n1="",n3="",n5="",n7="",n9="",n11=""}, --塔防
		e1005={n3="",n5="",n6="",n7=""}, --指挥中心等级
		e1006={n3="",n28="",n70="",n180=""}, --攻打世界矿点次数
		e1007={n3="",n7="",n15=""}, --攻打玩家次数
		e1008={n6="",n7="",n14="",n20="",n25=""}, --油矿等级
		e1009={n1="",n10="",n18="",n23="",n28=""}, --铁矿等级
		e1012={n1="",n7="",n14="",n18=""}, --配件装配数量

		-- e1000={n1="",n2="",n3=""}, --关卡
		-- e1006={n1="",n2="",n3=""}, --攻打世界矿点次数
		-- e1007={n1="",n2="",n3=""}, --攻打玩家次数
		-- e1004={n1="",n2="",n3=""}, --塔防
	},
	-- 比较类型,有可能会跳过这一个或多个值，需要做比较，比如VIP等级直接打到V12就是12
	l2={
		e2000={5000, 10000, 20000, 50000, 100000}, --用户战力

		e2001={1, 6, 36}, --海兵方阵装配数量
		-- e2001={600, 1100, 1800, 3300}, --钻石消耗
		e2002={1, 3}, --VIP等级
		e2003={300, 3000, 5000, 9000}, --生产船只数量
		e2004={3, 6, 13, 16, 19, 23, 28, 34, 39}, --统率等级
	},
	l3={
		e3000={600, 1100, 1800, 3300}, --钻石消耗
		-- e3001={1, 2, 5, 7, 11}, --军团等级
	}
}

-- -- 快捷获取德国事件当前值
function G_getGerEventNum(eType)
	local num=nil
	if eType=="e1000" then
		local num2=checkPointVoApi:getUnlockChapterNum() or 1
		num=num2-1 --关卡
	elseif eType=="e2004" then
		num=playerVoApi:getTroops() --获取统率等级
	elseif eType=="e1002" then
		local vo=buildingVoApi:getMaxLevelingVoByBtype(8) --科研中心
		num=vo and vo.level+1 or 1
	elseif eType=="e1003" then
		num=playerVoApi:getPlayerLevel() --角色等级
	elseif eType=="e1004" then
		if TDSelectChapterVoApi then
			if TDSelectChapterVoApi:getMaxPassChapterId(2)==10001 then
				num=11 --塔防
			else
				num=TDSelectChapterVoApi:getMaxPassChapterId(1) --塔防
			end
		end
	elseif eType=="e1005" then
		local vo=buildingVoApi:getMaxLevelingVoByBtype(7) --指挥中心
		num=vo and vo.level+1 or 1
	elseif eType=="e1006" then
		-- todo 需要读取保存数据+1
		num=G_getGerEventLog(eType)+1 --攻打世界矿点次数
	elseif eType=="e1007" then
		-- todo 需要读取保存数据+1
		num=G_getGerEventLog(eType)+1 --攻打玩家次数
	elseif eType=="e1008" then
		local vo=buildingVoApi:getMaxLevelingVoByBtype(4)
		num=vo and vo.level+1 or 1 --油矿等级
	elseif eType=="e1009" then
		local vo=buildingVoApi:getMaxLevelingVoByBtype(1)
		num=vo and vo.level+1 or 1 --铁矿等级
	elseif eType=="e2001" then
		num=armorMatrixVoApi:getEquipedNum() --海兵方阵装配数量
	elseif eType=="e1012" then
		num=accessoryVoApi:getHigherLevelNums(-1)  --配件装配数量
	elseif eType=="e2000" then
		num=playerVoApi:getPlayerPower()  --获取玩家的战斗力
	elseif eType=="e2002" then
		num=playerVoApi:getVipLevel()  --VIP等级
	end
	
	local preIdx=G_getGerEventLog(eType) --上一次的索引值

	-- print("Ger_event....getNum", eType, num, preIdx)
	-- G_logxx({"Ger_event....getNum", eType, num, preIdx})
	if num and preIdx>=num then
		return G_GER_ERROR_NUM
	else
		return num
	end
end

function G_sendGerEvent(eType, num)
	-- G_logxx({"Ger_event....send", eType, num})
	if G_isGermony()==false and G_curPlatName()~="0" then
		-- G_logxx({"Ger_event....非德国不发送"})
		do return end
	end

	local eName=GER_EVENT_NAME_LIST[eType]
	if eName==nil then
		-- G_logxx({"Ger_event....没有该事件"})
		do return end
	end

	local num=num or G_getGerEventNum(eType)
	if num==G_GER_ERROR_NUM then
		-- G_logxx({"Ger_event....快捷获取的时候未找到当前值 G_getGerEventNum"})
		do return end
	end

	local type=tonumber(RemoveFirstChar(eType))
	local lType="l"..(math.floor(type/1000))
	local eParamTb=GER_EVENT_PARAM_LIST[lType]
	local eParamStr=nil
	local curIdx=0

	if lType=="l0" then 
		eParamStr=""
	elseif lType=="l1" then
		if eType=="e1006" or eType=="e1007" then
			G_setGerEventLog(eType, tostring(num))
		end
		if eParamTb[eType]["n"..tostring(num)]~=nil then
			eParamStr=tostring(num)
		end
	elseif lType=="l2" then
		if eType=="e2003" then
			num=(G_getGerEventLog(G_GER_2003) or 0)+num
			G_setGerEventLog(G_GER_2003, num)
		end
		eParamStr,curIdx=G_getGerEventParam2(eParamTb, eType, num)
	elseif lType=="l9" then
		eParamStr=G_getGerEventParam9(eType, num)
	end

	if eParamStr==nil then
		-- G_logxx({"Ger_event....该事件的这个值不需要打点"})
		do return end
	end

	if G_checkPreSend(eType, eParamStr, num)==false then
		G_sendGerEvent3(eName..tostring(eParamStr))

		if lType=="l2" and curIdx then
			G_setGerEventLog(eType, curIdx)
		end
	end
end

function G_sendGerEvent3(eNameStr)
	if G_isGermony() or G_curPlatName()=="0" then
        local tmpTb={}
        tmpTb["action"]="sendGerEvent"
        tmpTb["parms"]={eName=eNameStr}
        local cjson=G_Json.encode(tmpTb)
        G_accessCPlusFunction(cjson)
        -- G_logxx({"Ger_event....发送德国打点事件", cjson})
        -- print("Ger_event....发送德国打点事件", cjson)
        -- table.insert(G_testTb,cjson)
    end
end

function G_sendGerEvent2(eType, num)
	local eName=GER_EVENT_NAME_LIST[eType]
	local eNameStr=eName..tostring(num)
	local eParamNum
	if eType=="e3000" then
		eParamNum=GER_EVENT_PARAM_LIST["l3"][eType][num]
		eNameStr=eName..eParamNum
	end
	if G_checkPreSend(eType, eParamNum)==false then
		G_sendGerEvent3(eNameStr)
	end
end

-- 看G_getPreParamTb
-- e2004="leader_level_", --统率等级
-- e2001="matrix_number_", --海兵方阵装配数量
-- e2000="damage_point_", --用户战力
-- e2002="vip_level_", --VIP等级
-- e3000="diamond_consum_", --钻石消耗
function G_checkPreSend(eType, num, num2)
	-- G_logxx({"sendGer.....pre....", eType, num, num2})
	if eType=="e2000" or eType=="e2001" or eType=="e2002" or eType=="e2004" or eType=="e3000" then
		local numTb,maxIdx=G_getPreParamTb(eType, eType~="e2000" and num or num2)

		G_setGerEventLog(eType,maxIdx)
		for k,v in pairs(numTb) do
			local eName=GER_EVENT_NAME_LIST[eType]
			local eNameStr=eName..tostring(v)
			G_sendGerEvent3(eNameStr)
			print("Ger_event....eType", eType, k, eNameStr, v)
		end
		return true
	end
	return false
end

-- 德国合作方的xx需求，比如消耗钻石直接1000，那么之前的10，100，200，这种都要同时打上
-- 他们说他们改不了，只能这样连续发多次
-- 获取num之前所有的参数
function G_getPreParamTb(eType, num)
	local preIdx=math.max(G_getGerEventLog(eType),0)
	local type=tonumber(RemoveFirstChar(eType))
	local lType="l"..(math.floor(type/1000))
	local eParamTb=GER_EVENT_PARAM_LIST[lType][eType]
	local tb={}
	--G_logxx({"Ger_event....G_getPreParamTb", eType, num, preIdx})
	local maxIdx=0
	for i=preIdx+1,SizeOfTable(eParamTb) do
		local v=eParamTb[i]
		local nm=tonumber(v)
		num=tonumber(num)
		if nm<=num then
			maxIdx=math.max(maxIdx, i)
			if eType=="e2000" then
				table.insert(tb, tostring(math.ceil(nm/1000)).."k")
			else
				table.insert(tb, nm)
			end
		end
	end
	return tb,maxIdx
end

-- 获取德国打点事件参数2
function G_getGerEventParam2(eParamTb, eType, num)
	local numTb=eParamTb[eType]
	local preIdx=G_getGerEventLog(eType) --上一次的索引值
	local nextNum=numTb[preIdx+1] or nil
	local paramStr=nil
	num=tonumber(num)

	-- print("sldjfldszzzzz....", "preIdx...", preIdx, "nextNum...", nextNum, "curNum....", num)

-- G_logxx(numTb)
-- G_logxx({"..s...", preIdx, preIdx+1,num,numTb[1],num>=numTb[1], tonumber(num),tonumber(numTb[1])})
	-- 打点未都完成,且达到下一次打点要求
	if nextNum~=nil and num>=nextNum then
		if num>=numTb[#numTb] then
			if eType=="e2000" then
				local pStr=tostring(tonumber(numTb[#numTb])/1000).."k"
				return pStr, #numTb
			else
				return numTb[#numTb], #numTb
			end
		else
			-- 找到最接近的打点值
			for i=1,#numTb do
				local v=numTb[i]
				if num<=v then
					local curV=num<v and numTb[i-1] or v
					if eType=="e2000" then
						paramStr=tostring(math.ceil(curV/1000)).."k"
					else
						paramStr=tostring(curV)
					end
					return paramStr,preIdx+1
				end
			end
		end
	end
end

-- 获取德国打点事件参数9
function G_getGerEventParam9(eType, num)
	local paramStr=nil
	num=tonumber(num)
	-- e9000
	if eType=="e9000" and num and num>=1 and num<=6 then
		-- 找到对应档位的值，按格式发送 如价格1.09的字符串是"1_09"
		local tb={"1_09", "5_49", "16_99", "32_99", "", "109_99"}
		paramStr=tb[num]
	end

	return paramStr
end

-- 获取德国打点事件保存记录
function G_getGerEventLog(eType)
	-- print("jfdsljfldsfjdls", eType, tonumber(RemoveFirstChar(eType)), tonumber(RemoveFirstChar(eType))>=1000)
	if tonumber(RemoveFirstChar(eType))>=1000 then
		local logTb={}
	    local cacheStr=G_getCache(G_GER_EVENT)
	    if cacheStr and cacheStr~="" then
	        logTb=G_Json.decode(cacheStr)
	    end
	    -- G_dayin(logTb)
		-- print("fdlsjfdlsjfdlsfj", logTb[eType])
		return logTb[eType] and tonumber(logTb[eType]) or 0
	else
		return 0
	end
end

-- 保存德国打点事件
function G_setGerEventLog(eType, numStr)
	print("fdlsjfldsjfl", eType, numStr)
	local logTb={}
    local cacheStr=G_getCache(G_GER_EVENT)
    if cacheStr and cacheStr~="" then
        logTb=G_Json.decode(cacheStr)
    end

	logTb[eType]=numStr

	local cjson=G_Json.encode(logTb)
	G_setCache(G_GER_EVENT, cjson)

	print("save......", G_getCache(G_GER_EVENT))
end

-- 检查VIP等级是否变更
function G_checkGerVip()
	local curVip=playerVoApi:getVipLevel()
	local preVip=G_getGerEventLog("e2002") or 99999
	if curVip>preVip then
		G_sendGerEvent("e2002")
	end
end

-- G_testStr=""
-- G_testTb={}
-- function G_logxx(tb)
-- 	if type(tb) ~= 'string' then
-- 		local str=""
-- 		for k,v in pairs(tb) do
-- 			if type(v) == 'boolean' then
-- 				str=str..(v and "true" or "false")..","
-- 			else
-- 				str=str..(v or "nil")..","
-- 			end
-- 		end
-- 		G_testStr=G_testStr.."\n"..str
-- 	else
-- 		G_testStr=G_testStr.."\n"..tb
-- 	end
-- end



