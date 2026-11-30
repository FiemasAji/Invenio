@extends('layouts.app')

@section('title', 'Tambah Kategori Barang')

@section('content')
<div class="max-w-xl mx-auto py-8 px-4 sm:px-6 lg:px-8">

    <div class="mb-6 flex items-center justify-between">
        <div>
            <h1 class="text-2xl font-extrabold text-[#08090A] tracking-tight">
                Tambah Kategori Barang
            </h1>
            <p class="text-xs text-[#575A5E] mt-1">Kategori utama inventaris (misal: Komputer, Furniture, Server).</p>
        </div>
        <a href="{{ route('admin.categories.index') }}" class="text-xs font-semibold text-[#575A5E] hover:text-[#08090A]">
            &larr; Kembali
        </a>
    </div>

    @if($errors->any())
    <div class="mb-5 p-4 rounded-xl bg-red-50 border border-red-200 text-xs text-red-700">
        <p class="font-bold mb-1">Mohon perbaiki kesalahan berikut:</p>
        <ul class="list-disc list-inside space-y-0.5">
            @foreach($errors->all() as $err)
                <li>{{ $err }}</li>
            @endforeach
        </ul>
    </div>
    @endif

    <form method="POST" action="{{ route('admin.categories.store') }}" class="space-y-5">
        @csrf

        <div class="bg-white p-6 rounded-2xl border border-[#E2E8DD] shadow-sm space-y-4">
            <div>
                <label class="block text-xs font-semibold text-[#575A5E] mb-1">Kode Khusus Kategori *</label>
                <input type="text" name="code" value="{{ old('code') }}" required
                       class="w-full px-3.5 py-2 text-xs rounded-lg border {{ $errors->has('code') ? 'border-red-400 bg-red-50' : 'border-[#95A3A4]/40' }} focus:border-[#4E5340] font-mono uppercase"
                       placeholder="Contoh: CAT-CMP">
                @error('code')<p class="mt-1 text-[11px] text-red-600">{{ $message }}</p>@enderror
            </div>

            <div>
                <label class="block text-xs font-semibold text-[#575A5E] mb-1">Nama Kategori *</label>
                <input type="text" name="name" value="{{ old('name') }}" required
                       class="w-full px-3.5 py-2 text-xs rounded-lg border {{ $errors->has('name') ? 'border-red-400 bg-red-50' : 'border-[#95A3A4]/40' }} focus:border-[#4E5340]"
                       placeholder="Contoh: Komputer & Laptop">
                @error('name')<p class="mt-1 text-[11px] text-red-600">{{ $message }}</p>@enderror
            </div>

            <div>
                <label class="block text-xs font-semibold text-[#575A5E] mb-1">Deskripsi Singkat</label>
                <textarea name="description" rows="3"
                          class="w-full px-3.5 py-2 text-xs rounded-lg border border-[#95A3A4]/40 focus:border-[#4E5340]"
                          placeholder="Keterangan kategori...">{{ old('description') }}</textarea>
                @error('description')<p class="mt-1 text-[11px] text-red-600">{{ $message }}</p>@enderror
            </div>
        </div>

        <div class="flex justify-end gap-3">
            <a href="{{ route('admin.categories.index') }}" class="px-5 py-2.5 rounded-lg text-xs font-semibold bg-[#F4F7F5] border border-[#E2E8DD] text-[#575A5E]">
                Batal
            </a>
            <button type="submit" class="px-6 py-2.5 rounded-lg text-xs font-bold bg-[#4E5340] hover:bg-[#697268] text-white shadow-sm transition">
                Simpan Kategori
            </button>
        </div>
    </form>

</div>
@endsection
